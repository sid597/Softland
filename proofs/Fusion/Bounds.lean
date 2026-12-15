import Fusion.Proofs

/-!
# Intra-lane commutation, boundedness, and unboundedness witnesses

This module proves:

1. **Intra-lane disjoint-footprint commutation (`same_lane_disjoint_footprints_commute`):**
   Derived directly from the universal frame lemma (`RowStep.commute_of_disjoint`),
   two acts on the same lane whose dynamic read/write footprints do not collide
   produce the exact same answers, judged entries, and row values in either order;
   instantiated on a concrete `Table.v3` witness (`disjoint_parts_row_writes_commute`)
   where two writers append rows to `.part 0` and `.part 1` concurrently.
2. **Positive work and depth bounds:**
   - `stepWork_duplicate_id_eq_one`: under `idsOnce = true` (`Table.v3`), any
     re-delivered act id costs exactly 1 row read and 0 row writes (`stepWork = 1`),
     independent of history length and `actSize`;
   - `stepWork_bad_person_id_v3_eq_one`: an ill-formed person act id under
     `Table.v3` costs 1 row read and 0 writes (`stepWork = 1`);
   - `v3_chainLength_le_eight` and `v3_tableStands_reads_le_twenty`: for *every*
     history `h : List Act` from `{}` under `Table.v3`, every started item has
     `chainLength ≤ 8` and `tableStands` performs at most 20 point reads.
3. **Machine-checked universal unboundedness / separation witnesses (`∀ n : Nat`):**
   - `unbounded_lend_chain_page` and `not_actBounded_page`: under `Table.page`
     (`maxChain = none`), `n` nested `.lent` acts force a constant-size write
     (`actSize = 3`) to perform `≥ 2 * n` point reads (`¬ ActBounded Table.page`);
   - `unbounded_dead_lends_maySee_v3` and `not_actBounded_v3_from_empty`: under
     `Table.v3` starting from `{}`, `n` give-lend-end rounds leave `n` un-ended
     depth-1 `.lent` `see`-rights whose parent `.given` rights are ended, forcing
     a constant-size blind row write (`actSize = 3`) to scan all `n` dead lends
     via ambient `maySee` (`¬ ActBounded Table.v3 ReachableV3`);
   - `unbounded_rule_slots_v3`: under `Table.v3` from `{}`, `n` `.rule` acts on
     distinct slots `(k + 1, 0)` of `.part 0` accumulate `n` live `.rowsAtMost`
     rules, forcing a constant-size owner row write (`actSize = 3`) to perform
     `≥ n` point reads;
   - `lawfulState_unbounded_seats_v3` and `unbounded_challenges_fold_vs_table_v3`:
     unbounded `OwnerState.seats` length allowed by `Table.v3.code`, and exact
     `Θ(n)` vs. `O(1)` separation between `Core.openChallenges` and the table
     store's single `LaneKey.challenge` row.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

set_option linter.unusedSimpArgs false

/-! ## 1. Read-count and write-lane lemmas for `Query` and `laneStepQuery` -/

@[simp] private theorem eval_ite {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (c : Prop) [Decidable c] (t e : Query K V α) :
    (if c then t else e).eval env = if c then t.eval env else e.eval env := by
  split <;> rfl

private theorem ite_do_jp {K : Type} {V : K → Type} {α β : Type}
    (c : Prop) [Decidable c] (q₁ q₂ : Query K V α) (jp : α → Query K V β) :
    (if c then q₁ >>= jp else q₂ >>= jp) = ((if c then q₁ else q₂) >>= jp) := by
  split <;> rfl

private theorem opt_match_do_jp {K : Type} {V : K → Type} {γ α β : Type}
    (m : Option γ) (qn : Query K V α) (qs : γ → Query K V α) (jp : α → Query K V β) :
    (match m with | none => qn >>= jp | some x => qs x >>= jp) =
      ((match m with | none => qn | some x => qs x) >>= jp) := by
  cases m <;> rfl

private theorem pure_bind_q {K : Type} {V : K → Type} {α β : Type}
    (x : α) (f : α → Query K V β) :
    (pure x >>= f) = f x := rfl

theorem reads_bind_length {K : Type} {V : K → Type} {α β : Type}
    (env : (k : K) → V k) (q : Query K V α) (f : α → Query K V β) :
    ((q >>= f).reads env).length =
      (q.reads env).length + ((f (q.eval env)).reads env).length := by
  change ((q.bind f).reads env).length = _
  rw [Query.reads_bind, List.length_append]

theorem reads_allQuery_singleton {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (f : α → Query K V Bool) (x : α) :
    ((f x).reads env).length ≤ ((allQuery f [x]).reads env).length := by
  unfold allQuery
  rw [reads_bind_length]
  omega

theorem reads_anyQuery_singleton {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (f : α → Query K V Bool) (x : α) :
    ((f x).reads env).length ≤ ((anyQuery f [x]).reads env).length := by
  unfold anyQuery
  rw [reads_bind_length]
  omega

theorem reads_anyQuery_all_false_ge {K : Type} {V : K → Type} {α : Type}
    (env : (k : K) → V k) (f : α → Query K V Bool) :
    ∀ (xs : List α),
      (∀ x ∈ xs, (f x).eval env = false) →
      (∀ x ∈ xs, 1 ≤ ((f x).reads env).length) →
      xs.length ≤ ((anyQuery f xs).reads env).length
  | [], _, _ => Nat.zero_le _
  | x :: xs, hfalse, hpos => by
    unfold anyQuery
    rw [reads_bind_length]
    have hfx : (f x).eval env = false := hfalse x (List.Mem.head _)
    have hpx : 1 ≤ ((f x).reads env).length := hpos x (List.Mem.head _)
    rw [hfx]
    simp only [Bool.false_eq_true, ↓reduceIte]
    have ih := reads_anyQuery_all_false_ge env f xs
      (fun y hy => hfalse y (List.Mem.tail _ hy))
      (fun y hy => hpos y (List.Mem.tail _ hy))
    simp only [List.length_cons]
    omega

private theorem find_append (xs ys : List Item) (i : Nat) :
    find (xs ++ ys) i = match find xs i with | some x => some x | none => find ys i := by
  unfold find
  rw [List.find?_append]
  cases xs.find? (fun it => it.id == i) <;> rfl

private theorem PrefixChain.no_hang_of_ownership {started : List Item}
    (hc : PrefixChain started) :
    ∀ {it : Item}, it ∈ started → it.kind = .ownership → it.hangs = false := by
  induction hc with
  | nil => intro _ hm; cases hm
  | @snoc xs x _ _ _ _ _ hnohang _ ih =>
    intro it hit hk
    rcases List.mem_append.mp hit with h1 | h2
    · exact ih h1 hk
    · simp only [List.mem_singleton] at h2
      subst h2
      exact hnohang (Or.inl hk)

private theorem startCore_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startCore ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startCore
  have h1 : ∀ w ∈ putLane ws (.item it.id) (some it), ∃ lk, w.1 = TableKey.lane lk :=
    putLane_writes_lane h
  have hcont : ∀ (mv : Party × Nat),
      ∀ w ∈ putLane (putLane (putLane ws (.item it.id) (some it)) (.itemMeta it.id) (some mv))
        (.slotLatest it.kind it.place it.slot) (some it.id),
        ∃ lk, w.1 = TableKey.lane lk :=
    fun _ => putLane_writes_lane (putLane_writes_lane h1)
  cases it.hangs
  · exact hcont _
  · dsimp only
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    cases it.src with
    | none => exact hcont _
    | some j =>
      simp only [Query.eval_bind_monad, Query.eval_pure_monad]
      exact hcont _

private theorem startPlace_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startPlace ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startPlace
  have hstep2 : ∀ (ws1 : List TWrite),
      (∀ w ∈ ws1, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ w ∈ ((do
        let ws := if it.kind == .limit then putLane ws1 (.limit it.place) (numOf it) else ws1
        if it.kind == .rule then do
          let cur ← readOverlayLane ws (.rules it.place)
          let next := cur.filter (fun r => r.1 != it.slot) ++ [(it.slot, ruleOf it)]
          pure (putLane ws (.rules it.place) next)
        else pure ws : TQuery (List TWrite)).eval env),
        ∃ lk, w.1 = TableKey.lane lk := by
    intro ws1 h1
    have h2 : ∀ w ∈ (if it.kind == .limit then putLane ws1 (.limit it.place) (numOf it) else ws1),
        ∃ lk, w.1 = TableKey.lane lk := by
      split
      · exact putLane_writes_lane h1
      · exact h1
    by_cases hr : (it.kind == .rule) = true
    · simp only [hr, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite]
      exact putLane_writes_lane h2
    · simp only [hr, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
      exact h2
  by_cases hk : (it.kind == .row) = true
  · simp only [hk, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad]
    apply hstep2
    apply putLane_writes_lane
    apply putLane_writes_lane
    cases it.replaces with
    | none => exact h
    | some _ => exact putLane_writes_lane h
  · simp only [hk, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    exact hstep2 ws h

private theorem startQuota_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startQuota ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startQuota
  by_cases hk : (it.kind == .row || it.kind == .given || it.kind == .lent) = true
  · simp only [hk, ↓reduceIte]
    cases it.src with
    | none => exact h
    | some j =>
      simp only [Query.eval_bind_monad]
      cases (readOverlayLane ws (.itemMeta j)).eval env with
      | none => exact h
      | some p =>
        rcases p with ⟨r, _⟩
        simp only [Query.eval_bind_monad, Query.eval_pure_monad]
        exact putLane_writes_lane h
  · simp only [hk, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
    exact h

private theorem startGov_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startGov ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startGov
  have hstep2 : ∀ (ws1 : List TWrite),
      (∀ w ∈ ws1, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ w ∈ ((do
        let ws := if it.kind == .ownerState then putLane ws1 .ownerState (some it) else ws1
        if it.kind == .ownership then do
          let isEnd ← readOverlayLane ws (.ended it.id)
          if isEnd then pure ws
          else
            let lo ← readOverlayLane ws .liveOwnerships
            let ws := putLane ws .liveOwnerships (lo ++ [it])
            let po ← readOverlayLane ws (.partyOwners it.holder)
            pure (putLane ws (.partyOwners it.holder) (po ++ [it.id]))
        else pure ws : TQuery (List TWrite)).eval env),
        ∃ lk, w.1 = TableKey.lane lk := by
    intro ws1 h1
    have h2 : ∀ w ∈ (if it.kind == .ownerState then putLane ws1 .ownerState (some it) else ws1),
        ∃ lk, w.1 = TableKey.lane lk := by
      split
      · exact putLane_writes_lane h1
      · exact h1
    dsimp only
    generalize (if (it.kind == .ownerState) = true then putLane ws1 .ownerState (some it) else ws1) = ws2 at h2 ⊢
    by_cases ho : (it.kind == .ownership) = true
    · simp only [ho, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite]
      split
      · exact h2
      · exact putLane_writes_lane (putLane_writes_lane h2)
    · simp only [ho, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
      exact h2
  by_cases hl : (it.kind == .lane) = true
  · simp only [hl, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad]
    apply hstep2
    split
    · exact putLane_writes_lane h
    · exact h
  · simp only [hl, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    exact hstep2 ws h

private theorem startRights_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startRights ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startRights
  by_cases hk : (it.kind == .given || it.kind == .lent) = true
  · simp only [hk, ↓reduceIte]
    cases it.payload with
    | names _ _ => exact h
    | body b =>
      cases b with
      | right r =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite]
        split
        · exact h
        · exact putLane_writes_lane h
      | _ => exact h
  · simp only [hk, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
    exact h

private theorem startChallenge_writes_lane (t : Table) (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startChallenge t ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startChallenge
  have h1 : ∀ w ∈ (match it.holder with
      | .person p => if answers t p it then putLane ws (.challenge p) none else ws
      | _ => ws), ∃ lk, w.1 = TableKey.lane lk := by
    cases it.holder with
    | person p =>
      dsimp only
      split
      · exact putLane_writes_lane h
      · exact h
    | _ => exact h
  cases it.kind <;> try exact h1
  · cases it.payload with
    | names _ _ => exact h1
    | body b =>
      cases b with
      | person q =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad]
        exact putLane_writes_lane h1
      | _ => exact h1

private theorem startBase_writes_lane (ws : List TWrite) (it : Item)
    (env : (k : TableKey) → TableVal k)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (startBase ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold startBase
  cases it.kind with
  | key =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    cases it.holder with
    | person p =>
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, pure_bind_q]
      split
      · exact putLane_writes_lane h
      · exact putLane_writes_lane (putLane_writes_lane h)
    | _ =>
      simp only [pure_bind_q, Query.eval_pure_monad]
      exact h
  | signInWay =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    cases numOf it with
    | none =>
      simp only [pure_bind_q, Query.eval_pure_monad]
      exact h
    | some n =>
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, pure_bind_q]
      split
      · exact h
      · exact putLane_writes_lane h
  | lendMax =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_pure_monad]
    exact putLane_writes_lane h
  | cap =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_pure_monad]
    exact putLane_writes_lane h
  | globalRule =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_bind_monad, Query.eval_pure_monad]
    exact putLane_writes_lane h
  | lanesBy =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_pure_monad]
    exact putLane_writes_lane h
  | vault =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_pure_monad]
    cases it.holder with
    | person _ => exact putLane_writes_lane h
    | _ => exact h
  | maker =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    cases it.holder with
    | person _ =>
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite]
      split
      · exact h
      · exact putLane_writes_lane h
    | _ =>
      simp only [Query.eval_pure_monad]
      exact h
  | _ =>
    simp only [beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte, pure_bind_q,
      Query.eval_pure_monad]
    exact h

private theorem pushStartWrites_only_lane (t : Table) (it : Item)
    (env : (k : TableKey) → TableVal k) (ws : List TWrite)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (pushStartWrites t ws it).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold pushStartWrites
  simp only [Query.eval_bind_monad]
  exact startBase_writes_lane _ it env
    (startChallenge_writes_lane t _ it env
      (startRights_writes_lane _ it env
        (startGov_writes_lane _ it env
          (startQuota_writes_lane _ it env
            (startPlace_writes_lane _ it env
              (startCore_writes_lane ws it env h))))))

private theorem foldl_pushStartWrites_only_lane (t : Table)
    (env : (k : TableKey) → TableVal k) :
    ∀ (its : List Item) (ws : List TWrite),
      (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ w ∈ (foldlQuery (pushStartWrites t) ws its).eval env,
        ∃ lk, w.1 = TableKey.lane lk
  | [], ws, h => h
  | it :: rest, ws, h => by
    unfold foldlQuery
    rw [Query.eval_bind_monad]
    exact foldl_pushStartWrites_only_lane t env rest _
      (pushStartWrites_only_lane t it env ws h)

private theorem pushEndWrites_only_lane (e : Nat)
    (env : (k : TableKey) → TableVal k) (ws : List TWrite)
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ (pushEndWrites ws e).eval env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold pushEndWrites
  simp only [Query.eval_bind_monad]
  have h1 : ∀ w ∈ putLane ws (.ended e) true, ∃ lk, w.1 = TableKey.lane lk :=
    putLane_writes_lane h
  cases (readOverlayLane (putLane ws (.ended e) true) (.item e)).eval env with
  | none => exact h1
  | some it =>
    dsimp only
    cases it.kind with
    | ownership =>
      simp only [beq_iff_eq, reduceCtorEq, Bool.or_self, Bool.false_eq_true, ↓reduceIte,
        pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad]
      exact putLane_writes_lane (putLane_writes_lane h1)
    | given =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, true_or, or_self,
        ↓reduceIte, pure_bind_q]
      cases it.payload with
      | names _ _ =>
        simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
      | body b =>
        cases b with
        | right _ =>
          simp only [Query.eval_bind_monad, Query.eval_pure_monad, pure_bind_q]
          exact putLane_writes_lane h1
        | _ =>
          simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
    | lent =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, or_true, or_self,
        ↓reduceIte, pure_bind_q]
      cases it.payload with
      | names _ _ =>
        simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
      | body b =>
        cases b with
        | right _ =>
          simp only [Query.eval_bind_monad, Query.eval_pure_monad, pure_bind_q]
          exact putLane_writes_lane h1
        | _ =>
          simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
    | key =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, or_self,
        ↓reduceIte, pure_bind_q]
      cases it.holder with
      | person _ =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, pure_bind_q]
        exact putLane_writes_lane h1
      | _ =>
        simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
    | signInWay =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, or_self,
        ↓reduceIte, pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad]
      exact putLane_writes_lane h1
    | maker =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, or_self,
        ↓reduceIte, pure_bind_q]
      cases it.holder with
      | person _ =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, pure_bind_q]
        exact putLane_writes_lane h1
      | _ =>
        simp only [pure_bind_q, Query.eval_pure_monad]; exact h1
    | _ =>
      simp only [Bool.or_eq_true, beq_iff_eq, reduceCtorEq, or_self,
        ↓reduceIte, pure_bind_q, Query.eval_pure_monad]
      exact h1

private theorem foldl_pushEndWrites_only_lane
    (env : (k : TableKey) → TableVal k) :
    ∀ (es : List Nat) (ws : List TWrite),
      (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) →
      ∀ w ∈ (foldlQuery pushEndWrites ws es).eval env,
        ∃ lk, w.1 = TableKey.lane lk
  | [], ws, h => h
  | e :: rest, ws, h => by
    unfold foldlQuery
    rw [Query.eval_bind_monad]
    exact foldl_pushEndWrites_only_lane env rest _
      (pushEndWrites_only_lane e env ws h)

/-- Every write produced by `laneStepQuery` targets a `TableKey.lane` row. -/
theorem laneStepQuery_writes_lane (t : Table) (a : Act)
    (env : (k : TableKey) → TableVal k) :
    ∀ w ∈ RowStep.writes (laneStepQuery t a) env, ∃ lk, w.1 = TableKey.lane lk := by
  unfold RowStep.writes laneStepQuery
  simp only [Query.eval_bind_monad]
  cases (tableAnswer t a).eval env with
  | again _ | used =>
    intro _ h; cases h
  | judged v =>
    dsimp only
    simp only [Query.eval_bind_monad]
    let now := (tableJudgingPoint t a).eval env
    let root := (tableActRoot a).eval env
    let j : Judged := ⟨a, v, now, root⟩
    have hws0 : ∀ (ws0 : List TWrite),
        (∀ w ∈ ws0, ∃ lk, w.1 = TableKey.lane lk) →
        ∀ w ∈ ((if v == Verdict.taken then do
            let newIts : List Item := a.starts.map (fun st => { st with place := a.place, stamp := now })
            let ws1 ← foldlQuery (pushStartWrites t) ws0 newIts
            let ws2 ← foldlQuery pushEndWrites ws1 a.ends
            let prevR ← readOverlayLane ws2 (.reached a.place)
            pure ((Answer.judged v, some j), putLane ws2 (.reached a.place) (now.later prevR))
          else pure ((Answer.judged v, some j), ws0) :
          TQuery ((Answer × Option Judged) × List TWrite)).eval env).2,
          ∃ lk, w.1 = TableKey.lane lk := by
      intro ws0 h0
      by_cases hv : (v == Verdict.taken) = true
      · simp only [hv, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad]
        exact putLane_writes_lane
          (foldl_pushEndWrites_only_lane env a.ends _
            (foldl_pushStartWrites_only_lane t env _ ws0 h0))
      · simp only [hv, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
        exact h0
    cases a.idOk
    · simp only [Bool.false_eq_true, ↓reduceIte, pure_bind_q]
      exact hws0 [] (fun _ h => (by cases h))
    · simp only [↓reduceIte, Query.eval_bind_monad, readLane_eq, Query.eval_read]
      by_cases hnone : (env (.lane (.actHeld a.id))).isNone = true
      · simp only [hnone, ↓reduceIte, pure_bind_q]
        exact hws0 [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
          (fun w hw => by simp only [List.mem_singleton] at hw; subst hw; exact ⟨.actHeld a.id, rfl⟩)
      · simp only [hnone, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
        exact hws0 [] (fun _ h => (by cases h))

theorem tableEnv_applyWrites (tb : LaneTables) (bt : BaseTables) (clamped : Bool)
    (ws : List TWrite) (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    tableEnv (tb.applyWrites ws) bt clamped = applyEnv (tableEnv tb bt clamped) ws := by
  funext k
  cases k with
  | lane lk =>
    exact LaneTables.get_applyWrites tb (bt.get clamped) ws hlane lk
  | base bk =>
    symm
    apply applyEnv_frame
    intro hmem
    rcases List.mem_map.mp hmem with ⟨w, hw, heq⟩
    rcases hlane w hw with ⟨lk, hlk⟩
    rw [hlk] at heq
    cases heq

/-! ## 2. Intra-lane disjoint-footprint commutation (from the Frame Lemma) -/

/-- **Intra-Lane Disjoint-Footprint Commutation.**
Derived purely from `RowStep.commute_of_disjoint` (the universal frame lemma):
if two acts `a₁` and `a₂` on the same lane have non-overlapping write/read and
write/write footprints at `(tl.tables, bt)`, running `a₁` then `a₂` gives both
acts the exact same answers and leaves every row of `LaneTables` equal to
running `a₂` then `a₁`. -/
theorem same_lane_disjoint_footprints_commute (t : Table) (bt : BaseTables)
    (tl : TableLine) (a₁ a₂ : Act) (clamped : Bool := true)
    (hW1R2 : ∀ k ∈ (stepWrites t tl.tables bt a₁ clamped).map (·.1),
      k ∉ stepReads t tl.tables bt a₂ clamped)
    (hW2R1 : ∀ k ∈ (stepWrites t tl.tables bt a₂ clamped).map (·.1),
      k ∉ stepReads t tl.tables bt a₁ clamped)
    (hW1W2 : ∀ k ∈ (stepWrites t tl.tables bt a₁ clamped).map (·.1),
      k ∉ (stepWrites t tl.tables bt a₂ clamped).map (·.1)) :
    let (tl₁, ans₁) := tl.step t bt a₁ clamped
    let (tl₁₂, ans₂') := tl₁.step t bt a₂ clamped
    let (tl₂, ans₂) := tl.step t bt a₂ clamped
    let (tl₂₁, ans₁') := tl₂.step t bt a₁ clamped
    ans₁' = ans₁ ∧ ans₂' = ans₂ ∧
    (∀ lk : LaneKey, tl₁₂.tables.get lk = tl₂₁.tables.get lk) := by
  dsimp only
  let env := tableEnv tl.tables bt clamped
  have hcomm := RowStep.commute_of_disjoint
    (laneStepQuery t a₁) (laneStepQuery t a₂) env hW1R2 hW2R1 hW1W2
  dsimp only [RowStep.exec] at hcomm
  have hl₁ := laneStepQuery_writes_lane t a₁ env
  have hl₂ := laneStepQuery_writes_lane t a₂ env
  unfold TableLine.step
  dsimp only
  have he₁ : tableEnv (tl.tables.applyWrites ((laneStepQuery t a₁).eval env).2) bt clamped =
      applyEnv env ((laneStepQuery t a₁).eval env).2 :=
    tableEnv_applyWrites tl.tables bt clamped _ hl₁
  have he₂ : tableEnv (tl.tables.applyWrites ((laneStepQuery t a₂).eval env).2) bt clamped =
      applyEnv env ((laneStepQuery t a₂).eval env).2 :=
    tableEnv_applyWrites tl.tables bt clamped _ hl₂
  rw [he₁, he₂]
  rcases hcomm with ⟨ha₁, ha₂, henv_eq⟩
  refine ⟨congrArg Prod.fst ha₁, congrArg Prod.fst ha₂, ?_⟩
  intro lk
  have hl₂' := laneStepQuery_writes_lane t a₂ (applyEnv env ((laneStepQuery t a₁).eval env).2)
  have hl₁' := laneStepQuery_writes_lane t a₁ (applyEnv env ((laneStepQuery t a₂).eval env).2)
  have hget₁₂ :
      ((tl.tables.applyWrites ((laneStepQuery t a₁).eval env).2).applyWrites
        ((laneStepQuery t a₂).eval (applyEnv env ((laneStepQuery t a₁).eval env).2)).2).get lk =
      applyEnv (applyEnv env ((laneStepQuery t a₁).eval env).2)
        ((laneStepQuery t a₂).eval (applyEnv env ((laneStepQuery t a₁).eval env).2)).2 (.lane lk) := by
    rw [← he₁]
    exact LaneTables.get_applyWrites _ (bt.get clamped) _ (he₁ ▸ hl₂') lk
  have hget₂₁ :
      ((tl.tables.applyWrites ((laneStepQuery t a₂).eval env).2).applyWrites
        ((laneStepQuery t a₁).eval (applyEnv env ((laneStepQuery t a₂).eval env).2)).2).get lk =
      applyEnv (applyEnv env ((laneStepQuery t a₂).eval env).2)
        ((laneStepQuery t a₁).eval (applyEnv env ((laneStepQuery t a₂).eval env).2)).2 (.lane lk) := by
    rw [← he₂]
    exact LaneTables.get_applyWrites _ (bt.get clamped) _ (he₂ ▸ hl₁') lk
  rw [hget₁₂, hget₂₁]
  exact henv_eq (.lane lk)

/-! ### Concrete `Table.v3` witness: concurrent `.row` writes on `.part 0` and `.part 1` -/

def v3DemoBase : BaseRecord :=
  [{ ways := [0], signedIn := [1], keys := [], makers := [(Party.person 1, 1)] }]

def v3MakeOpenLaneAct : Act :=
  { id := .picked (.person 1) 1
    sender := { who := .person 1, verifier := 0 }
    place := .fixed
    starts := [
      { id := 1, kind := .lane, holder := .system, payload := .body .none },
      { id := 2, kind := .ownerState, holder := .system, slot := some (0, 0),
        payload := .body (.owners { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) },
      { id := 3, kind := .ownership, holder := .person 1, payload := .body .none }
    ] }

def v3GivePart0WriteAct : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 0 }
    place := .part 0
    standsOn := [3]
    starts := [
      { id := 20, kind := .given, holder := .person 2, src := some 3,
        payload := .body (.right { part := 0, see := true, write := true }) }
    ] }

def v3GivePart1WriteAct : Act :=
  { id := .picked (.person 1) 3
    sender := { who := .person 1, verifier := 0 }
    place := .part 1
    standsOn := [3]
    starts := [
      { id := 30, kind := .given, holder := .person 3, src := some 3,
        payload := .body (.right { part := 1, see := true, write := true }) }
    ] }

def v3TwoPartsLine : TableLine :=
  tableRun Table.v3 v3DemoBase {} [v3MakeOpenLaneAct, v3GivePart0WriteAct, v3GivePart1WriteAct]

def v3WritePart0Act : Act :=
  { id := .picked (.person 2) 10
    sender := { who := .person 2, verifier := 0 }
    place := .part 0
    standsOn := [20]
    starts := [
      { id := 100, kind := .row, holder := .person 2, slot := some (0, 0), src := some 20,
        payload := .body (.row (.value 42)) }
    ] }

def v3WritePart1Act : Act :=
  { id := .picked (.person 3) 10
    sender := { who := .person 3, verifier := 0 }
    place := .part 1
    standsOn := [30]
    starts := [
      { id := 200, kind := .row, holder := .person 3, slot := some (0, 0), src := some 30,
        payload := .body (.row (.value 99)) }
    ] }

/-! ### Universal intra-lane commutation for concurrent row appends on distinct parts -/

/-- `q.avoids P env` holds when no dynamic point read of `q` on `env` satisfies `P`. -/
def Query.avoids {K : Type} {V : K → Type} {α : Type}
    (P : K → Prop) (env : (k : K) → V k) (q : Query K V α) : Prop :=
  ∀ k ∈ q.reads env, ¬ P k

private theorem avoids_pure {K : Type} {V : K → Type} {α : Type}
    {P : K → Prop} {env : (k : K) → V k} (x : α) :
    (pure x : Query K V α).avoids P env :=
  fun _ h => by cases h

private theorem avoids_read {K : Type} {V : K → Type}
    {P : K → Prop} {env : (k : K) → V k} {k : K} (hk : ¬ P k) :
    (Query.read k : Query K V (V k)).avoids P env := by
  intro k' hm
  simp only [Query.reads_read, List.mem_singleton] at hm
  exact hm ▸ hk

private theorem avoids_bind {K : Type} {V : K → Type} {α β : Type}
    {P : K → Prop} {env : (k : K) → V k}
    {q : Query K V α} {f : α → Query K V β}
    (hq : q.avoids P env) (hf : (f (q.eval env)).avoids P env) :
    (q >>= f).avoids P env := by
  intro k hm
  rw [Query.reads_bind_monad] at hm
  rcases List.mem_append.mp hm with h1 | h2
  · exact hq k h1
  · exact hf k h2

private theorem avoids_map {K : Type} {V : K → Type} {α β : Type}
    {P : K → Prop} {env : (k : K) → V k} {q : Query K V α} (f : α → β)
    (hq : q.avoids P env) : (f <$> q).avoids P env := by
  intro k hm
  rw [Query.reads_map_monad] at hm
  exact hq k hm

private theorem avoids_ite {K : Type} {V : K → Type} {α : Type}
    {P : K → Prop} {env : (k : K) → V k} (c : Prop) [Decidable c]
    {tq eq : Query K V α}
    (ht : c → tq.avoids P env) (he : ¬ c → eq.avoids P env) :
    (if c then tq else eq).avoids P env := by
  by_cases hc : c
  · simp only [hc, ↓reduceIte]; exact ht hc
  · simp only [hc, ↓reduceIte]; exact he hc

private theorem avoids_allQuery {K : Type} {V : K → Type} {α : Type}
    {P : K → Prop} {env : (k : K) → V k} {f : α → Query K V Bool} :
    ∀ {xs : List α}, (∀ x ∈ xs, (f x).avoids P env) → (allQuery f xs).avoids P env
  | [], _ => avoids_pure true
  | x :: xs, h => by
    unfold allQuery
    exact avoids_bind (h x (List.Mem.head _))
      (avoids_ite _ (fun _ => avoids_allQuery (fun y hy => h y (List.Mem.tail _ hy)))
                    (fun _ => avoids_pure false))

private theorem avoids_anyQuery {K : Type} {V : K → Type} {α : Type}
    {P : K → Prop} {env : (k : K) → V k} {f : α → Query K V Bool} :
    ∀ {xs : List α}, (∀ x ∈ xs, (f x).avoids P env) → (anyQuery f xs).avoids P env
  | [], _ => avoids_pure false
  | x :: xs, h => by
    unfold anyQuery
    exact avoids_bind (h x (List.Mem.head _))
      (avoids_ite _ (fun _ => avoids_pure true)
                    (fun _ => avoids_anyQuery (fun y hy => h y (List.Mem.tail _ hy))))

private theorem avoids_mapQuery {K : Type} {V : K → Type} {α β : Type}
    {P : K → Prop} {env : (k : K) → V k} {f : α → Query K V β} :
    ∀ {xs : List α}, (∀ x ∈ xs, (f x).avoids P env) → (mapQuery f xs).avoids P env
  | [], _ => avoids_pure []
  | x :: xs, h => by
    unfold mapQuery
    exact avoids_bind (h x (List.Mem.head _))
      (avoids_bind (avoids_mapQuery (fun y hy => h y (List.Mem.tail _ hy)))
        (avoids_pure _))

private theorem avoids_filterMapQuery {K : Type} {V : K → Type} {α β : Type}
    {P : K → Prop} {env : (k : K) → V k} {f : α → Query K V (Option β)} :
    ∀ {xs : List α}, (∀ x ∈ xs, (f x).avoids P env) → (filterMapQuery f xs).avoids P env
  | [], _ => avoids_pure []
  | x :: xs, h => by
    unfold filterMapQuery
    apply avoids_bind (h x (List.Mem.head _))
    apply avoids_bind (avoids_filterMapQuery (fun y hy => h y (List.Mem.tail _ hy)))
    cases (f x).eval env <;> exact avoids_pure _

private theorem avoids_readOverlay [DecidableEq K] {V : K → Type}
    {P : K → Prop} {env : (k : K) → V k} (ws : List (RowWrite K V)) {k : K}
    (hk : ¬ P k) : (readOverlay ws k).avoids P env := by
  unfold readOverlay
  cases latestPending ws k with
  | some _ => exact avoids_pure _
  | none => exact avoids_read hk

/-- A single-row append act on `.part partNo` standing on `[srcId]`. -/
def mkRowAppendAct (aid : ActId) (sender : Sender) (partNo : Nat) (srcId : Nat)
    (rowId : Nat) (slot : Option (Nat × Nat)) (val : RowVal) (stamp : Stamp := {}) : Act :=
  { id := aid
    sender := sender
    place := .part partNo
    stamp := stamp
    standsOn := [srcId]
    starts := [
      { id := rowId, kind := .row, holder := sender.who, slot := slot, src := some srcId,
        payload := .body (.row val) }
    ] }

/-- Syntactic over-approximation of the write footprint of a single-row append
on `.part partNo` with act id `aid` and new row id `rowId`. -/
def isPartAppendWriteKey (partNo : Nat) (aid : ActId) (rowId : Nat) : TableKey → Prop
  | .lane (.actHeld a) => a = aid
  | .lane (.item i) => i = rowId
  | .lane (.itemMeta i) => i = rowId
  | .lane (.slotLatest .row (.part p) _) => p = partNo
  | .lane (.cellLive (.part p) _) => p = partNo
  | .lane (.rowCount (.part p)) => p = partNo
  | .lane (.quota _ (.part p)) => p = partNo
  | .lane (.reached (.part p)) => p = partNo
  | _ => False

private theorem putLane_preserves_keyPred {P : TableKey → Prop}
    {ws : List TWrite} {lk : LaneKey} {v : LaneVal lk}
    (hws : ∀ k ∈ ws.map (·.1), P k) (hk : P (.lane lk)) :
    ∀ k ∈ (putLane ws lk v).map (·.1), P k := by
  intro k hm
  rcases mem_putWrite_keys ws (.lane lk) v hm with rfl | hmem
  · exact hk
  · exact hws k hmem

private theorem mkRowAppendAct_writes_in (tb : LaneTables) (bt : BaseTables)
    (aid : ActId) (sender : Sender) (partNo srcId rowId : Nat)
    (slot : Option (Nat × Nat)) (val : RowVal) (stamp : Stamp) (clamped : Bool) :
    ∀ k ∈ (stepWrites Table.v3 tb bt
        (mkRowAppendAct aid sender partNo srcId rowId slot val stamp) clamped).map (·.1),
      isPartAppendWriteKey partNo aid rowId k := by
  let a := mkRowAppendAct aid sender partNo srcId rowId slot val stamp
  let env := tableEnv tb bt clamped
  change ∀ k ∈ ((laneStepQuery Table.v3 a).eval env).2.map (·.1), _
  unfold laneStepQuery
  rw [Query.eval_bind_monad]
  cases (tableAnswer Table.v3 a).eval env with
  | again _ | used =>
    intro _ h; cases h
  | judged v =>
    dsimp only
    simp only [Query.eval_bind_monad]
    let now := (tableJudgingPoint Table.v3 a).eval env
    let root := (tableActRoot a).eval env
    let j : Judged := ⟨a, v, now, root⟩
    let it : Item :=
      { id := rowId, kind := .row, holder := sender.who, slot := slot, src := some srcId,
        payload := .body (.row val), place := .part partNo, stamp := now }
    have hit_push : ∀ (ws0 : List TWrite),
        (∀ k ∈ ws0.map (·.1), isPartAppendWriteKey partNo aid rowId k) →
        ∀ k ∈ ((pushStartWrites Table.v3 ws0 it).eval env).map (·.1),
          isPartAppendWriteKey partNo aid rowId k := by
      intro ws0 h0
      unfold pushStartWrites
      simp only [Query.eval_bind_monad]
      have h1 : ∀ k ∈ ((startCore ws0 it).eval env).map (·.1),
          isPartAppendWriteKey partNo aid rowId k := by
        unfold startCore
        dsimp only [it]
        simp only [Bool.not_false, ↓reduceIte, Query.eval_pure_monad]
        exact putLane_preserves_keyPred
          (putLane_preserves_keyPred
            (putLane_preserves_keyPred h0 rfl) rfl) rfl
      have h2 : ∀ ws1, (∀ k ∈ ws1.map (·.1), isPartAppendWriteKey partNo aid rowId k) →
          ∀ k ∈ ((startPlace ws1 it).eval env).map (·.1),
            isPartAppendWriteKey partNo aid rowId k := by
        intro ws1 h_1
        unfold startPlace
        dsimp only [it]
        simp only [beq_self_eq_true, beq_iff_eq, reduceCtorEq, Bool.false_eq_true, ↓reduceIte,
          pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad]
        exact putLane_preserves_keyPred (putLane_preserves_keyPred h_1 rfl) rfl
      have h3 : ∀ ws2, (∀ k ∈ ws2.map (·.1), isPartAppendWriteKey partNo aid rowId k) →
          ∀ k ∈ ((startQuota ws2 it).eval env).map (·.1),
            isPartAppendWriteKey partNo aid rowId k := by
        intro ws2 h_2
        unfold startQuota
        dsimp only [it]
        simp only [beq_self_eq_true, Bool.true_or, ↓reduceIte, Query.eval_bind_monad]
        cases (readOverlayLane ws2 (.itemMeta srcId)).eval env with
        | none => exact h_2
        | some pair =>
          rcases pair with ⟨r, _⟩
          simp only [Query.eval_bind_monad, Query.eval_pure_monad]
          exact putLane_preserves_keyPred h_2 rfl
      have hgov : ∀ ws3, (startGov ws3 it).eval env = ws3 := fun _ => rfl
      have hrights : ∀ ws3, (startRights ws3 it).eval env = ws3 := fun _ => rfl
      have hchal : ∀ ws3, (startChallenge Table.v3 ws3 it).eval env = ws3 := by
        have hhelper : ∀ (who : Party) (ws3 : List TWrite) (st : Stamp),
            (startChallenge Table.v3 ws3
              { id := rowId, kind := .row, holder := who, slot := slot, src := some srcId,
                payload := .body (.row val), place := .part partNo, stamp := st }).eval env = ws3 := by
          intro who ws3 st
          cases who <;> simp [startChallenge, answers, Table.v3]
        intro ws3
        exact hhelper sender.who ws3 now
      have hbase : ∀ ws3, (startBase ws3 it).eval env = ws3 := fun _ => rfl
      rw [hgov, hrights, hchal, hbase]
      exact h3 _ (h2 _ h1)
    have hws0 : ∀ (ws0 : List TWrite),
        (∀ k ∈ ws0.map (·.1), isPartAppendWriteKey partNo aid rowId k) →
        ∀ k ∈ ((if v == Verdict.taken then do
            let newIts : List Item := a.starts.map (fun st => { st with place := a.place, stamp := now })
            let ws1 ← foldlQuery (pushStartWrites Table.v3) ws0 newIts
            let ws2 ← foldlQuery pushEndWrites ws1 a.ends
            let prevR ← readOverlayLane ws2 (.reached a.place)
            pure ((Answer.judged v, some j), putLane ws2 (.reached a.place) (now.later prevR))
          else pure ((Answer.judged v, some j), ws0) :
          TQuery ((Answer × Option Judged) × List TWrite)).eval env).2.map (·.1),
          isPartAppendWriteKey partNo aid rowId k := by
      intro ws0 h0
      by_cases hv : (v == Verdict.taken) = true
      · simp only [hv, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad]
        dsimp only [a, mkRowAppendAct, List.map, foldlQuery]
        simp only [Query.eval_bind_monad, Query.eval_pure_monad]
        exact putLane_preserves_keyPred (hit_push ws0 h0) rfl
      · simp only [hv, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
        exact h0
    cases a.idOk
    · simp only [Bool.false_eq_true, ↓reduceIte, pure_bind_q]
      exact hws0 [] (fun _ h => by cases h)
    · simp only [↓reduceIte, Query.eval_bind_monad, readLane_eq, Query.eval_read]
      by_cases hnone : (env (.lane (.actHeld a.id))).isNone = true
      · simp only [hnone, ↓reduceIte, pure_bind_q]
        exact hws0 [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
          (fun k hk => by simp only [List.map, List.mem_singleton] at hk; subst hk; rfl)
      · simp only [hnone, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
        exact hws0 [] (fun _ h => by cases h)

private theorem PrefixChain.hangs_src_mem {started : List Item}
    (hc : PrefixChain started) :
    ∀ {it : Item}, it ∈ started → it.hangs = true →
      ∃ j, it.src = some j ∧ j ∈ started.map (·.id) := by
  induction hc with
  | nil => intro _ hm; cases hm
  | @snoc xs x _ _ hhang _ _ _ _ ih =>
    intro it hit hh
    rcases List.mem_append.mp hit with h1 | h2
    · rcases ih h1 hh with ⟨j, hsrc, hj⟩
      exact ⟨j, hsrc, by rw [List.map_append]; exact List.mem_append_left _ hj⟩
    · simp only [List.mem_singleton] at h2
      subst h2
      rcases hhang hh with ⟨j, hsrc, hj⟩
      exact ⟨j, hsrc, by rw [List.map_append]; exact List.mem_append_left _ hj⟩

private theorem mkRowAppendAct_reads_avoid
    {l : Line} {tb : LaneTables} (bt : BaseTables) (clamped : Bool)
    (hmatch : MatchesFold Table.v3 l tb) (hwf : StateWf l.state)
    (part₁ part₂ : Nat) (aid₁ aid₂ : ActId) (sender₂ : Sender)
    (src₂ rowId₁ rowId₂ : Nat) (slot₂ : Option (Nat × Nat)) (val₂ : RowVal) (stamp₂ : Stamp)
    (hpart : part₁ ≠ part₂)
    (haid : aid₁ ≠ aid₂)
    (hrow : rowId₁ ≠ rowId₂)
    (hsrc : rowId₁ ≠ src₂)
    (hfresh₁ : tb.get (.item rowId₁) = none)
    (hsrc_kind : ∀ it, tb.get (.item src₂) = some it → it.kind ≠ .row ∨ it.place ≠ .part part₁) :
    ∀ k ∈ stepReads Table.v3 tb bt
        (mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂) clamped,
      ¬ isPartAppendWriteKey part₁ aid₁ rowId₁ k := by
  let env := tableEnv tb bt clamped
  let P := isPartAppendWriteKey part₁ aid₁ rowId₁
  let a₂ := mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂
  change (laneStepQuery Table.v3 a₂).avoids P env
  have hnot_mem₁ : rowId₁ ∉ l.state.started.map (·.id) := by
    have hf : find l.state.started rowId₁ = none := by
      have hfm := hmatch (.item rowId₁)
      dsimp only [foldLaneVal] at hfm
      rw [← hfm]
      exact hfresh₁
    exact find_eq_none_iff_not_mem_ids.mp hf
  have hne_of_mem : ∀ {i : Nat}, i ∈ l.state.started.map (·.id) → i ≠ rowId₁ :=
    fun hm heq => hnot_mem₁ (heq ▸ hm)
  have hwalk_avoids : ∀ (fuel : Nat) {curr : Nat},
      curr ∈ l.state.started.map (·.id) → (walkChainLive fuel curr).avoids P env := by
    intro fuel
    induction fuel with
    | zero => intro _ _; exact avoids_pure false
    | succ f ih =>
      intro curr hcurr
      unfold walkChainLive
      apply avoids_bind (avoids_read (show ¬ P (.lane (.item curr)) from hne_of_mem hcurr))
      dsimp only [env, readLane, Query.eval, Query.read, tableEnv]
      rw [hmatch (.item curr), foldLaneVal]
      cases hfc : find l.state.started curr with
      | none => exact avoids_pure false
      | some cit =>
        dsimp only
        apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
        apply avoids_ite
        · intro _; exact avoids_pure false
        · intro _
          apply avoids_ite
          · intro _; exact avoids_pure true
          · intro hnh
            have hh : cit.hangs = true := by cases h : cit.hangs <;> simp_all
            rcases hwf.chain.hangs_src_mem (find_mem_list hfc) hh with ⟨j, hsrc_j, hj_mem⟩
            rw [hsrc_j]
            exact ih hj_mem
  have hstands_avoids : ∀ {i : Nat}, i ≠ rowId₁ →
      (∀ it, find l.state.started i = some it →
        i ∈ l.state.started.map (·.id) ∧ (it.kind ≠ .row ∨ it.place ≠ .part part₁)) →
      (tableStands i).avoids P env := by
    intro i hne hi_prop
    unfold tableStands
    apply avoids_bind (avoids_read (show ¬ P (.lane (.item i)) from hne))
    dsimp only [env, readLane, Query.eval, Query.read, tableEnv]
    rw [hmatch (.item i), foldLaneVal]
    cases hfi : find l.state.started i with
    | none => exact avoids_pure false
    | some it =>
      rcases hi_prop it hfi with ⟨hi_mem, hkp⟩
      dsimp only
      apply avoids_ite
      · intro _
        apply avoids_bind
        · apply avoids_read
          simp only [P, isPartAppendWriteKey]
          cases hk : it.kind <;> cases hpl : it.place <;>
            simp_all [Place.part.injEq]
        · exact avoids_pure _
      · intro _
        apply avoids_bind (avoids_read (show ¬ P (.lane (.itemMeta i)) from hne))
        exact hwalk_avoids _ hi_mem
  have hsrc₂_stands : (tableStands src₂).avoids P env := by
    apply hstands_avoids (Ne.symm hsrc)
    intro it hfit
    refine ⟨find_isSome_iff_mem_ids.mp (by rw [hfit]; rfl), ?_⟩
    apply hsrc_kind it
    rw [hmatch (.item src₂), foldLaneVal, hfit]
  have hmaySee_avoids : ∀ (who : Party), (tableMaySee who (.part part₂)).avoids P env := by
    intro who
    unfold tableMaySee
    dsimp only
    apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
    apply avoids_bind
    · apply avoids_anyQuery
      intro oid hoid
      change oid ∈ tb.get (.partyOwners who) at hoid
      rw [hmatch (.partyOwners who), foldLaneVal] at hoid
      rcases List.mem_map.mp hoid with ⟨r, hr_f, rfl⟩
      rcases List.mem_filter.mp hr_f with ⟨hr_mem, hpred⟩
      have hr_id_mem : r.id ∈ l.state.started.map (·.id) := List.mem_map_of_mem hr_mem
      have hfr : find l.state.started r.id = some r := find_of_mem_nodup hwf.chain.nodup hr_mem
      have hr_kind : r.kind = .ownership := by
        simp only [Bool.and_eq_true, beq_iff_eq] at hpred; exact hpred.1.1
      exact hstands_avoids (hne_of_mem hr_id_mem) (fun it hfit => by
        rw [hfr] at hfit; injection hfit with heq; subst heq
        exact ⟨hr_id_mem, Or.inl (by rw [hr_kind]; decide)⟩)
    · apply avoids_ite
      · intro _; exact avoids_pure true
      · intro _
        apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
        apply avoids_anyQuery
        intro rid hrid
        change rid ∈ tb.get (.rightsByHolderPart who part₂) at hrid
        rw [hmatch (.rightsByHolderPart who part₂), foldLaneVal] at hrid
        rcases List.mem_map.mp hrid with ⟨r, hr_f, rfl⟩
        rcases List.mem_filter.mp hr_f with ⟨hr_mem, hpred⟩
        have hr_id_mem : r.id ∈ l.state.started.map (·.id) := List.mem_map_of_mem hr_mem
        have hfr : find l.state.started r.id = some r := find_of_mem_nodup hwf.chain.nodup hr_mem
        have hr_not_row : r.kind ≠ .row := by
          simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hpred
          rcases hpred.1.1.1 with hk | hk <;> rw [hk] <;> decide
        apply avoids_bind (avoids_read (show ¬ P (.lane (.item r.id)) from hne_of_mem hr_id_mem))
        dsimp only [readLane, Query.eval, Query.read, TableVal, LaneVal]
        cases env (.lane (.item r.id)) with
        | none => exact avoids_pure false
        | some rit =>
          dsimp only
          apply avoids_ite
          · intro _
            exact hstands_avoids (hne_of_mem hr_id_mem) (fun it hfit => by
              rw [hfr] at hfit; injection hfit with heq; subst heq
              exact ⟨hr_id_mem, Or.inl hr_not_row⟩)
          · intro _; exact avoids_pure false
  have hjp_avoids : (tableJudgingPoint Table.v3 a₂).avoids P env := by
    unfold tableJudgingPoint
    simp only [Table.v3, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    exact avoids_bind
      (avoids_read (show ¬ P (.lane (.reached (.part part₂))) from Ne.symm hpart))
      (avoids_pure _)
  have hroot_avoids : (tableActRoot a₂).avoids P env := by
    unfold tableActRoot
    dsimp only [a₂, mkRowAppendAct]
    cases sender₂.who with
    | person _ => exact avoids_pure _
    | _ =>
      unfold tableStood
      apply avoids_bind
      · apply avoids_map
        apply avoids_filterMapQuery
        intro i hi
        simp only [List.mem_singleton] at hi
        subst i
        exact avoids_read (show ¬ P (.lane (.item src₂)) from Ne.symm hsrc)
      · dsimp only [filterMapQuery]
        simp only [Query.eval_map_monad, Query.eval_bind_monad, Query.eval_pure_monad,
          readLane_eq, Query.eval_read]
        cases hget_src : env (.lane (.item src₂)) with
        | none => exact avoids_pure _
        | some sit =>
          by_cases hhold : (sit.holder == sender₂.who) = true
          · simp only [Query.eval_pure_monad, List.filter, hhold, ↓reduceIte, List.head?_cons]
            have hsit_id : sit.id = src₂ := by
              have hfs : find l.state.started src₂ = some sit := by
                have hfm := hmatch (.item src₂)
                dsimp only [foldLaneVal] at hfm
                rw [← hfm]
                exact hget_src
              exact find_id_eq hfs
            rw [hsit_id]
            unfold tableRootHolder
            apply avoids_bind
            · exact avoids_bind
                (avoids_read (show ¬ P (.lane (.itemMeta src₂)) from Ne.symm hsrc))
                (avoids_pure _)
            · exact avoids_pure _
          · simp only [Query.eval_pure_monad, List.filter, hhold, Bool.false_eq_true, ↓reduceIte, List.head?_nil]
            exact avoids_pure _
  have hopen_avoids : (tableOpenFor Table.v3).avoids P env := by
    unfold tableOpenFor tableUnmade
    simp only [Table.v3, ↓reduceIte]
    apply avoids_bind
    · exact avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
        (avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey])) (avoids_pure _))
    · apply avoids_ite
      · intro _; exact avoids_pure _
      · intro _
        apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
        dsimp only [readLane, Query.eval, Query.read, TableVal, LaneVal]
        cases env (.lane .firstLane) with
        | none => exact avoids_pure _
        | some _ =>
          exact avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey])) (avoids_pure _)
  have hlvl_avoids : ∀ now, (tableLevelAt Table.v3 now a₂).avoids P env := by
    intro now
    unfold tableLevelAt
    have hactLvl : (tableActLevel Table.v3 a₂).avoids P env := by
      unfold tableActLevel
      dsimp only [a₂, mkRowAppendAct, Table.v3, Table.entry, mapQuery]
      exact avoids_pure _
    have hcts : Table.v3.closedTakesSilence = true := rfl
    rw [hcts]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    unfold tableOwnerState
    apply avoids_bind
    · exact avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey])) (avoids_pure _)
    · simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq, Query.eval_read]
      cases env (.lane .ownerState) with
      | none =>
        dsimp only
        simp only [pure_bind_q, Bool.false_eq_true, ↓reduceIte]
        exact hactLvl
      | some oit =>
        dsimp only
        cases oit.payload with
        | names _ _ =>
          dsimp only
          simp only [pure_bind_q, Bool.false_eq_true, ↓reduceIte]
          exact hactLvl
        | body b =>
          cases b with
          | owners os =>
            dsimp only
            apply avoids_bind
            · apply avoids_filterMapQuery
              intro i hi
              simp only [a₂, mkRowAppendAct, List.mem_singleton] at hi
              subst i
              exact avoids_read (show ¬ P (.lane (.item src₂)) from Ne.symm hsrc)
            · apply avoids_bind
              · unfold tableBySilence tableTimedOut
                dsimp only [a₂, mkRowAppendAct, startsState, List.findSome?]
                exact avoids_pure false
              · exact avoids_ite _ (fun _ => avoids_pure 0) (fun _ => hactLvl)
          | _ =>
            dsimp only
            simp only [pure_bind_q, Bool.false_eq_true, ↓reduceIte]
            exact hactLvl
  have hplaced_avoids : (tablePlaced Table.v3 a₂).avoids P env := by
    unfold tablePlaced
    dsimp only [a₂, mkRowAppendAct, Table.v3, Table.entry, Sits.admits, allQuery]
    exact avoids_pure _
  have hjudge_avoids : (tableJudge Table.v3 a₂).avoids P env := by
    unfold tableJudge
    apply avoids_bind hjp_avoids
    let now := (tableJudgingPoint Table.v3 a₂).eval env
    let siPt := if Table.v3.signInAtJudging then now.base else a₂.stamp.base
    apply avoids_bind
    · -- `tableLiveWith`
      unfold tableLiveWith
      apply avoids_bind
      · apply avoids_allQuery
        intro st hst
        simp only [a₂, mkRowAppendAct, List.mem_singleton] at hst
        subst st
        exact avoids_map _ (avoids_read (show ¬ P (.lane (.item rowId₂)) from Ne.symm hrow))
      · apply avoids_ite
        · intro _; exact avoids_pure false
        · intro _
          apply avoids_ite
          · intro _; exact avoids_pure false
          · intro _
            apply avoids_bind (avoids_pure true)
            apply avoids_ite
            · intro _; exact avoids_pure false
            · intro _
              apply avoids_bind
              · apply avoids_allQuery
                intro i hi
                simp only [a₂, mkRowAppendAct, List.mem_singleton] at hi
                subst i
                exact hsrc₂_stands
              · apply avoids_ite
                · intro _; exact avoids_pure false
                · intro _
                  apply avoids_allQuery
                  intro st hst
                  simp only [a₂, mkRowAppendAct, List.mem_singleton] at hst
                  subst st
                  exact avoids_pure true
    · apply avoids_ite
      · intro _; exact avoids_pure _
      · intro _
        apply avoids_bind
        · -- `tableBacked`
          unfold tableBacked
          apply avoids_bind hplaced_avoids
          apply avoids_ite
          · intro _; exact avoids_pure false
          · intro _
            have hbk_cont : ∀ (verOk : Bool),
                (if !verOk then pure false
                 else do
                   let ms ← tableMustSign Table.v3 a₂
                   let sigOk ← if !ms then pure true else tableSigned a₂ siPt
                   if !sigOk then pure false
                   else do
                     let mine ← tableStood a₂
                     if !(!Table.v3.causes || tableCaused Table.v3 a₂ mine) then pure false
                     else do
                       let stoodItems ← filterMapQuery (fun i => readLane (.item i)) a₂.standsOn
                       if !stoodItems.all (fun (it : Item) =>
                           !(it.kind == Kind.ownership || it.kind == Kind.given || it.kind == Kind.lent) ||
                             it.holder == a₂.sender.who) then
                         pure false
                       else do
                         let stOk ← allQuery (tableStartBacked Table.v3 a₂ now siPt mine) a₂.starts
                         if !stOk then pure false
                         else allQuery (tableEndBacked Table.v3 a₂ now mine) a₂.ends).avoids P env := by
              intro verOk
              apply avoids_ite
              · intro _; exact avoids_pure false
              · intro _
                have hms : (tableMustSign Table.v3 a₂).eval env = false := rfl
                have hms_av : (tableMustSign Table.v3 a₂).avoids P env := avoids_pure false
                apply avoids_bind hms_av
                rw [hms]
                simp only [Bool.not_false, ↓reduceIte, pure_bind_q, Bool.false_eq_true]
                apply avoids_bind
                · unfold tableStood
                  apply avoids_map
                  apply avoids_filterMapQuery
                  intro i hi
                  simp only [a₂, mkRowAppendAct, List.mem_singleton] at hi
                  subst i
                  exact avoids_read (show ¬ P (.lane (.item src₂)) from Ne.symm hsrc)
                · apply avoids_ite
                  · intro _; exact avoids_pure false
                  · intro _
                    apply avoids_bind
                    · apply avoids_filterMapQuery
                      intro i hi
                      simp only [a₂, mkRowAppendAct, List.mem_singleton] at hi
                      subst i
                      exact avoids_read (show ¬ P (.lane (.item src₂)) from Ne.symm hsrc)
                    · apply avoids_ite
                      · intro _; exact avoids_pure false
                      · intro _
                        apply avoids_bind
                        · apply avoids_allQuery
                          intro st hst
                          simp only [a₂, mkRowAppendAct, List.mem_singleton] at hst
                          subst st
                          have hent_row : Table.v3.entry .row =
                              { startedBy := .write, sits := .part, level := .is 3,
                                lasts := .untilReplaced, naming := .may } := rfl
                          have hpy_ok : (tablePayloadOk Table.v3 a₂ siPt
                              { id := rowId₂, kind := .row, holder := sender₂.who,
                                slot := slot₂, src := some src₂,
                                payload := .body (.row val₂) }).avoids P env := avoids_pure true
                          have hpy_ev : (tablePayloadOk Table.v3 a₂ siPt
                              { id := rowId₂, kind := .row, holder := sender₂.who,
                                slot := slot₂, src := some src₂,
                                payload := .body (.row val₂) }).eval env = true := rfl
                          unfold tableStartBacked
                          dsimp only
                          rw [hent_row]
                          dsimp only
                          apply avoids_bind
                          · unfold tableMakes tableUnmade
                            have hlm : Table.v3.lanesAreMade = true := rfl
                            rw [hlm]
                            simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
                            apply avoids_bind
                            · exact avoids_bind
                                (avoids_read (by simp [P, isPartAppendWriteKey]))
                                (avoids_bind
                                  (avoids_read (by simp [P, isPartAppendWriteKey]))
                                  (avoids_pure _))
                            · exact avoids_pure _
                          · simp only [Bool.not_false, ↓reduceIte, Bool.true_and]
                            apply avoids_ite
                            · intro _; exact avoids_pure false
                            · intro _
                              apply avoids_bind hpy_ok
                              rw [hpy_ev]
                              simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
                              exact avoids_pure _
                        · exact avoids_ite _ (fun _ => avoids_pure false)
                            (fun _ => avoids_pure true)
            by_cases hvor : (a₂.sender.who == .system || (Table.v3.causes && a₂.sender.who.isReaction)) = true
            · simp only [hvor, ↓reduceIte, pure_bind_q]
              exact hbk_cont true
            · simp only [hvor, Bool.false_eq_true, ↓reduceIte]
              apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
              simp only [pure_bind_q]
              exact hbk_cont _
        · apply avoids_ite
          · intro _
            exact avoids_bind hplaced_avoids (avoids_pure _)
          · intro _
            apply avoids_bind
            · -- `tableRefuser`
              unfold tableRefuser
              apply avoids_bind hopen_avoids
              apply avoids_bind (hlvl_avoids now)
              let lvl := (tableLevelAt Table.v3 now a₂).eval env
              apply avoids_ite; · intro _; exact avoids_pure _
              intro _
              apply avoids_ite; · intro _; exact avoids_pure _
              intro _
              apply avoids_ite; · intro _; exact avoids_pure _
              intro _
              apply avoids_ite; · intro _; exact avoids_pure _
              intro _
              apply avoids_bind
              · apply avoids_allQuery
                intro st hst
                simp only [a₂, mkRowAppendAct, List.mem_singleton] at hst
                subst st
                exact avoids_pure true
              · apply avoids_ite; · intro _; exact avoids_pure _
                intro _
                have hno_lane : a₂.starts.any (fun st => st.kind == .lane) = false := rfl
                rw [hno_lane]
                simp only [Bool.and_false, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
                apply avoids_ite; · intro _; exact avoids_pure _
                intro _
                have hlim_cont : ∀ (limFail : Bool),
                    (if limFail then pure (some Why.limit)
                     else if 3 ≤ lvl then do
                       let canSee ← tableMaySee a₂.sender.who a₂.place
                       let rs ← tableRulesOf Table.v3 a₂.place
                       let psc ← readBase (.policy now.base)
                       let ruleFail ← anyQuery (fun (st : Start) =>
                         if st.kind != Kind.row then pure false
                         else do
                           let localObj ← anyQuery (tableRuleObjects Table.v3.code.rulesBySee canSee a₂.place · st) rs
                           if localObj then pure true
                           else
                             let canSeeGlob := if Table.v3.code.globalByAct then false else canSee
                             anyQuery (tableRuleObjects Table.v3.code.rulesBySee canSeeGlob a₂.place · st) psc.globalRules)
                         a₂.starts
                       pure (if ruleFail then some .rule else none)
                     else pure none).avoids P env := by
                  intro limFail
                  apply avoids_ite; · intro _; exact avoids_pure _
                  intro _
                  apply avoids_ite
                  · intro _
                    apply avoids_bind (hmaySee_avoids sender₂.who)
                    apply avoids_bind
                    · unfold tableRulesOf
                      exact avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
                        (avoids_pure _)
                    · apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
                      apply avoids_bind
                      · apply avoids_anyQuery
                        intro st hst
                        simp only [a₂, mkRowAppendAct, List.mem_singleton] at hst
                        subst st
                        have hrobj : ∀ (canSee : Bool) (r : Rule),
                            (tableRuleObjects Table.v3.code.rulesBySee canSee (.part part₂) r
                              { id := rowId₂, kind := .row, holder := sender₂.who,
                                slot := slot₂, src := some src₂,
                                payload := .body (.row val₂) }).avoids P env := by
                          intro canSee r
                          unfold tableRuleObjects
                          dsimp only
                          cases canSee
                          · exact avoids_pure _
                          · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
                            cases r with
                            | valueAtMost _ => exact avoids_pure _
                            | rowsAtMost _ =>
                              exact avoids_bind
                                (avoids_read (show ¬ P (.lane (.rowCount (.part part₂))) from Ne.symm hpart))
                                (avoids_pure _)
                            | bigRowsAtMost _ _ =>
                              cases val₂ with
                              | value _ =>
                                exact avoids_ite _
                                  (fun _ => avoids_bind
                                    (avoids_read (show ¬ P (.lane (.rowCount (.part part₂))) from Ne.symm hpart))
                                    (avoids_pure _))
                                  (fun _ => avoids_pure false)
                              | _ => exact avoids_pure false
                            | stale _ => exact avoids_pure false
                        dsimp only
                        simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
                        apply avoids_bind
                        · exact avoids_anyQuery (fun r _ => hrobj _ r)
                        · exact avoids_ite _ (fun _ => avoids_pure true)
                            (fun _ => avoids_anyQuery (fun r _ => hrobj _ r))
                      · exact avoids_pure _
                  · intro _; exact avoids_pure none
                apply avoids_ite
                · intro _
                  apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
                  apply avoids_bind (avoids_read (by simp [P, isPartAppendWriteKey]))
                  dsimp only [readLane, readBase, Query.eval, Query.read, TableVal, LaneVal, BaseVal]
                  cases limitInForce (env (.lane (.limit a₂.place)))
                      (env (.base (.policy now.base))).cap with
                  | none => exact hlim_cont false
                  | some _ =>
                    exact avoids_bind hroot_avoids
                      (avoids_bind
                        (avoids_read (show ¬ P (.lane (.quota _ (.part part₂))) from Ne.symm hpart))
                        (hlim_cont _))
                · intro _
                  exact hlim_cont false
            · exact avoids_pure _
  have hans_avoids : (tableAnswer Table.v3 a₂).avoids P env := by
    unfold tableAnswer
    simp only [Table.v3, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    apply avoids_ite
    · intro _; exact avoids_pure _
    · intro _
      apply avoids_bind (avoids_read (show ¬ P (.lane (.actHeld aid₂)) from Ne.symm haid))
      dsimp only [readLane, Query.eval, Query.read, TableVal, LaneVal]
      cases env (.lane (.actHeld aid₂)) with
      | some _ => exact avoids_pure _
      | none =>
        dsimp only
        have hcok : (tableCauseOk a₂).eval env = true := rfl
        have hcok_av : (tableCauseOk a₂).avoids P env := avoids_pure true
        apply avoids_bind hcok_av
        rw [hcok]
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        exact avoids_map _ hjudge_avoids
  unfold laneStepQuery
  apply avoids_bind hans_avoids
  cases (tableAnswer Table.v3 a₂).eval env with
  | again _ | used => exact avoids_pure _
  | judged v =>
    dsimp only
    apply avoids_bind hjp_avoids
    apply avoids_bind hroot_avoids
    let now := (tableJudgingPoint Table.v3 a₂).eval env
    let root := (tableActRoot a₂).eval env
    let j : Judged := ⟨a₂, v, now, root⟩
    have hws0_cont : ∀ (ws0 : List TWrite),
        (if v == Verdict.taken then do
           let newIts : List Item := a₂.starts.map (fun st => { toStartOf := st, place := a₂.place, stamp := now })
           let ws1 ← foldlQuery (pushStartWrites Table.v3) ws0 newIts
           let ws2 ← foldlQuery pushEndWrites ws1 a₂.ends
           let prevR ← readOverlayLane ws2 (.reached a₂.place)
           pure ((Answer.judged v, some j), putLane ws2 (.reached a₂.place) (now.later prevR))
         else pure ((Answer.judged v, some j), ws0) :
         TQuery ((Answer × Option Judged) × List TWrite)).avoids P env := by
      intro ws0
      apply avoids_ite
      · intro _
        dsimp only [a₂, mkRowAppendAct, List.map, foldlQuery]
        apply avoids_bind
        · apply avoids_bind
          · unfold pushStartWrites startCore startPlace startQuota startGov startRights
              startChallenge startBase readOverlayLane
            dsimp only [answers]
            simp only [Bool.not_false, beq_self_eq_true, beq_iff_eq, reduceCtorEq, Bool.true_or,
              Bool.or_false, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
            apply avoids_bind
            · apply avoids_bind
                (avoids_readOverlay _ (show ¬ P (.lane (.cellLive (.part part₂) slot₂)) from Ne.symm hpart))
              exact avoids_bind
                (avoids_readOverlay _ (show ¬ P (.lane (.rowCount (.part part₂))) from Ne.symm hpart))
                (avoids_pure _)
            · apply avoids_bind
              · apply avoids_bind
                  (avoids_readOverlay _ (show ¬ P (.lane (.itemMeta src₂)) from Ne.symm hsrc))
                cases (readOverlay _ (.lane (.itemMeta src₂))).eval env with
                | none => exact avoids_pure _
                | some pair =>
                  rcases pair with ⟨r, _⟩
                  exact avoids_bind
                    (avoids_readOverlay _ (show ¬ P (.lane (.quota r (.part part₂))) from Ne.symm hpart))
                    (avoids_pure _)
              · exact avoids_pure _
          · exact avoids_pure _
        · unfold readOverlayLane
          apply avoids_bind (avoids_pure _)
          exact avoids_bind
            (avoids_readOverlay _ (show ¬ P (.lane (.reached (.part part₂))) from Ne.symm hpart))
            (avoids_pure _)
      · intro _; exact avoids_pure _
    have ha₂_id : a₂.id = aid₂ := rfl
    by_cases hid : a₂.idOk = true
    · simp only [hid, ↓reduceIte, ha₂_id]
      apply avoids_bind (avoids_read (show ¬ P (.lane (.actHeld aid₂)) from Ne.symm haid))
      dsimp only [readLane, Query.eval, Query.read, TableVal, LaneVal]
      by_cases hnone : (env (.lane (.actHeld aid₂))).isNone = true
      · simp only [hnone, ↓reduceIte, pure_bind_q]
        exact hws0_cont _
      · simp only [hnone, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
        exact hws0_cont []
    · simp only [hid, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
      exact hws0_cont []

/-- **Universal Intra-Lane Disjoint-Part Row-Append Commutation (`∀ h : List Act`).**
For *every* history `h : List Act` under `Table.v3`, *every* `BaseRecord`, *every*
`BaseTables`, and *any* two single-row append acts on distinct parts
`part₁ ≠ part₂` with distinct act ids `aid₁ ≠ aid₂` and fresh row ids
`rowId₁ ≠ rowId₂` (neither colliding with the other's stood-on source id, and
neither standing on a `.row` item of the other's part), the two acts have
provably disjoint dynamic footprints and commute on every `LaneKey` by
`same_lane_disjoint_footprints_commute`. -/
theorem disjoint_part_appends_commute_v3
    (base : BaseRecord) (h : List Act) (bt : BaseTables) (clamped : Bool := true)
    (aid₁ aid₂ : ActId) (sender₁ sender₂ : Sender)
    (part₁ part₂ src₁ src₂ rowId₁ rowId₂ : Nat)
    (slot₁ slot₂ : Option (Nat × Nat)) (val₁ val₂ : RowVal) (stamp₁ stamp₂ : Stamp)
    (hpart : part₁ ≠ part₂)
    (haid : aid₁ ≠ aid₂)
    (hrow : rowId₁ ≠ rowId₂)
    (hsrc₁₂ : rowId₁ ≠ src₂)
    (hsrc₂₁ : rowId₂ ≠ src₁)
    (hfresh₁ : (tableRun Table.v3 base {} h).tables.get (.item rowId₁) = none)
    (hfresh₂ : (tableRun Table.v3 base {} h).tables.get (.item rowId₂) = none)
    (hsrc₁_kind : ∀ it, (tableRun Table.v3 base {} h).tables.get (.item src₁) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part part₂)
    (hsrc₂_kind : ∀ it, (tableRun Table.v3 base {} h).tables.get (.item src₂) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part part₁) :
    let tl := tableRun Table.v3 base {} h
    let a₁ := mkRowAppendAct aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁
    let a₂ := mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂
    let (tl₁, ans₁) := tl.step Table.v3 bt a₁ clamped
    let (tl₁₂, ans₂') := tl₁.step Table.v3 bt a₂ clamped
    let (tl₂, ans₂) := tl.step Table.v3 bt a₂ clamped
    let (tl₂₁, ans₁') := tl₂.step Table.v3 bt a₁ clamped
    ans₁' = ans₁ ∧ ans₂' = ans₂ ∧
    (∀ lk : LaneKey, tl₁₂.tables.get lk = tl₂₁.tables.get lk) := by
  dsimp only
  let tl := tableRun Table.v3 base {} h
  let l := Machine.run Table.v3 base {} h
  let a₁ := mkRowAppendAct aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁
  let a₂ := mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂
  have hmatch : MatchesFold Table.v3 l tl.tables :=
    fusion_tables base h wf_v3 StateWf.empty
  have hwf : StateWf l.state :=
    (fusion_runFrom wf_v3 (ofBaseRecord_matches base) h ⟨{}, []⟩
      ⟨LaneTables.ofState Table.v3 {}, []⟩ StateWf.empty
      (ofState_matchesFold Table.v3 {} StateWf.empty.chain) rfl).2.2
  have hW1R2 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₁ clamped).map (·.1),
      k ∉ stepReads Table.v3 tl.tables bt a₂ clamped := by
    intro k hkw hkr
    exact mkRowAppendAct_reads_avoid bt clamped hmatch hwf
      part₁ part₂ aid₁ aid₂ sender₂ src₂ rowId₁ rowId₂ slot₂ val₂ stamp₂
      hpart haid hrow hsrc₁₂ hfresh₁ hsrc₂_kind k hkr
      (mkRowAppendAct_writes_in tl.tables bt aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁ clamped k hkw)
  have hW2R1 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₂ clamped).map (·.1),
      k ∉ stepReads Table.v3 tl.tables bt a₁ clamped := by
    intro k hkw hkr
    exact mkRowAppendAct_reads_avoid bt clamped hmatch hwf
      part₂ part₁ aid₂ aid₁ sender₁ src₁ rowId₂ rowId₁ slot₁ val₁ stamp₁
      (Ne.symm hpart) (Ne.symm haid) (Ne.symm hrow) hsrc₂₁ hfresh₂ hsrc₁_kind k hkr
      (mkRowAppendAct_writes_in tl.tables bt aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂ clamped k hkw)
  have hW1W2 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₁ clamped).map (·.1),
      k ∉ (stepWrites Table.v3 tl.tables bt a₂ clamped).map (·.1) := by
    intro k hw1 hw2
    have hp1 := mkRowAppendAct_writes_in tl.tables bt aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁ clamped k hw1
    have hp2 := mkRowAppendAct_writes_in tl.tables bt aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂ clamped k hw2
    cases k with
    | base _ => cases hp1
    | lane lk =>
      cases lk with
      | actHeld _ => exact haid (hp1.symm.trans hp2)
      | item _ => exact hrow (hp1.symm.trans hp2)
      | itemMeta _ => exact hrow (hp1.symm.trans hp2)
      | slotLatest kd pl _ =>
        cases kd <;> cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | cellLive pl _ =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | rowCount pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | quota _ pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | reached pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | _ => cases hp1
  exact same_lane_disjoint_footprints_commute Table.v3 bt tl a₁ a₂ clamped hW1R2 hW2R1 hW1W2

private theorem disjoint_part_appends_commute_of_matches
    {l : Line} {tl : TableLine} (bt : BaseTables) (clamped : Bool)
    (hmatch : MatchesFold Table.v3 l tl.tables) (hwf : StateWf l.state)
    (aid₁ aid₂ : ActId) (sender₁ sender₂ : Sender)
    (part₁ part₂ src₁ src₂ rowId₁ rowId₂ : Nat)
    (slot₁ slot₂ : Option (Nat × Nat)) (val₁ val₂ : RowVal) (stamp₁ stamp₂ : Stamp)
    (hpart : part₁ ≠ part₂)
    (haid : aid₁ ≠ aid₂)
    (hrow : rowId₁ ≠ rowId₂)
    (hsrc₁₂ : rowId₁ ≠ src₂)
    (hsrc₂₁ : rowId₂ ≠ src₁)
    (hfresh₁ : tl.tables.get (.item rowId₁) = none)
    (hfresh₂ : tl.tables.get (.item rowId₂) = none)
    (hsrc₁_kind : ∀ it, tl.tables.get (.item src₁) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part part₂)
    (hsrc₂_kind : ∀ it, tl.tables.get (.item src₂) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part part₁) :
    let a₁ := mkRowAppendAct aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁
    let a₂ := mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂
    let (tl₁, ans₁) := tl.step Table.v3 bt a₁ clamped
    let (tl₁₂, ans₂') := tl₁.step Table.v3 bt a₂ clamped
    let (tl₂, ans₂) := tl.step Table.v3 bt a₂ clamped
    let (tl₂₁, ans₁') := tl₂.step Table.v3 bt a₁ clamped
    ans₁' = ans₁ ∧ ans₂' = ans₂ ∧
    (∀ lk : LaneKey, tl₁₂.tables.get lk = tl₂₁.tables.get lk) := by
  dsimp only
  let a₁ := mkRowAppendAct aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁
  let a₂ := mkRowAppendAct aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂
  have hW1R2 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₁ clamped).map (·.1),
      k ∉ stepReads Table.v3 tl.tables bt a₂ clamped := by
    intro k hkw hkr
    exact mkRowAppendAct_reads_avoid bt clamped hmatch hwf
      part₁ part₂ aid₁ aid₂ sender₂ src₂ rowId₁ rowId₂ slot₂ val₂ stamp₂
      hpart haid hrow hsrc₁₂ hfresh₁ hsrc₂_kind k hkr
      (mkRowAppendAct_writes_in tl.tables bt aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁ clamped k hkw)
  have hW2R1 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₂ clamped).map (·.1),
      k ∉ stepReads Table.v3 tl.tables bt a₁ clamped := by
    intro k hkw hkr
    exact mkRowAppendAct_reads_avoid bt clamped hmatch hwf
      part₂ part₁ aid₂ aid₁ sender₁ src₁ rowId₂ rowId₁ slot₁ val₁ stamp₁
      (Ne.symm hpart) (Ne.symm haid) (Ne.symm hrow) hsrc₂₁ hfresh₂ hsrc₁_kind k hkr
      (mkRowAppendAct_writes_in tl.tables bt aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂ clamped k hkw)
  have hW1W2 : ∀ k ∈ (stepWrites Table.v3 tl.tables bt a₁ clamped).map (·.1),
      k ∉ (stepWrites Table.v3 tl.tables bt a₂ clamped).map (·.1) := by
    intro k hw1 hw2
    have hp1 := mkRowAppendAct_writes_in tl.tables bt aid₁ sender₁ part₁ src₁ rowId₁ slot₁ val₁ stamp₁ clamped k hw1
    have hp2 := mkRowAppendAct_writes_in tl.tables bt aid₂ sender₂ part₂ src₂ rowId₂ slot₂ val₂ stamp₂ clamped k hw2
    cases k with
    | base _ => cases hp1
    | lane lk =>
      cases lk with
      | actHeld _ => exact haid (hp1.symm.trans hp2)
      | item _ => exact hrow (hp1.symm.trans hp2)
      | itemMeta _ => exact hrow (hp1.symm.trans hp2)
      | slotLatest kd pl _ =>
        cases kd <;> cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | cellLive pl _ =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | rowCount pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | quota _ pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | reached pl =>
        cases pl <;> simp only [isPartAppendWriteKey] at hp1 hp2
        exact hpart (hp1.symm.trans hp2)
      | _ => cases hp1
  exact same_lane_disjoint_footprints_commute Table.v3 bt tl a₁ a₂ clamped hW1R2 hW2R1 hW1W2

def v3DemoBaseTables : BaseTables := BaseTables.ofBaseRecord v3DemoBase

/-- Concrete instantiation on `v3TwoPartsLine`: both concurrent `.row` writes on
`.part 0` and `.part 1` are `.taken`, have strictly disjoint dynamic footprints,
and commute on every `LaneKey`. -/
theorem disjoint_parts_row_writes_commute :
    let (tl₁, ans₁) := v3TwoPartsLine.step Table.v3 v3DemoBaseTables v3WritePart0Act
    let (tl₁₂, ans₂') := tl₁.step Table.v3 v3DemoBaseTables v3WritePart1Act
    let (tl₂, ans₂) := v3TwoPartsLine.step Table.v3 v3DemoBaseTables v3WritePart1Act
    let (tl₂₁, ans₁') := tl₂.step Table.v3 v3DemoBaseTables v3WritePart0Act
    ans₁ = .judged .taken ∧
    ans₂ = .judged .taken ∧
    ans₁' = ans₁ ∧
    ans₂' = ans₂ ∧
    (∀ lk : LaneKey, tl₁₂.tables.get lk = tl₂₁.tables.get lk) := by
  let h0 : List Act := [v3MakeOpenLaneAct, v3GivePart0WriteAct, v3GivePart1WriteAct]
  let l0 := Machine.run Table.v3 v3DemoBase {} h0
  have hmatch : MatchesFold Table.v3 l0 v3TwoPartsLine.tables :=
    fusion_tables v3DemoBase h0 wf_v3 StateWf.empty
  have hwf : StateWf l0.state :=
    (fusion_runFrom wf_v3 (ofBaseRecord_matches v3DemoBase) h0 ⟨{}, []⟩
      ⟨LaneTables.ofState Table.v3 {}, []⟩ StateWf.empty
      (ofState_matchesFold Table.v3 {} StateWf.empty.chain) rfl).2.2
  have hrec : v3TwoPartsLine.record = l0.record :=
    fusion_run v3DemoBase h0 wf_v3 StateWf.empty
  have hbm : BaseMatches v3DemoBase v3DemoBaseTables :=
    ofBaseRecord_matches v3DemoBase
  have hans1_m : l0.answer Table.v3 v3DemoBase v3WritePart0Act = .judged .taken := by decide
  have hans2_m : l0.answer Table.v3 v3DemoBase v3WritePart1Act = .judged .taken := by decide
  have hf100 : v3TwoPartsLine.tables.get (.item 100) = none := by
    rw [hmatch (.item 100), foldLaneVal]; decide
  have hf200 : v3TwoPartsLine.tables.get (.item 200) = none := by
    rw [hmatch (.item 200), foldLaneVal]; decide
  have hs20 : ∀ it, v3TwoPartsLine.tables.get (.item 20) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part 1 := by
    intro it hit
    rw [hmatch (.item 20), foldLaneVal] at hit
    have h20 : find l0.state.started 20 =
        some { id := 20, kind := .given, holder := .person 2, src := some 3, place := .part 0,
               payload := .body (.right { part := 0, see := true, write := true }) } := by decide
    rw [h20] at hit
    injection hit with heq; subst heq; exact Or.inl (by decide)
  have hs30 : ∀ it, v3TwoPartsLine.tables.get (.item 30) = some it →
      it.kind ≠ .row ∨ it.place ≠ .part 0 := by
    intro it hit
    rw [hmatch (.item 30), foldLaneVal] at hit
    have h30 : find l0.state.started 30 =
        some { id := 30, kind := .given, holder := .person 3, src := some 3, place := .part 1,
               payload := .body (.right { part := 1, see := true, write := true }) } := by decide
    rw [h30] at hit
    injection hit with heq; subst heq; exact Or.inl (by decide)
  have heq_a0 : mkRowAppendAct (.picked (.person 2) 10) { who := .person 2, verifier := 0 }
      0 20 100 (some (0, 0)) (.value 42) {} = v3WritePart0Act := rfl
  have heq_a1 : mkRowAppendAct (.picked (.person 3) 10) { who := .person 3, verifier := 0 }
      1 30 200 (some (0, 0)) (.value 99) {} = v3WritePart1Act := rfl
  generalize v3TwoPartsLine = tl0 at hmatch hrec hf100 hf200 hs20 hs30 ⊢
  generalize v3DemoBaseTables = bt0 at hbm ⊢
  have hsf1 := step_fusion (tl := tl0) (bt := bt0) (clamped := true)
    wf_v3 hwf hmatch hrec hbm v3WritePart0Act (Or.inl rfl)
  have hsf2 := step_fusion (tl := tl0) (bt := bt0) (clamped := true)
    wf_v3 hwf hmatch hrec hbm v3WritePart1Act (Or.inl rfl)
  have hc := disjoint_part_appends_commute_of_matches bt0 true hmatch hwf
    (.picked (.person 2) 10) (.picked (.person 3) 10)
    { who := .person 2, verifier := 0 } { who := .person 3, verifier := 0 }
    0 1 20 30 100 200 (some (0, 0)) (some (0, 0)) (.value 42) (.value 99) {} {}
    (by decide) (by decide) (by decide) (by decide) (by decide)
    hf100 hf200 hs20 hs30
  dsimp only at hc
  rw [heq_a0, heq_a1] at hc
  cases hp1 : tl0.step Table.v3 bt0 v3WritePart0Act with
  | mk tl₁ ans₁ =>
    cases hp2 : tl0.step Table.v3 bt0 v3WritePart1Act with
    | mk tl₂ ans₂ =>
      cases hp12 : tl₁.step Table.v3 bt0 v3WritePart1Act with
      | mk tl₁₂ ans₂' =>
        cases hp21 : tl₂.step Table.v3 bt0 v3WritePart0Act with
        | mk tl₂₁ ans₁' =>
          rw [hp1] at hsf1
          rw [hp2] at hsf2
          dsimp only at hsf1 hsf2
          rw [hp1, hp2] at hc
          dsimp only at hc ⊢
          rw [hp12, hp21] at hc ⊢
          dsimp only at hc ⊢
          exact ⟨hsf1.1.trans hans1_m, hsf2.1.trans hans2_m, hc.1, hc.2.1, hc.2.2⟩

/-! ## 3. Positive work and chain-depth bounds -/

/-- Under `t.idsOnce = true` (`Table.v3`), any re-delivered or colliding act id
(`tb.get (.actHeld a.id) = some j0`, `a.idOk = true`) performs **1** point read
(`LaneKey.actHeld a.id`) and **0** point writes (`stepWork = 1`), independent of
history length and `actSize`. -/
theorem stepWork_duplicate_id_eq_one {t : Table} (tb : LaneTables) (bt : BaseTables)
    (a : Act) (j0 : Judged) (clamped : Bool := true)
    (hids : t.idsOnce = true) (hid : a.idOk = true)
    (hheld : tb.get (.actHeld a.id) = some j0) :
    stepReads t tb bt a clamped = [TableKey.lane (.actHeld a.id)] ∧
    stepWrites t tb bt a clamped = [] ∧
    stepWork t tb bt a clamped = 1 := by
  have heval_ans : (tableAnswer t a).eval (tableEnv tb bt clamped) =
      (if j0.act.sent == a.sent then .again j0.verdict else .used) := by
    unfold tableAnswer
    simp [hids, hid, tableEnv, hheld]
  have hreads_ans : (tableAnswer t a).reads (tableEnv tb bt clamped) =
      [TableKey.lane (.actHeld a.id)] := by
    unfold tableAnswer
    simp only [hids, hid, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
      Query.reads_bind_monad, readLane_eq, Query.reads_read, Query.eval_read]
    simp [tableEnv, hheld]
  have hr : stepReads t tb bt a clamped = [TableKey.lane (.actHeld a.id)] := by
    unfold stepReads laneStepQuery
    rw [Query.reads_bind_monad, hreads_ans, heval_ans]
    cases (j0.act.sent == a.sent) <;> rfl
  have hw : stepWrites t tb bt a clamped = [] := by
    unfold stepWrites RowStep.writes laneStepQuery
    simp only [Query.eval_bind_monad, heval_ans]
    cases (j0.act.sent == a.sent) <;> rfl
  refine ⟨hr, hw, ?_⟩
  unfold stepWork
  rw [hr, hw]
  rfl

/-- Under `Table.v3`, an ill-formed person act id (`a.idOk = false`,
`a.sender.who = .person p`) reads only `LaneKey.reached a.place` and writes
nothing (`stepWork = 1`). -/
theorem stepWork_bad_person_id_v3_eq_one (tb : LaneTables) (bt : BaseTables)
    (a : Act) (p : Nat) (clamped : Bool := true)
    (hid : a.idOk = false) (hwho : a.sender.who = .person p) :
    stepReads Table.v3 tb bt a clamped = [TableKey.lane (.reached a.place)] ∧
    stepWrites Table.v3 tb bt a clamped = [] ∧
    stepWork Table.v3 tb bt a clamped = 1 := by
  have hans_ev : (tableAnswer Table.v3 a).eval (tableEnv tb bt clamped) =
      .judged (.refused .code) := by
    unfold tableAnswer
    simp [Table.v3, hid]
  have hans_rd : (tableAnswer Table.v3 a).reads (tableEnv tb bt clamped) = [] := by
    unfold tableAnswer
    simp [Table.v3, hid]
  have hjp_rd : (tableJudgingPoint Table.v3 a).reads (tableEnv tb bt clamped) =
      [TableKey.lane (.reached a.place)] := by
    unfold tableJudgingPoint
    simp only [Table.v3, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    rw [Query.reads_bind_monad]
    simp [Query.reads_read, Query.reads_pure]
  have hrt_rd : (tableActRoot a).reads (tableEnv tb bt clamped) = [] := by
    unfold tableActRoot
    rw [hwho]
    rfl
  have hr : stepReads Table.v3 tb bt a clamped = [TableKey.lane (.reached a.place)] := by
    unfold stepReads laneStepQuery
    rw [Query.reads_bind_monad, hans_rd, hans_ev]
    dsimp only
    rw [Query.reads_bind_monad, hjp_rd]
    rw [Query.reads_bind_monad, hrt_rd]
    simp [hid, pure_bind_q]
  have hw : stepWrites Table.v3 tb bt a clamped = [] := by
    unfold stepWrites RowStep.writes laneStepQuery
    simp [Query.eval_bind_monad, hans_ev, hid]
  refine ⟨hr, hw, ?_⟩
  unfold stepWork
  rw [hr, hw]
  rfl

/-! ### Universal `Table.v3` chain-depth bound (`chainLength ≤ 8`) -/

private theorem walkChainLive_reads_le (env : (k : TableKey) → TableVal k) :
    ∀ (fuel : Nat) (curr : Nat),
      ((walkChainLive fuel curr).reads env).length ≤ 2 * fuel
  | 0, _ => by simp [walkChainLive]
  | fuel + 1, curr => by
    unfold walkChainLive
    rw [reads_bind_length]
    simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
    cases env (.lane (.item curr)) with
    | none =>
      dsimp only
      have : (Query.reads env (pure false)).length = 0 := rfl
      rw [this]; omega
    | some cit =>
      dsimp only
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
      by_cases hend : (env (.lane (.ended curr)) : Bool) = true
      · simp only [hend, ↓reduceIte]
        have : (Query.reads env (pure false)).length = 0 := rfl
        rw [this]; omega
      · have hend_f : env (.lane (.ended curr)) = false := Bool.eq_false_iff.mpr hend
        simp only [hend_f, Bool.false_eq_true, ↓reduceIte]
        cases cit.hangs with
        | false =>
          simp only [Bool.not_false, ↓reduceIte]
          have : (Query.reads env (pure true)).length = 0 := rfl
          rw [this]; omega
        | true =>
          simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
          cases cit.src with
          | none =>
            dsimp only
            have : (Query.reads env (pure false)).length = 0 := rfl
            rw [this]; omega
          | some j =>
            dsimp only
            have ih := walkChainLive_reads_le env fuel j
            omega

private theorem chainLength_append_old {xs ys : List Item}
    (_hxs : PrefixChain xs) (hxy : PrefixChain (xs ++ ys)) :
    ∀ {i : Nat}, i ∈ xs.map (·.id) →
      chainLength (xs ++ ys) i = chainLength xs i := by
  induction ys using listSnocInd with
  | nil => intro _ _; simp
  | snoc pre y ih =>
    rw [← List.append_assoc] at hxy
    rcases PrefixChain.unsnoc hxy with ⟨hpre, hnot, _, _⟩
    intro i hi
    have hi_pre : i ∈ (xs ++ pre).map (·.id) := by
      rw [List.map_append]; exact List.mem_append_left _ hi
    rw [← List.append_assoc, hpre.chainLength_snoc_old hnot hi_pre, ih hpre hi]

private theorem v3_whileSource_kinds (k : Kind)
    (h : (Table.v3.entry k).lasts = .whileSource) :
    k = .lent ∨ k = .release ∨ k = .voice := by
  cases k <;> simp [Table.v3, Table.entry] at h
  · exact Or.inl rfl
  · exact Or.inr (Or.inr rfl)
  · exact Or.inr (Or.inl rfl)

private theorem lendMax_v3_le_eight (ml : Option Nat) (n : Nat)
    (h : lendMax Table.v3.maxChain ml = some n) : n ≤ 8 := by
  change lendMax (some 8) ml = some n at h
  cases ml with
  | none =>
    simp [lendMax] at h; omega
  | some m =>
    simp [lendMax] at h; omega

private theorem v3_take_preserves_chainBounded {base : BaseRecord} {s : State} {a : Act}
    (hwf : StateWf s)
    (hbnd : ∀ it ∈ s.started, chainLength s.started it.id ≤ 8)
    (hjudge : judge Table.v3 base s a = .taken) :
    let now := judgingPoint Table.v3 s a
    ∀ it ∈ (s.take a now).started, chainLength (s.take a now).started it.id ≤ 8 := by
  intro now
  have hwf' : StateWf (s.take a now) := take_preserves_stateWf wf_v3 hwf hjudge
  let newIts : List Item := a.starts.map (fun st => { st with place := a.place, stamp := now })
  have hchain' : PrefixChain (s.started ++ newIts) := hwf'.chain
  -- Extract `Backed` from `judge = .taken`
  have hjudge' := hjudge
  unfold judge at hjudge'
  change (let now := judgingPoint Table.v3 s a
    let pol := BaseRecord.at base now.base
    let si := (BaseRecord.at base (if Table.v3.signInAtJudging then now.base else a.stamp.base)).toSignIns
    if !liveWith Table.v3.staleInLive a s.started s.ended then Verdict.refused .live
    else if !Backed a s.started s.ended now si Table.v3 then
      Verdict.refused (if placed Table.v3 a s.started then .backed else .code)
    else match refuser a (viewOf Table.v3 s a) (openFor Table.v3 s) pol
      (levelAt Table.v3 s now a) Table.v3.code with
      | some w => Verdict.refused w
      | none => Verdict.taken) = Verdict.taken at hjudge'
  dsimp only at hjudge'
  let siPt := if Table.v3.signInAtJudging then now.base else a.stamp.base
  have hbacked : Backed a s.started s.ended now (BaseRecord.at base siPt).toSignIns Table.v3 = true := by
    by_cases hlv : liveWith Table.v3.staleInLive a s.started s.ended = true
    · simp only [hlv, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hjudge'
      cases hbk : Backed a s.started s.ended now (BaseRecord.at base siPt).toSignIns Table.v3
      · simp [siPt] at hbk
        rw [hbk] at hjudge'
        simp at hjudge'
      · rfl
    · have hlv_f : liveWith Table.v3.staleInLive a s.started s.ended = false :=
        Bool.eq_false_iff.mpr hlv
      rw [hlv_f] at hjudge'
      simp at hjudge'
  unfold Backed at hbacked
  simp only [Bool.and_eq_true] at hbacked
  have hstarts_backed := hbacked.1.2
  intro it hit
  change it ∈ s.started ++ newIts at hit
  rcases List.mem_append.mp hit with hold | hnew
  · have hid_mem : it.id ∈ s.started.map (·.id) := List.mem_map_of_mem hold
    change chainLength (s.started ++ newIts) it.id ≤ 8
    rw [chainLength_append_old hwf.chain hchain' hid_mem]
    exact hbnd it hold
  · rcases List.mem_map.mp hnew with ⟨st, hst_mem, rfl⟩
    change chainLength (s.started ++ newIts) st.id ≤ 8
    have hfind_self : find (s.started ++ newIts) st.id =
        some ({ st with place := a.place, stamp := now } : Item) :=
      find_of_mem_nodup hchain'.nodup (List.mem_append_right _ hnew)
    have hcl_step_of : ∀ {srcIt : Item},
        st.hangs = true → st.src = some srcIt.id → srcIt ∈ s.started →
        chainLength (s.started ++ newIts) st.id = chainLength s.started srcIt.id + 1 := by
      intro srcIt hhang hsrc_eq hsrc_mem
      have hsrc_id_mem : srcIt.id ∈ s.started.map (·.id) := List.mem_map_of_mem hsrc_mem
      have hcl_old : chainLength (s.started ++ newIts) srcIt.id =
          chainLength s.started srcIt.id :=
        chainLength_append_old hwf.chain hchain' hsrc_id_mem
      have hfs_new : find (s.started ++ newIts) srcIt.id = some srcIt :=
        find_of_mem_nodup hchain'.nodup (List.mem_append_left _ hsrc_mem)
      have hcp := hchain'.chain_props srcIt.id
      rw [hfs_new] at hcp
      obtain ⟨_, _, hanc_stab, _⟩ := hcp
      have hnew_pos : 1 ≤ newIts.length := by
        cases hni : newIts with
        | nil => rw [hni] at hnew; cases hnew
        | cons _ _ => simp
      have hcl_le_s : chainLength s.started srcIt.id ≤ s.started.length :=
        hwf.chain.chainLength_le srcIt.id
      have hlen_ge : chainLength (s.started ++ newIts) srcIt.id + 1 ≤
          (s.started ++ newIts).length := by
        rw [hcl_old, List.length_append]; omega
      unfold chainLength
      cases hlen : (s.started ++ newIts).length with
      | zero => omega
      | succ m =>
        conv => lhs; unfold ancestors
        rw [hfind_self]
        dsimp only
        simp only [hhang, Bool.not_true, Bool.and_false, Bool.false_eq_true,
          ↓reduceIte, hsrc_eq, List.length_cons]
        have hstab_m1 : ancestors (s.started ++ newIts) true (m + 1) srcIt.id =
            ancestors (s.started ++ newIts) true ((s.started ++ newIts).length + 1) srcIt.id :=
          hanc_stab (m + 1) (by omega)
        rw [hstab_m1]
        exact congrArg (· + 1) hcl_old
    cases hhang : st.hangs with
    | false =>
      unfold chainLength ancestors
      rw [hfind_self]
      simp [hhang]
    | true =>
      have hsb := List.all_eq_true.mp hstarts_backed st hst_mem
      unfold startBacked at hsb
      simp only [Bool.and_eq_true] at hsb
      rcases hsb with ⟨⟨⟨⟨_, hlasts⟩, _⟩, hpayOk⟩, hstarter⟩
      have hws : (Table.v3.entry st.kind).lasts = .whileSource := by
        cases hl : (Table.v3.entry st.kind).lasts <;> simp [hl, hhang] at hlasts
        rfl
      rcases v3_whileSource_kinds st.kind hws with hk | hk | hk
      · -- `.lent`
        have hent : (Table.v3.entry st.kind).startedBy = .lend := by rw [hk]; rfl
        rw [hent] at hstarter
        cases hp : st.payload with
        | names _ _ => simp [hp] at hstarter
        | body b =>
          cases b with
          | right r =>
            cases hsrc_eq : st.src with
            | none => simp [hp, hsrc_eq] at hstarter
            | some sid =>
              cases hsi : (stood a s.started).find? (fun x => x.id == sid) with
              | none => simp [hp, hsrc_eq, hsi] at hstarter
              | some srcIt =>
                cases hro : rightOn srcIt a.place with
                | none => simp [hp, hsrc_eq, hsi, hro] at hstarter
                | some sr =>
                  simp only [hp, hsrc_eq, Option.bind, hsi, hro, Bool.and_eq_true] at hstarter
                  have hlim_ok := hstarter.2
                  cases hlm : lendMax Table.v3.maxChain (BaseRecord.at base siPt).toSignIns.maxLends with
                  | none =>
                    cases hml : (BaseRecord.at base siPt).toSignIns.maxLends <;>
                      simp [Table.v3, lendMax, hml] at hlm
                  | some n =>
                    rw [hlm] at hlim_ok
                    simp only [decide_eq_true_eq] at hlim_ok
                    have hn8 : n ≤ 8 := lendMax_v3_le_eight _ n hlm
                    have hmem_stood : srcIt ∈ stood a s.started := List.mem_of_find?_eq_some hsi
                    have heq_id : srcIt.id = sid :=
                      beq_iff_eq.mp (List.find?_some (p := fun (x : Item) => x.id == sid) hsi)
                    subst heq_id
                    unfold stood at hmem_stood
                    rcases List.mem_filterMap.mp (List.mem_filter.mp hmem_stood).1 with ⟨_, _, hfs⟩
                    have hsrc_mem : srcIt ∈ s.started := find_mem_list hfs
                    have hstep_eq := hcl_step_of hhang hsrc_eq hsrc_mem
                    omega
          | _ => simp [hp] at hstarter
      · -- `.release`
        have hent : (Table.v3.entry st.kind).startedBy = .lend := by rw [hk]; rfl
        rw [hent] at hstarter
        cases hp : st.payload with
        | names _ _ => simp [hp] at hstarter
        | body b =>
          cases b with
          | right r =>
            cases hsrc_eq : st.src with
            | none => simp [hp, hsrc_eq] at hstarter
            | some sid =>
              cases hsi : (stood a s.started).find? (fun x => x.id == sid) with
              | none => simp [hp, hsrc_eq, hsi] at hstarter
              | some srcIt =>
                cases hro : rightOn srcIt a.place with
                | none => simp [hp, hsrc_eq, hsi, hro] at hstarter
                | some sr =>
                  simp only [hp, hsrc_eq, Option.bind, hsi, hro, Bool.and_eq_true] at hstarter
                  have hlim_ok := hstarter.2
                  cases hlm : lendMax Table.v3.maxChain (BaseRecord.at base siPt).toSignIns.maxLends with
                  | none =>
                    cases hml : (BaseRecord.at base siPt).toSignIns.maxLends <;>
                      simp [Table.v3, lendMax, hml] at hlm
                  | some n =>
                    rw [hlm] at hlim_ok
                    simp only [decide_eq_true_eq] at hlim_ok
                    have hn8 : n ≤ 8 := lendMax_v3_le_eight _ n hlm
                    have hmem_stood : srcIt ∈ stood a s.started := List.mem_of_find?_eq_some hsi
                    have heq_id : srcIt.id = sid :=
                      beq_iff_eq.mp (List.find?_some (p := fun (x : Item) => x.id == sid) hsi)
                    subst heq_id
                    unfold stood at hmem_stood
                    rcases List.mem_filterMap.mp (List.mem_filter.mp hmem_stood).1 with ⟨_, _, hfs⟩
                    have hsrc_mem : srcIt ∈ s.started := find_mem_list hfs
                    have hstep_eq := hcl_step_of hhang hsrc_eq hsrc_mem
                    omega
          | _ => simp [hp] at hstarter
      · -- `.voice`
        unfold payloadOk at hpayOk
        rw [hk] at hpayOk
        cases hp : st.payload with
        | body _ => simp [hp] at hpayOk
        | names c under =>
          simp only [hp, Bool.and_eq_true] at hpayOk
          have hsrc_ok := hpayOk.1.1.2
          cases hsrc_eq : st.src with
          | none => simp [hsrc_eq] at hsrc_ok
          | some sid =>
            simp only [hsrc_eq, Option.bind] at hsrc_ok
            cases hfs : find s.started sid with
            | none => simp [hfs] at hsrc_ok
            | some oit =>
              rw [hfs] at hsrc_ok
              simp only [Option.any, Bool.and_eq_true, beq_iff_eq] at hsrc_ok
              have ho_mem : oit ∈ s.started := find_mem_list hfs
              have ho_id : oit.id = sid := find_id_eq hfs
              subst ho_id
              have ho_nohang : oit.hangs = false :=
                hwf.chain.no_hang_of_ownership ho_mem hsrc_ok.1.1
              have hcl0 : chainLength s.started oit.id = 0 := by
                unfold chainLength ancestors
                rw [hfs]
                simp [ho_nohang]
              have hstep_eq := hcl_step_of hhang hsrc_eq ho_mem
              omega

/-- **Universal `Table.v3` Chain-Depth Bound.**
For *every* history `h : List Act` and *every* `BaseRecord`, every item started
in `Machine.run Table.v3 base {} h` has lend-chain depth `chainLength ≤ 8`. -/
theorem v3_chainLength_le_eight (base : BaseRecord) (h : List Act) :
    ∀ it ∈ (Machine.run Table.v3 base {} h).state.started,
      chainLength (Machine.run Table.v3 base {} h).state.started it.id ≤ 8 := by
  suffices hloop : ∀ (acts : List Act) (l : Line),
      StateWf l.state →
      (∀ it ∈ l.state.started, chainLength l.state.started it.id ≤ 8) →
      let l' := acts.foldl (Line.step Table.v3 base) l
      StateWf l'.state ∧ (∀ it ∈ l'.state.started, chainLength l'.state.started it.id ≤ 8) by
    exact (hloop h ⟨{}, []⟩ StateWf.empty (fun _ hm => by cases hm)).2
  intro acts
  induction acts with
  | nil => intro l hwf hb; exact ⟨hwf, hb⟩
  | cons a rest ih =>
    intro l hwf hb
    have hstep : StateWf (l.step Table.v3 base a).state ∧
        (∀ it ∈ (l.step Table.v3 base a).state.started,
          chainLength (l.step Table.v3 base a).state.started it.id ≤ 8) := by
      unfold Line.step
      cases hans : l.answer Table.v3 base a with
      | again _ | used => exact ⟨hwf, hb⟩
      | judged v =>
        dsimp only
        by_cases hv : (v == .taken) = true
        · simp only [hv, ↓reduceIte]
          have hvt : v = .taken := beq_iff_eq.mp hv
          subst hvt
          have hjudge : judge Table.v3 base l.state a = .taken := by
            unfold Line.answer at hans
            simp only [Table.v3, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hans
            by_cases h2 : (!a.idOk) = true
            · simp [h2] at hans
            · simp only [h2, Bool.false_eq_true, ↓reduceIte] at hans
              cases hh : l.held a.id with
              | some j0 =>
                rw [hh] at hans; dsimp only at hans
                by_cases hs : (j0.act.sent == a.sent) = true <;> simp [hs] at hans
              | none =>
                rw [hh] at hans; dsimp only at hans
                by_cases h3 : (!l.causeOk a) = true <;> simp [h3] at hans
                exact hans
          exact ⟨take_preserves_stateWf wf_v3 hwf hjudge,
            v3_take_preserves_chainBounded hwf hb hjudge⟩
        · simp only [hv, Bool.false_eq_true, ↓reduceIte]
          exact ⟨hwf, hb⟩
    exact ih (l.step Table.v3 base a) hstep.1 hstep.2

/-- **Universal `Table.v3` `tableStands` Read Bound (`≤ 20` point reads).**
For *every* history `h : List Act` from `{}` under `Table.v3` and *every* item
id `i : Id`, `tableStands i` performs at most 20 point reads. -/
theorem v3_tableStands_reads_le_twenty (base : BaseRecord) (bt : BaseTables)
    (h : List Act) (i : Nat) (clamped : Bool := true) :
    ((tableStands i).reads
      (tableEnv (tableRun Table.v3 base {} h).tables bt clamped)).length ≤ 20 := by
  let l := Machine.run Table.v3 base {} h
  let tb := (tableRun Table.v3 base {} h).tables
  have hmatch : MatchesFold Table.v3 l tb :=
    fusion_tables base h wf_v3 StateWf.empty
  let env := tableEnv tb bt clamped
  change ((tableStands i).reads env).length ≤ 20
  unfold tableStands
  rw [reads_bind_length]
  simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
  have hget_it : env (.lane (.item i)) = find l.state.started i := by
    change tb.get (.item i) = _; rw [hmatch (.item i), foldLaneVal]
  rw [hget_it]
  cases hfi : find l.state.started i with
  | none =>
    have : (Query.reads env (pure false)).length = 0 := rfl
    rw [this]; omega
  | some it =>
    dsimp only
    cases it.slot.isSome
    · simp only [Bool.false_eq_true, ↓reduceIte]
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
      have hget_meta : env (.lane (.itemMeta i)) = foldItemMeta l.state.started i := by
        change tb.get (.itemMeta i) = _; rw [hmatch (.itemMeta i), foldLaneVal]
      rw [hget_meta]
      have hit_mem : it ∈ l.state.started := find_mem_list hfi
      have hcl8 : chainLength l.state.started it.id ≤ 8 :=
        v3_chainLength_le_eight base h it hit_mem
      have hid_eq : it.id = i := find_id_eq hfi
      rw [hid_eq] at hcl8
      have hfuel_le : ((foldItemMeta l.state.started i).map (·.2)).getD 0 + 1 ≤ 9 := by
        unfold foldItemMeta
        rw [hfi]
        cases rootHolder l.state.started (l.state.started.length + 1) i <;>
          simp <;> omega
      have hwalk := walkChainLive_reads_le env
        (((foldItemMeta l.state.started i).map (·.2)).getD 0 + 1) i
      omega
    · simp only [↓reduceIte]
      rw [reads_bind_length]
      simp [Query.reads_read, Query.reads_pure]

/-! ## 4. Machine-checked unboundedness and separation witnesses (`∀ n : Nat`) -/

/-! ### Finding 1: Unbounded lend-chain walk under `Table.page` (`maxChain = none`) -/

def pageOpenInit : State :=
  { started :=
      (State.lane [⟨1, 1, 1⟩] 1 2 3).started ++
      [{ id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
         payload := .body (.right { part := 0, see := true, write := true, give := true }) }] }

theorem pageOpenInit_wf : StateWf pageOpenInit := by
  have h0 : StateWf (State.lane [⟨1, 1, 1⟩] 1 2 3) :=
    StateWf.of_bootstrap _ (by decide) rfl (by decide) (by decide) (by decide)
  refine ⟨PrefixChain.snoc h0.chain (by decide) (fun h => by cases h)
    (fun _ => ⟨1, rfl, by decide⟩) (fun _ => rfl) (fun _ => rfl)
    (fun _ => ⟨_, rfl⟩), fun _ h => by cases h⟩

def pageLendAct (k : Nat) : Act :=
  { id := .picked (.person 1) (k + 1)
    sender := { who := .person 1 }
    place := .part 0
    standsOn := [10 + k]
    starts := [
      { id := 10 + k + 1, kind := .lent, holder := .person 1,
        src := some (10 + k), hangs := true,
        payload := .body (.right { part := 0, see := true, write := true, give := true }) }
    ] }

def pageLendHist : Nat → List Act
  | 0 => []
  | n + 1 => pageLendHist n ++ [pageLendAct n]

def pageProbeWriteAct (n : Nat) : Act :=
  { id := .picked (.person 1) (1000 + n)
    sender := { who := .person 1 }
    place := .part 0
    standsOn := [10 + n]
    starts := [
      { id := 1000 + n, kind := .row, holder := .person 1,
        slot := some (0, 0), src := some (10 + n),
        payload := .body (.row (.value 1)) }
    ] }

@[simp] theorem actSize_pageProbeWriteAct (n : Nat) :
    actSize (pageProbeWriteAct n) = 3 := rfl

def pageChainItem (k : Nat) : Item :=
  { id := 10 + k + 1, kind := .lent, holder := .person 1,
    src := some (10 + k), hangs := true, place := .part 0,
    payload := .body (.right { part := 0, see := true, write := true, give := true }) }

private theorem find_pageInit_lt10 {i : Nat} (h : 10 < i) :
    find pageOpenInit.started i = none := by
  unfold pageOpenInit State.lane Item.ownership find
  have h1 : (1 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h2 : (2 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h3 : (3 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h10 : (10 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  simp [List.find?, h1, h2, h3, h10]

private theorem find_map_pageChain :
    ∀ (n : Nat) (i : Nat),
      find ((List.range n).map pageChainItem) i =
        if 11 ≤ i ∧ i ≤ 10 + n then some (pageChainItem (i - 11)) else none
  | 0, i => by
    have hnot : ¬(11 ≤ i ∧ i ≤ 10) := by omega
    simp [find, hnot]
  | n + 1, i => by
    rw [List.range_succ, List.map_append, List.map_singleton, find_append,
        find_map_pageChain n i]
    by_cases h1 : 11 ≤ i ∧ i ≤ 10 + n
    · have h2 : 11 ≤ i ∧ i ≤ 10 + (n + 1) := ⟨h1.1, by omega⟩
      simp [h1, h2]
    · simp only [h1, ↓reduceIte, Option.none_or, find, List.find?, pageChainItem]
      by_cases heq : 10 + n + 1 = i
      · subst heq
        have h2 : 11 ≤ 10 + n + 1 ∧ 10 + n + 1 ≤ 10 + (n + 1) := ⟨by omega, by omega⟩
        have hsub : 10 + n + 1 - 11 = n := by omega
        simp [h2, hsub]
      · have hne : (10 + n + 1 == i) = false := beq_eq_false_iff_ne.mpr heq
        have h2 : ¬(11 ≤ i ∧ i ≤ 10 + (n + 1)) := by omega
        simp [hne, h2]

private theorem pageLend_run_started :
    ∀ (n : Nat),
      let s := (Machine.run Table.page v3DemoBase pageOpenInit (pageLendHist n)).state
      s.started = pageOpenInit.started ++ (List.range n).map pageChainItem ∧
      s.ended = [] ∧
      reachedOf s (.part 0) = {}
  | 0 => ⟨by simp [Machine.run, pageLendHist], rfl, rfl⟩
  | n + 1 => by
    dsimp only
    have ⟨hstarted, hended, hreached⟩ := pageLend_run_started n
    unfold Machine.run at *
    rw [pageLendHist, List.foldl_append, List.foldl_cons, List.foldl_nil]
    let l := (pageLendHist n).foldl (Line.step Table.page v3DemoBase) ⟨pageOpenInit, []⟩
    have hl_def : (pageLendHist n).foldl (Line.step Table.page v3DemoBase) ⟨pageOpenInit, []⟩ = l := rfl
    rw [hl_def] at hstarted hended hreached ⊢
    have hfind_fresh : find l.state.started (10 + n + 1) = none := by
      rw [hstarted, find_append, find_pageInit_lt10 (by omega), find_map_pageChain]
      have hnot : ¬(11 ≤ 10 + n + 1 ∧ 10 + n + 1 ≤ 10 + n) := by omega
      simp [hnot]
    have hfind_parent : ∃ pit, find l.state.started (10 + n) = some pit ∧
        pit.id = 10 + n ∧ pit.kind ≠ .ownership ∧
        pit.holder = .person 1 ∧ pit.slot = none ∧
        rightOn pit (.part 0) = some { part := 0, see := true, write := true, give := true } := by
      cases n with
      | zero =>
        refine ⟨{ id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
                  payload := .body (.right { part := 0, see := true, write := true, give := true }) },
                ?_, rfl, by decide, rfl, rfl, rfl⟩
        rw [hstarted]; simp [List.range_zero]; rfl
      | succ m =>
        refine ⟨pageChainItem m, ?_, show 10 + m + 1 = 10 + (m + 1) by omega,
                by dsimp only [pageChainItem]; decide, rfl, rfl, rfl⟩
        rw [hstarted, find_append, find_pageInit_lt10 (by omega), find_map_pageChain]
        have hok : 11 ≤ 10 + (m + 1) ∧ 10 + (m + 1) ≤ 10 + (m + 1) := ⟨by omega, by omega⟩
        have hsub : 10 + (m + 1) - 11 = m := by omega
        simp [hok, hsub]
    have hcl_live : ∀ (fuel k : Nat), k ≤ n → k < fuel →
        chainLive l.state.started l.state.ended fuel (10 + k) = true := by
      intro fuel
      induction fuel with
      | zero => intro _ _ hlt; omega
      | succ f ihf =>
        intro k hkn hkf
        cases k with
        | zero =>
          unfold chainLive
          have hf10 : find l.state.started 10 =
              some { id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
                     payload := .body (.right { part := 0, see := true, write := true, give := true }) } := by
            rw [hstarted, find_append]
            have : find pageOpenInit.started 10 =
                some { id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
                       payload := .body (.right { part := 0, see := true, write := true, give := true }) } := rfl
            rw [this]
          rw [hf10, hended]; rfl
        | succ k' =>
          unfold chainLive
          have hfk : find l.state.started (10 + (k' + 1)) = some (pageChainItem k') := by
            rw [hstarted, find_append, find_pageInit_lt10 (by omega), find_map_pageChain]
            have hok : 11 ≤ 10 + (k' + 1) ∧ 10 + (k' + 1) ≤ 10 + n := ⟨by omega, by omega⟩
            have hsub : 10 + (k' + 1) - 11 = k' := by omega
            simp [hok, hsub]
          rw [hfk, hended]
          dsimp only [pageChainItem]
          simp only [List.contains_nil, Bool.not_false, Bool.not_true, Bool.false_or, Bool.true_and]
          rw [← hended]
          exact ihf k' (by omega) (by omega)
    have hstands_parent : stands l.state.started l.state.ended (10 + n) = true := by
      rcases hfind_parent with ⟨pit, hfp, _, _, _, hpslot, _⟩
      unfold stands
      rw [hfp]
      dsimp only
      rw [hpslot]
      simp only [Option.isSome, Bool.false_eq_true, ↓reduceIte]
      have hlen_gt : n < l.state.started.length + 1 := by
        rw [hstarted, List.length_append, List.length_map, List.length_range]; omega
      exact hcl_live (l.state.started.length + 1) n (Nat.le_refl n) hlen_gt
    have hopen : openFor Table.page l.state = .open := by
      unfold openFor openOf
      have hfl : l.state.started.find? (fun it => it.kind == .lane) =
          some { id := 3, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hstarted, List.find?_append]
        have : pageOpenInit.started.find? (fun it => it.kind == .lane) =
            some { id := 3, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := rfl
        rw [this]; rfl
      rw [hended]
      simp [Table.page, hfl]
    have hinBase_false : inBase Table.page l.state.started = false := by
      unfold inBase isBase
      have hfl : (l.state.started.any (fun it => it.kind == .lane)) = true := by
        rw [hstarted, List.any_append]
        have : (pageOpenInit.started.any (fun it => it.kind == .lane)) = true := rfl
        rw [this]; rfl
      simp [Table.page, hfl]
    have hjp : judgingPoint Table.page l.state (pageLendAct n) = {} := by
      unfold judgingPoint
      simp [Table.page, pageLendAct, hreached, Stamp.later]
    have hlive_act : liveWith Table.page.staleInLive (pageLendAct n) l.state.started l.state.ended = true := by
      unfold liveWith namesOk
      have hnot_con : (l.state.started.map (·.id)).contains (10 + n + 1) = false := by
        cases hc : (l.state.started.map (·.id)).contains (10 + n + 1) with
        | false => rfl
        | true =>
          have hm := (find_isSome_iff_mem_ids).mpr (List.contains_iff_mem.mp hc)
          rw [hfind_fresh] at hm; cases hm
      dsimp only [pageLendAct]
      simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
      rw [hnot_con, hstands_parent]
      rfl
    have hbacked_act : Backed (pageLendAct n) l.state.started l.state.ended {}
        (BaseRecord.at v3DemoBase 0).toSignIns Table.page = true := by
      rcases hfind_parent with ⟨pit, hfp, hpid, hpkind, hphold, _, hpro⟩
      have hne_own : (pit.kind != .ownership) = true := bne_iff_ne.mpr hpkind
      unfold Backed placed mustSign caused startBacked stood payloadOk
      simp [Table.page, Table.entry, Sits.admits, Party.isReaction, pageLendAct,
        v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, hinBase_false, makes,
        hfp, hpid, hne_own, hphold, hpro, Right.within, lendMax]
    have href_act : refuser (pageLendAct n) (viewOf Table.page l.state (pageLendAct n))
        (openFor Table.page l.state) (BaseRecord.at v3DemoBase 0)
        (levelAt Table.page l.state {} (pageLendAct n)) Table.page.code = none := by
      rw [hopen]
      unfold refuser levelAt Act.level viewOf
      have hlim_none : l.state.started.reverse.find? (fun it => it.kind == .limit && it.place == .part 0) = none := by
        rw [List.find?_eq_none]
        intro r hr
        rw [List.mem_reverse, hstarted] at hr
        rcases List.mem_append.mp hr with hb | hp
        · clear hr; revert r hb; decide
        · rcases List.mem_map.mp hp with ⟨k, _, rfl⟩
          simp [pageChainItem]
      simp [Table.page, Table.entry, pageLendAct, hlim_none, oncePerSlot, statesOf,
        startsState, maxOf, v3DemoBase, BaseRecord.at, List.getD, limitInForce]
    have hjudge_act : judge Table.page v3DemoBase l.state (pageLendAct n) = .taken := by
      unfold judge
      dsimp only
      rw [hjp, hlive_act]
      have hsi0 : (if Table.page.signInAtJudging then ({} : Stamp).base else (pageLendAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hsi0, hnow0, hbacked_act, href_act]
      rfl
    have hans_act : l.answer Table.page v3DemoBase (pageLendAct n) = .judged .taken := by
      have h1 : Table.page.idsOnce = false := rfl
      have h2 : Table.page.causes = false := rfl
      unfold Line.answer
      rw [h1, h2, hjudge_act]
      rfl
    unfold Line.step
    rw [hans_act]
    dsimp only
    simp only [beq_self_eq_true, ↓reduceIte, hjp]
    refine ⟨?_, ?_, ?_⟩
    · unfold State.take
      dsimp only [pageLendAct, List.map]
      rw [hstarted, List.range_succ, List.map_append, List.map_singleton, List.append_assoc]
      rfl
    · unfold State.take; dsimp only [pageLendAct]; rw [hended]; rfl
    · rw [reachedOf_take]; simp [pageLendAct, hreached, Stamp.later]

private theorem walkChainLive_page_reads_ge (n : Nat)
    (env : (k : TableKey) → TableVal k)
    (hitem : ∀ k, k < n → env (.lane (.item (10 + (k + 1)))) = some (pageChainItem k))
    (hend : ∀ k, k < n → env (.lane (.ended (10 + (k + 1)))) = false) :
    ∀ (k fuel : Nat), k ≤ n → k < fuel →
      2 * k ≤ ((walkChainLive fuel (10 + k)).reads env).length := by
  intro k
  induction k with
  | zero => intros; exact Nat.zero_le _
  | succ k' ih =>
    intro fuel hkn hkf
    cases fuel with
    | zero => omega
    | succ f =>
      unfold walkChainLive
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
      rw [hitem k' (by omega)]
      dsimp only
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
      simp only [hend k' (by omega), pageChainItem, Bool.false_eq_true, Bool.not_true, ↓reduceIte]
      have hrec := ih f (by omega) (by omega)
      omega

/-- **Unbounded Lend-Chain Witness (`Table.page`, `∀ n : Nat`).**
Under `Table.page` (`maxChain = none`), for every `n : Nat`, after `n` nested
`.lent` acts from `pageOpenInit`, the constant-size write `pageProbeWriteAct n`
(`actSize = 3`) performs at least `2 * n` dynamic point reads. -/
theorem unbounded_lend_chain_page (n : Nat) :
    let tb := (tableRun Table.page v3DemoBase pageOpenInit (pageLendHist n)).tables
    let bt := BaseTables.ofBaseRecord v3DemoBase
    actSize (pageProbeWriteAct n) = 3 ∧
    2 * n ≤ (stepReads Table.page tb bt (pageProbeWriteAct n)).length ∧
    2 * n ≤ stepWork Table.page tb bt (pageProbeWriteAct n) := by
  dsimp only
  let l := Machine.run Table.page v3DemoBase pageOpenInit (pageLendHist n)
  let tb := (tableRun Table.page v3DemoBase pageOpenInit (pageLendHist n)).tables
  let bt := BaseTables.ofBaseRecord v3DemoBase
  let env := tableEnv tb bt true
  have hmatch : MatchesFold Table.page l tb :=
    fusion_tables v3DemoBase (pageLendHist n) wf_page pageOpenInit_wf
  have ⟨hstarted, hended, _⟩ := pageLend_run_started n
  have hitem : ∀ k, k < n → env (.lane (.item (10 + (k + 1)))) = some (pageChainItem k) := by
    intro k hkn
    change tb.get (.item (10 + (k + 1))) = _
    rw [hmatch (.item (10 + (k + 1))), foldLaneVal, hstarted, find_append,
        find_pageInit_lt10 (by omega), find_map_pageChain]
    have hok : 11 ≤ 10 + (k + 1) ∧ 10 + (k + 1) ≤ 10 + n := ⟨by omega, by omega⟩
    have hsub : 10 + (k + 1) - 11 = k := by omega
    simp [hok, hsub]
  have hend : ∀ k, k < n → env (.lane (.ended (10 + (k + 1)))) = false := by
    intro k _
    change tb.get (.ended (10 + (k + 1))) = _
    rw [hmatch (.ended (10 + (k + 1))), foldLaneVal, hended]
    rfl
  have hfresh : env (.lane (.item (1000 + n))) = none := by
    change tb.get (.item (1000 + n)) = _
    rw [hmatch (.item (1000 + n)), foldLaneVal, hstarted, find_append,
        find_pageInit_lt10 (by omega), find_map_pageChain]
    have hnot : ¬(11 ≤ 1000 + n ∧ 1000 + n ≤ 10 + n) := by omega
    simp [hnot]
  have hanc_eq : ∀ (k fuel : Nat), k ≤ n → k < fuel →
      ancestors l.state.started true fuel (10 + k) =
        (List.range k).reverse.map (fun j => 10 + j) := by
    intro k
    induction k with
    | zero =>
      intro fuel _ hlt
      cases fuel with
      | zero => omega
      | succ f =>
        unfold ancestors
        have hf10 : find l.state.started 10 =
            some { id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
                   payload := .body (.right { part := 0, see := true, write := true, give := true }) } := by
          rw [hstarted, find_append]
          have : find pageOpenInit.started 10 =
              some { id := 10, kind := .given, holder := .person 1, place := .part 0, src := some 1,
                     payload := .body (.right { part := 0, see := true, write := true, give := true }) } := rfl
          rw [this]
        rw [hf10]; rfl
    | succ k' ih =>
      intro fuel hkn hkf
      cases fuel with
      | zero => omega
      | succ f =>
        unfold ancestors
        have hfk : find l.state.started (10 + (k' + 1)) = some (pageChainItem k') := by
          rw [hstarted, find_append, find_pageInit_lt10 (by omega), find_map_pageChain]
          have hok : 11 ≤ 10 + (k' + 1) ∧ 10 + (k' + 1) ≤ 10 + n := ⟨by omega, by omega⟩
          have hsub : 10 + (k' + 1) - 11 = k' := by omega
          simp [hok, hsub]
        rw [hfk]
        dsimp only [pageChainItem]
        simp only [Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
        rw [ih f (by omega) (by omega), List.range_succ, List.reverse_append,
            List.reverse_singleton, List.singleton_append, List.map_cons]
  have hcl_n : chainLength l.state.started (10 + n) = n := by
    unfold chainLength
    have hlen_gt : n < l.state.started.length + 1 := by
      rw [hstarted, List.length_append, List.length_map, List.length_range]; omega
    rw [hanc_eq n (l.state.started.length + 1) (Nat.le_refl n) hlen_gt]
    simp
  have hstands_reads : 2 * n ≤ ((tableStands (10 + n)).reads env).length := by
    cases n with
    | zero => exact Nat.zero_le _
    | succ m =>
      unfold tableStands
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton]
      have hitem' : env (.lane (.item (10 + m + 1))) = some (pageChainItem m) := by
        rw [show 10 + m + 1 = 10 + (m + 1) by omega]
        exact hitem m (Nat.lt_succ_self m)
      have hmeta : ((env (.lane (.itemMeta (10 + m + 1)))).map (·.2)).getD 0 = m + 1 := by
        change ((tb.get (.itemMeta (10 + m + 1))).map (·.2)).getD 0 = _
        rw [hmatch (.itemMeta (10 + m + 1)), foldLaneVal, foldItemMeta]
        have hwf_l : StateWf l.state :=
          (fusion_runFrom wf_page (ofBaseRecord_matches v3DemoBase) (pageLendHist (m + 1))
            ⟨pageOpenInit, []⟩ ⟨LaneTables.ofState Table.page pageOpenInit, []⟩
            pageOpenInit_wf (ofState_matchesFold Table.page pageOpenInit pageOpenInit_wf.chain)
            rfl).2.2
        have hfk : find l.state.started (10 + m + 1) = some (pageChainItem m) := by
          rw [hstarted, find_append, find_pageInit_lt10 (by omega), find_map_pageChain]
          have hok : 11 ≤ 10 + m + 1 ∧ 10 + m + 1 ≤ 10 + (m + 1) := ⟨by omega, by omega⟩
          have hsub : 10 + m + 1 - 11 = m := by omega
          simp [hok, hsub]
        rcases hwf_l.chain.rootHolder_isSome hfk with ⟨r, hr⟩
        have hcl_m : chainLength l.state.started (10 + m + 1) = m + 1 := by
          simpa [Nat.add_assoc] using hcl_n
        rw [hfk, hr, hcl_m]; rfl
      rw [show 10 + (m + 1) = 10 + m + 1 by omega] at *
      simp only [hitem']
      have hslot_f : (pageChainItem m).slot.isSome = false := rfl
      rw [hslot_f]
      simp only [Bool.false_eq_true, ↓reduceIte]
      rw [reads_bind_length]
      simp only [readLane_eq, Query.reads_read, Query.eval_read, List.length_singleton, hmeta]
      have hwalk := walkChainLive_page_reads_ge (m + 1) env hitem hend (m + 1) (m + 1 + 1)
        (Nat.le_refl _) (Nat.lt_succ_self _)
      rw [show 10 + (m + 1) = 10 + m + 1 by omega] at hwalk
      omega
  have hstep_ge : 2 * n ≤ (stepReads Table.page tb bt (pageProbeWriteAct n)).length := by
    change 2 * n ≤ ((laneStepQuery Table.page (pageProbeWriteAct n)).reads env).length
    unfold laneStepQuery
    rw [reads_bind_length]
    suffices h1 : 2 * n ≤ ((tableAnswer Table.page (pageProbeWriteAct n)).reads env).length by
      omega
    unfold tableAnswer
    have hp1 : Table.page.idsOnce = false := rfl
    have hp2 : Table.page.causes = false := rfl
    rw [hp1, hp2]
    simp only [Bool.not_false, ↓reduceIte, Query.reads_map_monad]
    unfold tableJudge
    rw [reads_bind_length, reads_bind_length]
    suffices h2 : 2 * n ≤ ((tableLiveWith Table.page.staleInLive (pageProbeWriteAct n)).reads env).length by
      omega
    unfold tableLiveWith
    rw [reads_bind_length]
    have hfr_ev : (allQuery (fun st => Option.isNone <$> readLane (.item st.id))
        (pageProbeWriteAct n).starts).eval env = true := by
      simp [pageProbeWriteAct, allQuery, hfresh]
    rw [hfr_ev]
    have hdist : distinct ((pageProbeWriteAct n).starts.map (·.id)) = true := rfl
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, hdist]
    rw [reads_bind_length]
    have hends_ev : (allQuery (fun e => do
        let it? ← readLane (.item e)
        if it?.isNone then pure false
        else (!·) <$> readLane (.ended e)) (pageProbeWriteAct n).ends).eval env = true := rfl
    rw [hends_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    have hst_ge : ((tableStands (10 + n)).reads env).length ≤
        ((allQuery tableStands (pageProbeWriteAct n).standsOn).reads env).length := by
      dsimp only [pageProbeWriteAct]
      exact reads_allQuery_singleton env tableStands (10 + n)
    omega
  refine ⟨rfl, hstep_ge, ?_⟩
  change 2 * n ≤ (stepReads Table.page tb bt (pageProbeWriteAct n)).length +
    (stepWrites Table.page tb bt (pageProbeWriteAct n)).length
  omega

/-- Reachable lane tables under `Table.page` from `pageOpenInit`. -/
def ReachablePage (tb : LaneTables) : Prop :=
  ∃ (base : BaseRecord) (h : List Act),
    tb = (tableRun Table.page base pageOpenInit h).tables

/-- **Theorem (`¬ ActBounded Table.page ReachablePage`).**
No function of `actSize` alone bounds `stepWork` across reachable `Table.page`
states. -/
theorem not_actBounded_page : ¬ ActBounded Table.page ReachablePage := by
  rintro ⟨bound, hbound⟩
  let n := bound 3 + 1
  have hreach : ReachablePage (tableRun Table.page v3DemoBase pageOpenInit (pageLendHist n)).tables :=
    ⟨v3DemoBase, pageLendHist n, rfl⟩
  have h1 := hbound _ (BaseTables.ofBaseRecord v3DemoBase) (pageProbeWriteAct n) hreach
  rw [actSize_pageProbeWriteAct] at h1
  have ⟨_, _, h2⟩ := unbounded_lend_chain_page n
  omega

/-! ### Finding 2: Unbounded dead-lend scan in ambient `maySee` under `Table.v3` from `{}` -/

def v3GiveBlindWriteAct : Act :=
  { id := .picked (.person 1) 2
    sender := { who := .person 1, verifier := 0 }
    place := .part 0
    standsOn := [3]
    starts := [
      { id := 4, kind := .given, holder := .person 3, src := some 3,
        payload := .body (.right { part := 0, see := false, write := true, give := false }) }
    ] }

def deadGiveId (k : Nat) : Nat := 10 + 3 * k
def deadLendId (k : Nat) : Nat := 11 + 3 * k
def blindRowId (n : Nat) : Nat := 12 + 3 * n

def v3DeadGiveAct (k : Nat) : Act :=
  { id := .picked (.person 1) (10 + k)
    sender := { who := .person 1, verifier := 0 }
    place := .part 0
    standsOn := [3]
    starts := [
      { id := deadGiveId k, kind := .given, holder := .person 2, src := some 3,
        payload := .body (.right { part := 0, see := true, write := false, give := true }) }
    ] }

def v3DeadLendAct (k : Nat) : Act :=
  { id := .picked (.person 2) (2 * k)
    sender := { who := .person 2, verifier := 0 }
    place := .part 0
    standsOn := [deadGiveId k]
    starts := [
      { id := deadLendId k, kind := .lent, holder := .person 3,
        src := some (deadGiveId k), hangs := true,
        payload := .body (.right { part := 0, see := true, write := false, give := false }) }
    ] }

def v3EndDeadGiveAct (k : Nat) : Act :=
  { id := .picked (.person 2) (2 * k + 1)
    sender := { who := .person 2, verifier := 0 }
    place := .part 0
    ends := [deadGiveId k] }

def v3DeadLendsHist : Nat → List Act
  | 0 => [v3MakeOpenLaneAct, v3GiveBlindWriteAct]
  | n + 1 => v3DeadLendsHist n ++ [v3DeadGiveAct n, v3DeadLendAct n, v3EndDeadGiveAct n]

def v3BlindWriteAct (n : Nat) : Act :=
  { id := .picked (.person 3) (n + 1)
    sender := { who := .person 3, verifier := 0 }
    place := .part 0
    standsOn := [4]
    starts := [
      { id := blindRowId n, kind := .row, holder := .person 3,
        slot := some (0, 0), src := some 4,
        payload := .body (.row (.value 7)) }
    ] }

@[simp] theorem actSize_v3BlindWriteAct (n : Nat) :
    actSize (v3BlindWriteAct n) = 3 := rfl

def deadGiveItem (k : Nat) : Item :=
  { id := deadGiveId k, kind := .given, holder := .person 2, src := some 3, place := .part 0,
    payload := .body (.right { part := 0, see := true, write := false, give := true }) }

def deadLendItem (k : Nat) : Item :=
  { id := deadLendId k, kind := .lent, holder := .person 3,
    src := some (deadGiveId k), hangs := true, place := .part 0,
    payload := .body (.right { part := 0, see := true, write := false, give := false }) }

def v3DeadBaseStarted : List Item :=
  (Machine.run Table.v3 v3DemoBase {} [v3MakeOpenLaneAct, v3GiveBlindWriteAct]).state.started

private theorem find_v3DeadBase_gt4 {i : Nat} (h : 4 < i) :
    find v3DeadBaseStarted i = none := by
  have hv3 : v3DeadBaseStarted = [
      { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
      { id := 2, kind := .ownerState, holder := .system, slot := some (0, 0), place := .fixed,
        payload := .body (.owners { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) },
      { id := 3, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed },
      { id := 4, kind := .given, holder := .person 3, src := some 3, place := .part 0,
        payload := .body (.right { part := 0, see := false, write := true, give := false }) }
    ] := by decide
  have h1 : (1 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h2 : (2 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h3 : (3 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h4 : (4 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  rw [hv3]
  simp [find, List.find?, h1, h2, h3, h4]

private theorem find_deadPairs :
    ∀ (n : Nat) (i : Nat),
      find ((List.range n).flatMap (fun k => [deadGiveItem k, deadLendItem k])) i =
        if 10 ≤ i ∧ i < 10 + 3 * n then
          if (i - 10) % 3 = 0 then some (deadGiveItem ((i - 10) / 3))
          else if (i - 10) % 3 = 1 then some (deadLendItem ((i - 10) / 3))
          else none
        else none
  | 0, i => by
    have hnot : ¬(10 ≤ i ∧ i < 10) := by omega
    simp [find, hnot]
  | n + 1, i => by
    rw [List.range_succ, List.flatMap_append, find_append, find_deadPairs n i]
    by_cases h1 : 10 ≤ i ∧ i < 10 + 3 * n
    · have h2 : 10 ≤ i ∧ i < 10 + 3 * (n + 1) := ⟨h1.1, by omega⟩
      have htail : find ([n].flatMap (fun k => [deadGiveItem k, deadLendItem k])) i = none := by
        have hng : (10 + 3 * n == i) = false := beq_eq_false_iff_ne.mpr (by omega)
        have hnl : (11 + 3 * n == i) = false := beq_eq_false_iff_ne.mpr (by omega)
        simp [find, List.find?, deadGiveItem, deadLendItem, deadGiveId, deadLendId, hng, hnl]
      rw [htail]
      simp only [h1, h2, ↓reduceIte]
      by_cases hm0 : (i - 10) % 3 = 0
      · simp [hm0]
      · by_cases hm1 : (i - 10) % 3 = 1 <;> simp [hm0, hm1]
    · simp only [h1, ↓reduceIte, Option.none_or, List.flatMap_cons, List.flatMap_nil,
        List.append_nil, find, List.find?, deadGiveItem, deadLendItem, deadGiveId, deadLendId]
      by_cases hg : 10 + 3 * n = i
      · subst hg
        have h2 : 10 ≤ 10 + 3 * n ∧ 10 + 3 * n < 10 + 3 * (n + 1) := ⟨by omega, by omega⟩
        have hm : (10 + 3 * n - 10) % 3 = 0 := by omega
        have hd : (10 + 3 * n - 10) / 3 = n := by omega
        simp [h2, hm, hd]
      · have hneg : (10 + 3 * n == i) = false := beq_eq_false_iff_ne.mpr hg
        simp only [hneg]
        by_cases hl : 11 + 3 * n = i
        · subst hl
          have h2 : 10 ≤ 11 + 3 * n ∧ 11 + 3 * n < 10 + 3 * (n + 1) := ⟨by omega, by omega⟩
          have hm0 : (11 + 3 * n - 10) % 3 ≠ 0 := by omega
          have hm1 : (11 + 3 * n - 10) % 3 = 1 := by omega
          have hd : (11 + 3 * n - 10) / 3 = n := by omega
          simp [h2, hm0, hm1, hd]
        · have hnel : (11 + 3 * n == i) = false := beq_eq_false_iff_ne.mpr hl
          simp only [hnel]
          by_cases h2 : 10 ≤ i ∧ i < 10 + 3 * (n + 1)
          · have hm2 : (i - 10) % 3 = 2 := by omega
            simp [h2, hm2]
          · simp [h2]

private theorem v3DeadLends_run_inv :
    ∀ (n : Nat),
      let l := Machine.run Table.v3 v3DemoBase {} (v3DeadLendsHist n)
      l.state.started =
        v3DeadBaseStarted ++ (List.range n).flatMap (fun k => [deadGiveItem k, deadLendItem k]) ∧
      l.state.ended = (List.range n).map deadGiveId ∧
      reachedOf l.state (.part 0) = {} ∧
      (∀ aid ∈ l.record.map (·.act.id),
        aid = .picked (.person 1) 1 ∨
        aid = .picked (.person 1) 2 ∨
        (∃ k < n, aid = .picked (.person 1) (10 + k) ∨
                  aid = .picked (.person 2) (2 * k) ∨
                  aid = .picked (.person 2) (2 * k + 1)))
  | 0 => by
    refine ⟨by simp [v3DeadLendsHist, v3DeadBaseStarted], by decide, by decide, ?_⟩
    intro aid haid
    dsimp only [v3DeadLendsHist] at haid
    have hrec : (Machine.run Table.v3 v3DemoBase {} [v3MakeOpenLaneAct, v3GiveBlindWriteAct]).record.map (·.act.id) =
        [.picked (.person 1) 1, .picked (.person 1) 2] := by decide
    rw [hrec] at haid
    simp only [List.mem_cons, List.not_mem_nil, or_false] at haid
    rcases haid with rfl | rfl
    · exact Or.inl rfl
    · exact Or.inr (Or.inl rfl)
  | n + 1 => by
    dsimp only
    rcases v3DeadLends_run_inv n with ⟨hst0, hend0, hreach0, hrec0⟩
    unfold Machine.run at *
    rw [v3DeadLendsHist]
    let l0 := (v3DeadLendsHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨{}, []⟩
    change l0.state.started = _ at hst0
    change l0.state.ended = _ at hend0
    change reachedOf l0.state (.part 0) = {} at hreach0
    change ∀ aid ∈ l0.record.map (·.act.id), _ at hrec0
    have hwf0 : StateWf l0.state :=
      (fusion_runFrom wf_v3 (ofBaseRecord_matches v3DemoBase) (v3DeadLendsHist n)
        ⟨{}, []⟩ ⟨LaneTables.ofState Table.v3 {}, []⟩ StateWf.empty
        (ofState_matchesFold Table.v3 {} StateWf.empty.chain) rfl).2.2
    -- Helper: `held` is `none` if `aid` is not in `record.map (·.act.id)`
    have hheld_none_of : ∀ (ln : Line) (aid : ActId),
        aid ∉ ln.record.map (·.act.id) → ln.held aid = none := by
      intro ln aid hnot
      unfold Line.held
      cases hf : ln.record.find? (fun j => j.act.id == aid && j.act.idOk) with
      | none => rfl
      | some j =>
        have hm := List.mem_of_find?_eq_some hf
        have hpred := List.find?_some hf
        simp only [Bool.and_eq_true, beq_iff_eq] at hpred
        exact False.elim (hnot (hpred.1 ▸ List.mem_map_of_mem hm))
    -- Shared structural facts on any extension `s` of `v3DeadBaseStarted`
    have hbase_find3 : ∀ (ext : List Item),
        (∀ x ∈ ext, 4 < x.id) →
        find (v3DeadBaseStarted ++ ext) 3 =
          some { id := 3, kind := .ownership, holder := .person 1,
                 payload := .body .none, place := .fixed } := by
      intro ext _
      rw [find_append]
      have : find v3DeadBaseStarted 3 =
          some { id := 3, kind := .ownership, holder := .person 1,
                 payload := .body .none, place := .fixed } := by decide
      rw [this]
    have hbase_open : ∀ (s : State) (ext : List Item),
        s.started = v3DeadBaseStarted ++ ext →
        (∀ (e : Nat), e ∈ s.ended → 10 ≤ e) →
        openFor Table.v3 s = .open ∧ inBase Table.v3 s.started = false := by
      intro s ext hs hend_ge
      have hfl : s.started.find? (fun it => it.kind == .lane) =
          some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hs, List.find?_append]
        have : v3DeadBaseStarted.find? (fun it => it.kind == .lane) =
            some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by decide
        rw [this]; rfl
      have hnot_unmade : unmade s.started = false := by
        unfold unmade
        rw [hs, List.any_append]
        have : (v3DeadBaseStarted.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by decide
        rw [this]; rfl
      have hnot_end1 : s.ended.contains 1 = false := by
        cases hc : s.ended.contains 1 with
        | false => rfl
        | true => have := hend_ge 1 (List.contains_iff_mem.mp hc); omega
      have hopen : openFor Table.v3 s = .open := by
        unfold openFor openOf; rw [hnot_unmade, hfl]; dsimp only; rw [hnot_end1]; simp [Table.v3]
      have hinb : inBase Table.v3 s.started = false := by
        unfold inBase isBase
        rw [hs, List.any_append]
        have : (v3DeadBaseStarted.any (fun it => it.kind == .lane)) = true := by decide
        rw [this]; simp
      exact ⟨hopen, hinb⟩
    have hend0_ge : ∀ (e : Nat), e ∈ l0.state.ended → 10 ≤ e := by
      intro e he; rw [hend0] at he
      rcases List.mem_map.mp he with ⟨k, _, rfl⟩
      unfold deadGiveId; omega
    -- Step 1: `l1 := l0.step Table.v3 v3DemoBase (v3DeadGiveAct n)`
    let l1 := l0.step Table.v3 v3DemoBase (v3DeadGiveAct n)
    have hheld1 : l0.held (.picked (.person 1) (10 + n)) = none := by
      apply hheld_none_of
      intro hm
      rcases hrec0 _ hm with h | h | ⟨k, hkn, h | h | h⟩ <;>
        simp [ActId.picked.injEq, Party.person.injEq] at h <;> omega
    have hfind_g_none : find l0.state.started (deadGiveId n) = none := by
      rw [hst0, find_append, find_v3DeadBase_gt4 (by unfold deadGiveId; omega), find_deadPairs]
      have hnot : ¬(10 ≤ deadGiveId n ∧ deadGiveId n < 10 + 3 * n) := by unfold deadGiveId; omega
      simp [hnot]
    have hfind3_0 : find l0.state.started 3 =
        some { id := 3, kind := .ownership, holder := .person 1,
               payload := .body .none, place := .fixed } := by
      rw [hst0]; apply hbase_find3
      intro x hx; rcases List.mem_flatMap.mp hx with ⟨k, _, hxk⟩
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hxk
      rcases hxk with rfl | rfl
      · change 4 < 10 + 3 * k; omega
      · change 4 < 11 + 3 * k; omega
    have hstands3_0 : stands l0.state.started l0.state.ended 3 = true := by
      unfold stands
      rw [hfind3_0]
      dsimp only
      cases hlen : l0.state.started.length + 1 with
      | zero => omega
      | succ f =>
        unfold chainLive
        rw [hfind3_0]
        have hne3 : l0.state.ended.contains 3 = false := by
          cases hc : l0.state.ended.contains 3 with
          | false => rfl
          | true => have := hend0_ge 3 (List.contains_iff_mem.mp hc); omega
        dsimp only; rw [hne3]; rfl
    have ⟨hopen0, hinb0⟩ := hbase_open l0.state _ hst0 hend0_ge
    have hjp1 : judgingPoint Table.v3 l0.state (v3DeadGiveAct n) = {} := by
      unfold judgingPoint; simp [Table.v3, v3DeadGiveAct, hreach0, Stamp.later]
    have hnot_con_g : (l0.state.started.map (·.id)).contains (deadGiveId n) = false := by
      cases hc : (l0.state.started.map (·.id)).contains (deadGiveId n) with
      | false => rfl
      | true =>
        have hm := find_isSome_iff_mem_ids.mpr (List.contains_iff_mem.mp hc)
        rw [hfind_g_none] at hm; cases hm
    have hans1 : l0.answer Table.v3 v3DemoBase (v3DeadGiveAct n) = .judged .taken := by
      have hv1 : Table.v3.idsOnce = true := rfl
      have hv2 : Table.v3.causes = true := rfl
      have hidok : (v3DeadGiveAct n).idOk = true := rfl
      have hcause : l0.causeOk (v3DeadGiveAct n) = true := rfl
      unfold Line.answer
      rw [hv1, hv2, hidok]
      have hheld1' : l0.held (v3DeadGiveAct n).id = none := hheld1
      rw [hheld1', hcause]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      congr 1
      unfold judge
      dsimp only
      rw [hjp1]
      have hlive : liveWith Table.v3.staleInLive (v3DeadGiveAct n) l0.state.started l0.state.ended = true := by
        unfold liveWith namesOk
        dsimp only [v3DeadGiveAct]
        simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
        rw [hnot_con_g, hstands3_0]
        rfl
      have hbacked : Backed (v3DeadGiveAct n) l0.state.started l0.state.ended {}
          (BaseRecord.at v3DemoBase 0).toSignIns Table.v3 = true := by
        unfold Backed placed mustSign caused startBacked stood payloadOk
        simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3DeadGiveAct,
          hinb0, hfind3_0, rightOn, Right.within,
          v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, makes]
      have href : refuser (v3DeadGiveAct n) (viewOf Table.v3 l0.state (v3DeadGiveAct n))
          (openFor Table.v3 l0.state) (BaseRecord.at v3DemoBase 0)
          (levelAt Table.v3 l0.state {} (v3DeadGiveAct n)) Table.v3.code = none := by
        rw [hopen0]
        unfold refuser levelAt Act.level viewOf
        have hlim_none : l0.state.started.reverse.find? (fun it => it.kind == .limit && it.place == .part 0) = none := by
          rw [List.find?_eq_none]
          intro r hr
          rw [List.mem_reverse, hst0] at hr
          rcases List.mem_append.mp hr with hb | hp
          · clear hr; revert r hb; decide
          · rcases List.mem_flatMap.mp hp with ⟨k, _, hkr⟩
            simp only [List.mem_cons, List.not_mem_nil, or_false] at hkr
            rcases hkr with rfl | rfl <;> simp [deadGiveItem, deadLendItem]
        simp [Table.v3, Table.entry, v3DeadGiveAct, hlim_none, oncePerSlot, statesOf,
          startsState, maxOf, v3DemoBase, BaseRecord.at, List.getD, limitInForce]
      have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3DeadGiveAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hlive, hsi0, hnow0, hbacked, href]
      rfl
    have hl1_st : l1.state.started = l0.state.started ++ [deadGiveItem n] ∧
        l1.state.ended = l0.state.ended ∧
        reachedOf l1.state (.part 0) = {} ∧
        l1.record.map (·.act.id) = l0.record.map (·.act.id) ++ [.picked (.person 1) (10 + n)] := by
      unfold l1 Line.step
      rw [hans1]
      dsimp only
      simp only [beq_self_eq_true, ↓reduceIte, hjp1]
      refine ⟨rfl, ?_, ?_, by simp [v3DeadGiveAct]⟩
      · unfold State.take; simp [v3DeadGiveAct]
      · rw [reachedOf_take]; simp [v3DeadGiveAct, hreach0, Stamp.later]
    rcases hl1_st with ⟨hst1, hend1, hreach1, hrec1⟩
    -- Step 2: `l2 := l1.step Table.v3 v3DemoBase (v3DeadLendAct n)`
    let l2 := l1.step Table.v3 v3DemoBase (v3DeadLendAct n)
    have hheld2 : l1.held (.picked (.person 2) (2 * n)) = none := by
      apply hheld_none_of
      rw [hrec1, List.mem_append, List.mem_singleton]
      intro hm
      rcases hm with hm0 | heq
      · rcases hrec0 _ hm0 with h | h | ⟨k, hkn, h | h | h⟩ <;>
          simp [ActId.picked.injEq, Party.person.injEq] at h <;> omega
      · cases heq
    have hfind_g1 : find l1.state.started (deadGiveId n) = some (deadGiveItem n) := by
      rw [hst1, find_append, hfind_g_none]
      simp [find, List.find?, deadGiveItem]
    have hfind_l_none : find l1.state.started (deadLendId n) = none := by
      rw [hst1, find_append]
      have h0 : find l0.state.started (deadLendId n) = none := by
        rw [hst0, find_append, find_v3DeadBase_gt4 (by unfold deadLendId; omega), find_deadPairs]
        have hnot : ¬(10 ≤ deadLendId n ∧ deadLendId n < 10 + 3 * n) := by unfold deadLendId; omega
        simp [hnot]
      have hne : (deadGiveId n == deadLendId n) = false :=
        beq_eq_false_iff_ne.mpr (by unfold deadGiveId deadLendId; omega)
      rw [h0]
      simp [find, List.find?, deadGiveItem, hne]
    have hnot_end_g : l1.state.ended.contains (deadGiveId n) = false := by
      rw [hend1, hend0]
      cases hc : ((List.range n).map deadGiveId).contains (deadGiveId n) with
      | false => rfl
      | true =>
        rcases List.mem_map.mp (List.contains_iff_mem.mp hc) with ⟨k, hk, heq⟩
        have hkn : k < n := List.mem_range.mp hk
        unfold deadGiveId at heq; omega
    have hstands_g1 : stands l1.state.started l1.state.ended (deadGiveId n) = true := by
      unfold stands
      rw [hfind_g1]
      dsimp only [deadGiveItem]
      cases hlen : l1.state.started.length + 1 with
      | zero => omega
      | succ f =>
        unfold chainLive
        rw [hfind_g1, hnot_end_g]
        rfl
    have hcl_g1 : chainLength l1.state.started (deadGiveId n) = 0 := by
      unfold chainLength ancestors
      rw [hfind_g1]; rfl
    have hend1_ge : ∀ (e : Nat), e ∈ l1.state.ended → 10 ≤ e := by rw [hend1]; exact hend0_ge
    have ⟨hopen1, hinb1⟩ := hbase_open l1.state _ (by rw [hst1, hst0, List.append_assoc]) hend1_ge
    have hjp2 : judgingPoint Table.v3 l1.state (v3DeadLendAct n) = {} := by
      unfold judgingPoint; simp [Table.v3, v3DeadLendAct, hreach1, Stamp.later]
    have hnot_con_l : (l1.state.started.map (·.id)).contains (deadLendId n) = false := by
      cases hc : (l1.state.started.map (·.id)).contains (deadLendId n) with
      | false => rfl
      | true =>
        have hm := find_isSome_iff_mem_ids.mpr (List.contains_iff_mem.mp hc)
        rw [hfind_l_none] at hm; cases hm
    have hans2 : l1.answer Table.v3 v3DemoBase (v3DeadLendAct n) = .judged .taken := by
      have hv1 : Table.v3.idsOnce = true := rfl
      have hv2 : Table.v3.causes = true := rfl
      have hidok : (v3DeadLendAct n).idOk = true := rfl
      have hcause : l1.causeOk (v3DeadLendAct n) = true := rfl
      have hheld2' : l1.held (v3DeadLendAct n).id = none := hheld2
      unfold Line.answer
      rw [hv1, hv2, hidok, hheld2', hcause]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      congr 1
      unfold judge
      dsimp only
      rw [hjp2]
      have hlive : liveWith Table.v3.staleInLive (v3DeadLendAct n) l1.state.started l1.state.ended = true := by
        unfold liveWith namesOk
        dsimp only [v3DeadLendAct]
        simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
        rw [hnot_con_l, hstands_g1]
        rfl
      have hbacked : Backed (v3DeadLendAct n) l1.state.started l1.state.ended {}
          (BaseRecord.at v3DemoBase 0).toSignIns Table.v3 = true := by
        unfold Backed placed mustSign caused startBacked stood payloadOk
        simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3DeadLendAct,
          hinb1, hfind_g1, deadGiveItem,
          rightOn, Right.within, v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns,
          makes, lendMax, hcl_g1]
      have href : refuser (v3DeadLendAct n) (viewOf Table.v3 l1.state (v3DeadLendAct n))
          (openFor Table.v3 l1.state) (BaseRecord.at v3DemoBase 0)
          (levelAt Table.v3 l1.state {} (v3DeadLendAct n)) Table.v3.code = none := by
        rw [hopen1]
        unfold refuser levelAt Act.level viewOf
        have hlim_none : l1.state.started.reverse.find? (fun it => it.kind == .limit && it.place == .part 0) = none := by
          rw [List.find?_eq_none]
          intro r hr
          rw [List.mem_reverse, hst1, hst0] at hr
          rcases List.mem_append.mp hr with hr0 | hrg
          · rcases List.mem_append.mp hr0 with hb | hp
            · clear hr hr0; revert r hb; decide
            · rcases List.mem_flatMap.mp hp with ⟨k, _, hkr⟩
              simp only [List.mem_cons, List.not_mem_nil, or_false] at hkr
              rcases hkr with rfl | rfl <;> simp [deadGiveItem, deadLendItem]
          · simp only [List.mem_singleton] at hrg; subst hrg; simp [deadGiveItem]
        simp [Table.v3, Table.entry, v3DeadLendAct, hlim_none, oncePerSlot, statesOf,
          startsState, maxOf, v3DemoBase, BaseRecord.at, List.getD, limitInForce]
      have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3DeadLendAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hlive, hsi0, hnow0, hbacked, href]
      rfl
    have hl2_st : l2.state.started = l1.state.started ++ [deadLendItem n] ∧
        l2.state.ended = l0.state.ended ∧
        reachedOf l2.state (.part 0) = {} ∧
        l2.record.map (·.act.id) = l1.record.map (·.act.id) ++ [.picked (.person 2) (2 * n)] := by
      unfold l2 Line.step
      rw [hans2]
      dsimp only
      simp only [beq_self_eq_true, ↓reduceIte, hjp2]
      refine ⟨rfl, ?_, ?_, by simp [v3DeadLendAct]⟩
      · unfold State.take; simp [v3DeadLendAct, hend1]
      · rw [reachedOf_take]; simp [v3DeadLendAct, hreach1, Stamp.later]
    rcases hl2_st with ⟨hst2, hend2, hreach2, hrec2⟩
    -- Step 3: `l3 := l2.step Table.v3 v3DemoBase (v3EndDeadGiveAct n)`
    let l3 := l2.step Table.v3 v3DemoBase (v3EndDeadGiveAct n)
    have hheld3 : l2.held (.picked (.person 2) (2 * n + 1)) = none := by
      apply hheld_none_of
      rw [hrec2, hrec1, List.mem_append, List.mem_append, List.mem_singleton, List.mem_singleton]
      intro hm
      rcases hm with (hm0 | heq1) | heq2
      · rcases hrec0 _ hm0 with h | h | ⟨k, hkn, h | h | h⟩ <;>
          simp [ActId.picked.injEq, Party.person.injEq] at h <;> omega
      · cases heq1
      · injection heq2 with _ hnum; omega
    have hfind_g2 : find l2.state.started (deadGiveId n) = some (deadGiveItem n) := by
      rw [hst2, find_append, hfind_g1]
    have hcon_g2 : (l2.state.started.map (·.id)).contains (deadGiveId n) = true :=
      List.contains_iff_mem.mpr (find_isSome_iff_mem_ids.mp (by rw [hfind_g2]; rfl))
    have hnot_end_g2 : l2.state.ended.contains (deadGiveId n) = false := by
      rw [hend2, ← hend1]; exact hnot_end_g
    have hend2_ge : ∀ (e : Nat), e ∈ l2.state.ended → 10 ≤ e := by rw [hend2]; exact hend0_ge
    have ⟨hopen2, _⟩ := hbase_open l2.state _
      (by rw [hst2, hst1, hst0, List.append_assoc, List.append_assoc]) hend2_ge
    have hjp3 : judgingPoint Table.v3 l2.state (v3EndDeadGiveAct n) = {} := by
      unfold judgingPoint; simp [Table.v3, v3EndDeadGiveAct, hreach2, Stamp.later]
    have hans3 : l2.answer Table.v3 v3DemoBase (v3EndDeadGiveAct n) = .judged .taken := by
      have hv1 : Table.v3.idsOnce = true := rfl
      have hv2 : Table.v3.causes = true := rfl
      have hidok : (v3EndDeadGiveAct n).idOk = true := rfl
      have hcause : l2.causeOk (v3EndDeadGiveAct n) = true := rfl
      have hheld3' : l2.held (v3EndDeadGiveAct n).id = none := hheld3
      unfold Line.answer
      rw [hv1, hv2, hidok, hheld3', hcause]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      congr 1
      unfold judge
      dsimp only
      rw [hjp3]
      have hlive : liveWith Table.v3.staleInLive (v3EndDeadGiveAct n) l2.state.started l2.state.ended = true := by
        unfold liveWith
        dsimp only [v3EndDeadGiveAct]
        simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
        rw [hcon_g2, hnot_end_g2]
        rfl
      have hbacked : Backed (v3EndDeadGiveAct n) l2.state.started l2.state.ended {}
          (BaseRecord.at v3DemoBase 0).toSignIns Table.v3 = true := by
        unfold Backed placed mustSign caused endBacked stood
        simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3EndDeadGiveAct,
          hfind_g2, deadGiveItem,
          v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns]
      have href : refuser (v3EndDeadGiveAct n) (viewOf Table.v3 l2.state (v3EndDeadGiveAct n))
          (openFor Table.v3 l2.state) (BaseRecord.at v3DemoBase 0)
          (levelAt Table.v3 l2.state {} (v3EndDeadGiveAct n)) Table.v3.code = none := by
        rw [hopen2]
        unfold refuser levelAt Act.level endLevel
        simp [Table.v3, Table.entry, v3EndDeadGiveAct, hfind_g2, deadGiveItem,
          oncePerSlot, statesOf, startsState, maxOf]
      have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3EndDeadGiveAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hlive, hsi0, hnow0, hbacked, href]
      rfl
    rw [List.foldl_append, List.foldl_cons, List.foldl_cons, List.foldl_cons, List.foldl_nil]
    have hl3_def : ((v3DeadLendsHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨{}, []⟩
        |>.step Table.v3 v3DemoBase (v3DeadGiveAct n)
        |>.step Table.v3 v3DemoBase (v3DeadLendAct n)
        |>.step Table.v3 v3DemoBase (v3EndDeadGiveAct n)) = l3 := rfl
    rw [hl3_def]
    unfold l3 Line.step
    rw [hans3]
    dsimp only
    simp only [beq_self_eq_true, ↓reduceIte, hjp3]
    refine ⟨?_, ?_, ?_, ?_⟩
    · unfold State.take
      dsimp only [v3EndDeadGiveAct, List.map]
      rw [List.append_nil, hst2, hst1, hst0, List.range_succ, List.flatMap_append]
      simp [List.append_assoc]
    · unfold State.take
      dsimp only [v3EndDeadGiveAct]
      rw [hend2, hend0, List.range_succ, List.map_append, List.map_singleton]
    · rw [reachedOf_take]; simp [v3EndDeadGiveAct, hreach2, Stamp.later]
    · intro aid haid
      dsimp only [v3EndDeadGiveAct] at haid
      rw [List.map_append, List.map_singleton, hrec2, hrec1] at haid
      simp only [List.mem_append, List.mem_singleton] at haid
      rcases haid with ((hm0 | rfl) | rfl) | rfl
      · rcases hrec0 _ hm0 with h | h | ⟨k, hkn, hk⟩
        · exact Or.inl h
        · exact Or.inr (Or.inl h)
        · exact Or.inr (Or.inr ⟨k, by omega, hk⟩)
      · exact Or.inr (Or.inr ⟨n, Nat.lt_succ_self n, Or.inl rfl⟩)
      · exact Or.inr (Or.inr ⟨n, Nat.lt_succ_self n, Or.inr (Or.inl rfl)⟩)
      · exact Or.inr (Or.inr ⟨n, Nat.lt_succ_self n, Or.inr (Or.inr rfl)⟩)

/-- **Unbounded Dead-Lends Witness (`Table.v3` from `{}`, `∀ n : Nat`).**
Starting from `{}` under `Table.v3`, after `v3DeadLendsHist n` (`2 + 3 * n`
taken acts), `n` un-ended depth-1 `.lent` `see`-rights remain in
`rightsByHolderPart (.person 3) 0` whose parent `.given` rights have ended.
A single blind 1-row write `v3BlindWriteAct n` (`actSize = 3`) invokes
`tableMaySee (.person 3) (.part 0)` at level 3 and performs `≥ n` point reads. -/
theorem unbounded_dead_lends_maySee_v3 (n : Nat) :
    let tb := (tableRun Table.v3 v3DemoBase {} (v3DeadLendsHist n)).tables
    let bt := BaseTables.ofBaseRecord v3DemoBase
    actSize (v3BlindWriteAct n) = 3 ∧
    n ≤ (stepReads Table.v3 tb bt (v3BlindWriteAct n)).length ∧
    n ≤ stepWork Table.v3 tb bt (v3BlindWriteAct n) := by
  dsimp only
  let l := Machine.run Table.v3 v3DemoBase {} (v3DeadLendsHist n)
  let tb := (tableRun Table.v3 v3DemoBase {} (v3DeadLendsHist n)).tables
  let bt := BaseTables.ofBaseRecord v3DemoBase
  let env := tableEnv tb bt true
  have hmatch : MatchesFold Table.v3 l tb :=
    fusion_tables v3DemoBase (v3DeadLendsHist n) wf_v3 StateWf.empty
  have hwf_l : StateWf l.state :=
    (fusion_runFrom wf_v3 (ofBaseRecord_matches v3DemoBase) (v3DeadLendsHist n)
      ⟨{}, []⟩ ⟨LaneTables.ofState Table.v3 {}, []⟩ StateWf.empty
      (ofState_matchesFold Table.v3 {} StateWf.empty.chain) rfl).2.2
  rcases v3DeadLends_run_inv n with ⟨hstarted, hended, hreach, hrec⟩
  have henv : EnvMatches Table.v3 v3DemoBase l env true :=
    EnvMatches.of_tables true hmatch (ofBaseRecord_matches v3DemoBase)
  -- `v3BlindWriteAct n` has a fresh act id, passes `Live` and `Backed`, and reaches `tableRefuser` at level 3
  have hheld_none : env (.lane (.actHeld (.picked (.person 3) (n + 1)))) = none := by
    change tb.get (.actHeld (.picked (.person 3) (n + 1))) = none
    rw [hmatch (.actHeld (.picked (.person 3) (n + 1))), foldLaneVal]
    unfold Line.held
    cases hf : l.record.find? (fun j => j.act.id == .picked (.person 3) (n + 1) && j.act.idOk) with
    | none => rfl
    | some j =>
      have hm := List.mem_of_find?_eq_some hf
      have hpred := List.find?_some hf
      simp only [Bool.and_eq_true, beq_iff_eq] at hpred
      have hmem_id : .picked (.person 3) (n + 1) ∈ l.record.map (·.act.id) :=
        hpred.1 ▸ List.mem_map_of_mem hm
      rcases hrec _ hmem_id with h | h | ⟨k, _, h | h | h⟩ <;> cases h
  have hfind_row_none : find l.state.started (blindRowId n) = none := by
    rw [hstarted, find_append, find_v3DeadBase_gt4 (by unfold blindRowId; omega), find_deadPairs]
    have hnot : ¬(10 ≤ blindRowId n ∧ blindRowId n < 10 + 3 * n) := by unfold blindRowId; omega
    simp [hnot]
  have hnot_con_row : (l.state.started.map (·.id)).contains (blindRowId n) = false := by
    cases hc : (l.state.started.map (·.id)).contains (blindRowId n) with
    | false => rfl
    | true =>
      have hm := find_isSome_iff_mem_ids.mpr (List.contains_iff_mem.mp hc)
      rw [hfind_row_none] at hm; cases hm
  have hfind4 : find l.state.started 4 =
      some { id := 4, kind := .given, holder := .person 3, src := some 3, place := .part 0,
             payload := .body (.right { part := 0, see := false, write := true, give := false }) } := by
    rw [hstarted, find_append]
    have : find v3DeadBaseStarted 4 =
        some { id := 4, kind := .given, holder := .person 3, src := some 3, place := .part 0,
               payload := .body (.right { part := 0, see := false, write := true, give := false }) } := by decide
    rw [this]
  have hnot_end4 : l.state.ended.contains 4 = false := by
    rw [hended]
    cases hc : ((List.range n).map deadGiveId).contains 4 with
    | false => rfl
    | true =>
      rcases List.mem_map.mp (List.contains_iff_mem.mp hc) with ⟨k, _, heq⟩
      unfold deadGiveId at heq; omega
  have hstands4 : stands l.state.started l.state.ended 4 = true := by
    unfold stands; rw [hfind4]; dsimp only
    cases hlen : l.state.started.length + 1 with
    | zero => omega
    | succ f =>
      unfold chainLive; rw [hfind4, hnot_end4]; rfl
  have hlive_ev : (tableLiveWith Table.v3.staleInLive (v3BlindWriteAct n)).eval env = true := by
    rw [eval_tableLiveWith henv.lane_eq hwf_l.chain]
    unfold liveWith namesOk distinct
    dsimp only [v3BlindWriteAct]
    simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
    change (l.state.started.map (·.id)).contains (blindRowId n) = false at hnot_con_row
    rw [hnot_con_row, hstands4]
    rfl
  have hjp_ev : (tableJudgingPoint Table.v3 (v3BlindWriteAct n)).eval env = {} := by
    rw [eval_tableJudgingPoint henv.lane_eq hwf_l.chain]
    change reachedOf l.state (.part 0) = {} at hreach
    unfold judgingPoint; simp [Table.v3, v3BlindWriteAct, hreach, Stamp.later]
  have hinb : inBase Table.v3 l.state.started = false := by
    unfold inBase isBase
    rw [hstarted, List.any_append]
    have : (v3DeadBaseStarted.any (fun it => it.kind == .lane)) = true := by decide
    rw [this]; simp
  have hbacked_ev : (tableBacked Table.v3 (v3BlindWriteAct n) {} 0).eval env = true := by
    rw [eval_tableBacked henv hwf_l.chain _ _ _ (Or.inl rfl)]
    unfold Backed placed mustSign caused startBacked stood payloadOk
    simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3BlindWriteAct,
      hinb, hfind4, rightOn,
      v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, makes]
  -- Lower bound `((tableMaySee (.person 3) (.part 0)).reads env).length ≥ n`
  have hmaySee_ge : n ≤ ((tableMaySee (.person 3) (.part 0)).reads env).length := by
    unfold tableMaySee
    dsimp only
    rw [reads_bind_length]
    have howners_nil : env (.lane (.partyOwners (.person 3))) = [] := by
      change tb.get (.partyOwners (.person 3)) = []
      rw [hmatch (.partyOwners (.person 3)), foldLaneVal, hstarted, List.filter_append]
      have h1 : v3DeadBaseStarted.filter (fun r =>
          r.kind == .ownership && r.holder == .person 3 && !l.state.ended.contains r.id) = [] := by
        rw [List.filter_eq_nil_iff]
        intro r hr
        have hkh : (r.kind == .ownership && r.holder == .person 3) = false := by
          revert r hr; decide
        simp [hkh]
      have h2 : ((List.range n).flatMap (fun k => [deadGiveItem k, deadLendItem k])).filter
          (fun r => r.kind == .ownership && r.holder == .person 3 && !l.state.ended.contains r.id) = [] := by
        rw [List.filter_eq_nil_iff]
        intro r hr
        rcases List.mem_flatMap.mp hr with ⟨k, _, hkr⟩
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hkr
        rcases hkr with rfl | rfl <;> simp [deadGiveItem, deadLendItem]
      rw [h1, h2]; rfl
    simp only [readLane_eq, Query.eval_read]
    dsimp only [TableVal, LaneVal] at howners_nil ⊢
    rw [howners_nil]
    rw [reads_bind_length]
    simp only [anyQuery, Query.eval_pure_monad, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    simp only [readLane_eq, Query.eval_read]
    have hrids_eq : env (.lane (.rightsByHolderPart (.person 3) 0)) =
        4 :: (List.range n).map deadLendId := by
      change tb.get (.rightsByHolderPart (.person 3) 0) = _
      rw [hmatch (.rightsByHolderPart (.person 3) 0), foldLaneVal, hstarted,
          List.filter_append, List.map_append]
      have h1 : (v3DeadBaseStarted.filter (fun r =>
          (r.kind == .given || r.kind == .lent) && r.holder == .person 3 &&
          isPartRight r 0 && !l.state.ended.contains r.id)).map (·.id) = [4] := by
        have hv3 : v3DeadBaseStarted = [
            { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
            { id := 2, kind := .ownerState, holder := .system, slot := some (0, 0), place := .fixed,
              payload := .body (.owners { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) },
            { id := 3, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed },
            { id := 4, kind := .given, holder := .person 3, src := some 3, place := .part 0,
              payload := .body (.right { part := 0, see := false, write := true, give := false }) }
          ] := by decide
        rw [hv3]
        dsimp only [List.filter, isPartRight]
        rw [hnot_end4]
        rfl
      have h2 : ∀ (m : Nat),
          (((List.range m).flatMap (fun k => [deadGiveItem k, deadLendItem k])).filter (fun r =>
            (r.kind == .given || r.kind == .lent) && r.holder == .person 3 &&
            isPartRight r 0 && !l.state.ended.contains r.id)).map (·.id) =
          (List.range m).map deadLendId := by
        intro m
        induction m with
        | zero => rfl
        | succ m' ihm =>
          rw [List.range_succ, List.flatMap_append, List.filter_append, List.map_append, ihm,
              List.map_append, List.map_singleton]
          congr 1
          have hnot_end_lm : l.state.ended.contains (deadLendId m') = false := by
            rw [hended]
            cases hc : ((List.range n).map deadGiveId).contains (deadLendId m') with
            | false => rfl
            | true =>
              rcases List.mem_map.mp (List.contains_iff_mem.mp hc) with ⟨k, _, heq⟩
              unfold deadGiveId deadLendId at heq; omega
          rw [List.flatMap_cons, List.flatMap_nil, List.append_nil]
          dsimp only [List.filter, deadGiveItem, deadLendItem, isPartRight]
          rw [hnot_end_lm]
          rfl
      rw [h1, h2 n]; rfl
    rw [hrids_eq]
    have hall_false : ∀ rid ∈ (4 :: (List.range n).map deadLendId : List Id),
        ((fun (rid : Id) => do
          let it? ← (Query.read (TableKey.lane (.item rid)) : TQuery (Option Item))
          match it? with
          | some it =>
            if (rightOn it (.part 0)).any (fun (x : Right) => x.see) then tableStands rid
            else pure false
          | none => pure false) rid).eval env = false := by
      intro rid hrid
      simp only [List.mem_cons, List.mem_map, List.mem_range] at hrid
      rcases hrid with rfl | ⟨k, hkn, rfl⟩
      · simp only [Query.eval_bind_monad, Query.eval_read]
        have hf4 : env (.lane (.item 4)) = find l.state.started 4 := by
          change tb.get (.item 4) = _; rw [hmatch (.item 4), foldLaneVal]
        rw [hf4, hfind4]; rfl
      · simp only [Query.eval_bind_monad, Query.eval_read]
        have hfl : env (.lane (.item (deadLendId k))) = some (deadLendItem k) := by
          change tb.get (.item (deadLendId k)) = _
          rw [hmatch (.item (deadLendId k)), foldLaneVal, hstarted, find_append,
              find_v3DeadBase_gt4 (by unfold deadLendId; omega), find_deadPairs]
          have hok : 10 ≤ deadLendId k ∧ deadLendId k < 10 + 3 * n := by unfold deadLendId; omega
          have hm0 : (deadLendId k - 10) % 3 ≠ 0 := by unfold deadLendId; omega
          have hm1 : (deadLendId k - 10) % 3 = 1 := by unfold deadLendId; omega
          have hd : (deadLendId k - 10) / 3 = k := by unfold deadLendId; omega
          simp [hok, hm0, hm1, hd]
        rw [hfl]
        dsimp only
        have hsee_true : (rightOn (deadLendItem k) (.part 0)).any (fun (x : Right) => x.see) = true := rfl
        rw [hsee_true]
        simp only [↓reduceIte, eval_tableStands henv.lane_eq hwf_l.chain]
        -- `stands l.state.started l.state.ended (deadLendId k) = false` because `deadGiveId k ∈ l.state.ended`
        unfold stands
        have hfind_lk : find l.state.started (deadLendId k) = some (deadLendItem k) := by
          change tb.get (.item (deadLendId k)) = _ at hfl
          rw [hmatch (.item (deadLendId k))] at hfl; exact hfl
        rw [hfind_lk]
        dsimp only [deadLendItem]
        have hlen_ge2 : 2 ≤ l.state.started.length + 1 := by
          have hv3_len : v3DeadBaseStarted.length = 4 := by decide
          rw [hstarted, List.length_append, hv3_len]; omega
        rcases Nat.exists_eq_add_of_le hlen_ge2 with ⟨f, hf_eq⟩
        rw [hf_eq, show 2 + f = (f + 1) + 1 by omega]
        unfold chainLive
        rw [hfind_lk]
        have hnot_end_lk : l.state.ended.contains (deadLendId k) = false := by
          rw [hended]
          cases hc : ((List.range n).map deadGiveId).contains (deadLendId k) with
          | false => rfl
          | true =>
            rcases List.mem_map.mp (List.contains_iff_mem.mp hc) with ⟨j, _, heq⟩
            unfold deadGiveId deadLendId at heq; omega
        rw [hnot_end_lk]
        dsimp only [deadLendItem]
        unfold chainLive
        have hfind_gk : find l.state.started (deadGiveId k) = some (deadGiveItem k) := by
          rw [hstarted, find_append, find_v3DeadBase_gt4 (by unfold deadGiveId; omega), find_deadPairs]
          have hok : 10 ≤ deadGiveId k ∧ deadGiveId k < 10 + 3 * n := by unfold deadGiveId; omega
          have hm0 : (deadGiveId k - 10) % 3 = 0 := by unfold deadGiveId; omega
          have hd : (deadGiveId k - 10) / 3 = k := by unfold deadGiveId; omega
          simp [hok, hm0, hd]
        have hend_gk : l.state.ended.contains (deadGiveId k) = true := by
          rw [hended]
          exact List.contains_iff_mem.mpr (List.mem_map_of_mem (List.mem_range.mpr hkn))
        rw [hfind_gk, hend_gk]
        rfl
    have hall_pos : ∀ rid ∈ (4 :: (List.range n).map deadLendId : List Id),
        1 ≤ (((fun (rid : Id) => do
          let it? ← (Query.read (TableKey.lane (.item rid)) : TQuery (Option Item))
          match it? with
          | some it =>
            if (rightOn it (.part 0)).any (fun (x : Right) => x.see) then tableStands rid
            else pure false
          | none => pure false) rid).reads env).length := by
      intro rid _
      rw [reads_bind_length]
      simp [Query.reads_read]
    have hlen_ge := reads_anyQuery_all_false_ge env _
      (4 :: (List.range n).map deadLendId : List Id) hall_false hall_pos
    simp only [List.length_cons, List.length_map, List.length_range] at hlen_ge
    exact Nat.le_trans (by omega : n ≤ n + 1)
      (Nat.le_trans hlen_ge
        (Nat.le_trans (Nat.le_add_left _ _)
          (Nat.le_trans (Nat.le_add_left _ _) (Nat.le_add_left _ _))))
  -- Thread `hmaySee_ge` up through `tableRefuser` -> `tableJudge` -> `tableAnswer` -> `laneStepQuery`
  have hrefuser_ge : n ≤ ((tableRefuser Table.v3 (v3BlindWriteAct n) {}).reads env).length := by
    have hopen : (tableOpenFor Table.v3).eval env = .open := by
      rw [eval_tableOpenFor henv.lane_eq]
      unfold openFor openOf unmade
      have hfl : l.state.started.find? (fun it => it.kind == .lane) =
          some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hstarted, List.find?_append]
        have : v3DeadBaseStarted.find? (fun it => it.kind == .lane) =
            some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by decide
        rw [this]; rfl
      have hnu : (l.state.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by
        rw [hstarted, List.any_append]
        have : (v3DeadBaseStarted.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by decide
        rw [this]; rfl
      have hne1 : l.state.ended.contains 1 = false := by
        rw [hended]
        cases hc : ((List.range n).map deadGiveId).contains 1 with
        | false => rfl
        | true =>
          rcases List.mem_map.mp (List.contains_iff_mem.mp hc) with ⟨k, _, heq⟩
          unfold deadGiveId at heq; omega
      rw [hnu, hfl]; dsimp only; rw [hne1]; simp [Table.v3]
    have hlvl : (tableLevelAt Table.v3 {} (v3BlindWriteAct n)).eval env = 3 := by
      rw [eval_tableLevelAt henv.lane_eq]
      unfold levelAt restsOnSilence bySilence startsState Act.level
      have hos : ownerState l.state.started =
          some (2, { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) := by
        unfold ownerState
        have hnil : ((List.range n).flatMap (fun k => [deadGiveItem k, deadLendItem k])).filter
            (fun it => it.kind == .ownerState) = [] := by
          rw [List.filter_eq_nil_iff]
          intro r hr
          rcases List.mem_flatMap.mp hr with ⟨k, _, hkr⟩
          simp only [List.mem_cons, List.not_mem_nil, or_false] at hkr
          rcases hkr with rfl | rfl <;> simp [deadGiveItem, deadLendItem]
        rw [hstarted, List.filter_append, hnil, List.append_nil]
        decide
      simp [Table.v3, Table.entry, v3BlindWriteAct, hos, maxOf]
    have hlim_none : env (.lane (.limit (.part 0))) = none := by
      change tb.get (.limit (.part 0)) = none
      rw [hmatch (.limit (.part 0)), foldLaneVal, hstarted, List.filter_append]
      have h1 : v3DeadBaseStarted.filter (fun r => r.kind == .limit && r.place == .part 0) = [] := by decide
      have h2 : ((List.range n).flatMap (fun k => [deadGiveItem k, deadLendItem k])).filter
          (fun r => r.kind == .limit && r.place == .part 0) = [] := by
        rw [List.filter_eq_nil_iff]
        intro r hr
        rcases List.mem_flatMap.mp hr with ⟨k, _, hkr⟩
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hkr
        rcases hkr with rfl | rfl <;> simp [deadGiveItem, deadLendItem]
      rw [h1, h2]; rfl
    have hpol0 : (env (.base (.policy 0))).cap = none := by
      rw [henv.pol_eq 0 (Or.inl rfl)]
      rfl
    unfold tableRefuser
    rw [reads_bind_length]
    rw [hopen]
    dsimp only
    rw [reads_bind_length]
    rw [hlvl]
    have hg1 : ¬(Table.v3.code.maxAct < (v3BlindWriteAct n).starts.length +
        (v3BlindWriteAct n).ends.length + (v3BlindWriteAct n).standsOn.length) := by
      simp [Table.v3, v3BlindWriteAct]
    have hg2 : (Table.v3.code.refuseEmpty && (v3BlindWriteAct n).starts.isEmpty &&
        (v3BlindWriteAct n).ends.isEmpty) = false := rfl
    have hg3 : (Table.v3.code.eachStart && !oncePerSlot (v3BlindWriteAct n)) = false := rfl
    have hg4 : (!(if Table.v3.code.eachStart then statesOf (v3BlindWriteAct n)
        else (startsState (v3BlindWriteAct n)).toList).all (lawfulState Table.v3.code)) = false := rfl
    simp only [hg1, hg2, hg3, hg4, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    rw [show (allQuery _ (v3BlindWriteAct n).starts).eval env = true from rfl]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hunm : (Open.open == Open.unmade &&
        (v3BlindWriteAct n).starts.any (fun st => st.kind == .lane)) = false := rfl
    have hcls : (Open.open == Open.closed && decide (1 ≤ 3)) = false := rfl
    have hl2 : (2 : Nat) ≤ 3 := by omega
    have hl3 : (3 : Nat) ≤ 3 := by omega
    have hpl : (v3BlindWriteAct n).place = .part 0 := rfl
    have hwho : (v3BlindWriteAct n).sender.who = .person 3 := rfl
    simp only [hunm, hcls, hl2, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    rw [reads_bind_length, hpl]
    simp only [readLane_eq, Query.eval_read, hlim_none]
    rw [reads_bind_length]
    simp only [readBase_eq, Query.eval_read]
    have hlif : limitInForce none (env (.base (.policy 0))).cap = none := by
      rw [hpol0]; rfl
    rw [hlif]
    dsimp only
    simp only [pure_bind_q, Bool.false_eq_true, ↓reduceIte, hl3]
    rw [reads_bind_length, hwho]
    omega
  have hjudge_ge : n ≤ ((tableJudge Table.v3 (v3BlindWriteAct n)).reads env).length := by
    unfold tableJudge
    rw [reads_bind_length, hjp_ev]
    dsimp only
    rw [reads_bind_length, hlive_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3BlindWriteAct n).stamp.base) = 0 := rfl
    rw [hsi0, reads_bind_length, hbacked_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    omega
  have hans_ge : n ≤ ((tableAnswer Table.v3 (v3BlindWriteAct n)).reads env).length := by
    unfold tableAnswer
    have hv1 : Table.v3.idsOnce = true := rfl
    have hv2 : Table.v3.causes = true := rfl
    have hidok : (v3BlindWriteAct n).idOk = true := rfl
    rw [hv1, hv2, hidok]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    simp only [readLane_eq, Query.eval_read]
    have hheld_none' : env (.lane (.actHeld (v3BlindWriteAct n).id)) = none := hheld_none
    dsimp only [TableVal, LaneVal] at hheld_none' ⊢
    rw [hheld_none']
    dsimp only
    have hcause_ev : (tableCauseOk (v3BlindWriteAct n)).eval env = true := rfl
    rw [reads_bind_length, hcause_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Query.reads_map_monad]
    omega
  have hstep_ge : n ≤ (stepReads Table.v3 tb bt (v3BlindWriteAct n)).length := by
    change n ≤ ((laneStepQuery Table.v3 (v3BlindWriteAct n)).reads env).length
    unfold laneStepQuery
    rw [reads_bind_length]
    omega
  refine ⟨rfl, hstep_ge, ?_⟩
  change n ≤ (stepReads Table.v3 tb bt (v3BlindWriteAct n)).length +
    (stepWrites Table.v3 tb bt (v3BlindWriteAct n)).length
  omega

/-- Reachable lane tables under `Table.v3` starting from the empty state `{}`! -/
def ReachableV3 (tb : LaneTables) : Prop :=
  ∃ (base : BaseRecord) (h : List Act),
    tb = (tableRun Table.v3 base {} h).tables

/-- **Theorem (`¬ ActBounded Table.v3 ReachableV3`).**
Even under `Table.v3` starting from completely empty state `{}`, no function of
`actSize` alone bounds `stepWork` across reachable lane states, because ambient
`maySee` scans arbitrary numbers of un-ended depth-1 `.lent` items whose parent
`.given` rights have ended. -/
theorem not_actBounded_v3_from_empty : ¬ ActBounded Table.v3 ReachableV3 := by
  rintro ⟨bound, hbound⟩
  let n := bound 3 + 1
  have hreach : ReachableV3 (tableRun Table.v3 v3DemoBase {} (v3DeadLendsHist n)).tables :=
    ⟨v3DemoBase, v3DeadLendsHist n, rfl⟩
  have h1 := hbound _ (BaseTables.ofBaseRecord v3DemoBase) (v3BlindWriteAct n) hreach
  rw [actSize_v3BlindWriteAct] at h1
  have ⟨_, _, h2⟩ := unbounded_dead_lends_maySee_v3 n
  omega

/-! ### Finding 3: Unbounded distinct `.rule` slots in a part under `Table.v3` from `{}` -/

def v3RuleSlotAct (k : Nat) : Act :=
  { id := .picked (.person 1) (10 + k)
    sender := { who := .person 1, verifier := 0 }
    place := .part 0
    standsOn := [3]
    starts := [
      { id := 100 + k, kind := .rule, holder := .system,
        slot := some (k + 1, 0),
        payload := .body (.rule (.rowsAtMost 100)) }
    ] }

def v3RuleSlotsHist : Nat → List Act
  | 0 => [v3MakeOpenLaneAct, v3GivePart0WriteAct]
  | n + 1 => v3RuleSlotsHist n ++ [v3RuleSlotAct n]

def v3RuleProbeRowAct (n : Nat) : Act :=
  { id := .picked (.person 2) (10 + n)
    sender := { who := .person 2, verifier := 0 }
    place := .part 0
    standsOn := [20]
    starts := [
      { id := 10000 + n, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some 20,
        payload := .body (.row (.value 1)) }
    ] }

@[simp] theorem actSize_v3RuleProbeRowAct (n : Nat) :
    actSize (v3RuleProbeRowAct n) = 3 := rfl

def ruleSlotItem (k : Nat) : Item :=
  { id := 100 + k, kind := .rule, holder := .system,
    slot := some (k + 1, 0), place := .part 0,
    payload := .body (.rule (.rowsAtMost 100)) }

def v3RuleBaseStarted : List Item :=
  (Machine.run Table.v3 v3DemoBase {} [v3MakeOpenLaneAct, v3GivePart0WriteAct]).state.started

private theorem find_v3RuleBase_gt20 {i : Nat} (h : 20 < i) :
    find v3RuleBaseStarted i = none := by
  have hv3 : v3RuleBaseStarted = [
      { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed },
      { id := 2, kind := .ownerState, holder := .system, slot := some (0, 0), place := .fixed,
        payload := .body (.owners { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) },
      { id := 3, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed },
      { id := 20, kind := .given, holder := .person 2, src := some 3, place := .part 0,
        payload := .body (.right { part := 0, see := true, write := true }) }
    ] := by decide
  have h1 : (1 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h2 : (2 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h3 : (3 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  have h20 : (20 == i) = false := beq_eq_false_iff_ne.mpr (by omega)
  rw [hv3]
  simp [find, List.find?, h1, h2, h3, h20]

private theorem find_map_ruleSlot :
    ∀ (n : Nat) (i : Nat),
      find ((List.range n).map ruleSlotItem) i =
        if 100 ≤ i ∧ i < 100 + n then some (ruleSlotItem (i - 100)) else none
  | 0, i => by
    have hnot : ¬(100 ≤ i ∧ i < 100) := by omega
    simp [find, hnot]
  | n + 1, i => by
    rw [List.range_succ, List.map_append, List.map_singleton, find_append,
        find_map_ruleSlot n i]
    by_cases h1 : 100 ≤ i ∧ i < 100 + n
    · have h2 : 100 ≤ i ∧ i < 100 + (n + 1) := ⟨h1.1, by omega⟩
      simp [h1, h2]
    · simp only [h1, ↓reduceIte, Option.none_or, find, List.find?, ruleSlotItem]
      by_cases heq : 100 + n = i
      · subst heq
        have h2 : 100 ≤ 100 + n ∧ 100 + n < 100 + (n + 1) := ⟨by omega, by omega⟩
        have hsub : 100 + n - 100 = n := by omega
        simp [h2, hsub]
      · have hne : (100 + n == i) = false := beq_eq_false_iff_ne.mpr heq
        have h2 : ¬(100 ≤ i ∧ i < 100 + (n + 1)) := by omega
        simp [hne, h2]

private theorem v3RuleSlots_run_inv :
    ∀ (n : Nat),
      let l := Machine.run Table.v3 v3DemoBase {} (v3RuleSlotsHist n)
      l.state.started = v3RuleBaseStarted ++ (List.range n).map ruleSlotItem ∧
      l.state.ended = [] ∧
      reachedOf l.state (.part 0) = {} ∧
      (∀ aid ∈ l.record.map (·.act.id),
        aid = .picked (.person 1) 1 ∨
        aid = .picked (.person 1) 2 ∨
        (∃ k < n, aid = .picked (.person 1) (10 + k)))
  | 0 => by
    refine ⟨by simp [v3RuleSlotsHist, v3RuleBaseStarted], by decide, by decide, ?_⟩
    intro aid haid
    dsimp only [v3RuleSlotsHist] at haid
    have hrec : (Machine.run Table.v3 v3DemoBase {} [v3MakeOpenLaneAct, v3GivePart0WriteAct]).record.map (·.act.id) =
        [.picked (.person 1) 1, .picked (.person 1) 2] := by decide
    rw [hrec] at haid
    simp only [List.mem_cons, List.not_mem_nil, or_false] at haid
    rcases haid with rfl | rfl
    · exact Or.inl rfl
    · exact Or.inr (Or.inl rfl)
  | n + 1 => by
    dsimp only
    rcases v3RuleSlots_run_inv n with ⟨hst, hend, hreach, hrec⟩
    unfold Machine.run at *
    rw [v3RuleSlotsHist, List.foldl_append, List.foldl_cons, List.foldl_nil]
    let l := (v3RuleSlotsHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨{}, []⟩
    have hl_def : (v3RuleSlotsHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨{}, []⟩ = l := rfl
    rw [hl_def] at hst hend hreach hrec ⊢
    have hheld : l.held (.picked (.person 1) (10 + n)) = none := by
      unfold Line.held
      cases hf : l.record.find? (fun j => j.act.id == .picked (.person 1) (10 + n) && j.act.idOk) with
      | none => rfl
      | some j =>
        have hm := List.mem_of_find?_eq_some hf
        have hpred := List.find?_some hf
        simp only [Bool.and_eq_true, beq_iff_eq] at hpred
        have hmem_id : .picked (.person 1) (10 + n) ∈ l.record.map (·.act.id) :=
          hpred.1 ▸ List.mem_map_of_mem hm
        rcases hrec _ hmem_id with h | h | ⟨k, hkn, h⟩ <;>
          simp [ActId.picked.injEq] at h <;> omega
    have hfind_fresh : find l.state.started (100 + n) = none := by
      rw [hst, find_append, find_v3RuleBase_gt20 (by omega), find_map_ruleSlot]
      have hnot : ¬(100 ≤ 100 + n ∧ 100 + n < 100 + n) := by omega
      simp [hnot]
    have hnot_con : (l.state.started.map (·.id)).contains (100 + n) = false := by
      cases hc : (l.state.started.map (·.id)).contains (100 + n) with
      | false => rfl
      | true =>
        have hm := find_isSome_iff_mem_ids.mpr (List.contains_iff_mem.mp hc)
        rw [hfind_fresh] at hm; cases hm
    have hfind3 : find l.state.started 3 =
        some { id := 3, kind := .ownership, holder := .person 1,
               payload := .body .none, place := .fixed } := by
      rw [hst, find_append]
      have : find v3RuleBaseStarted 3 =
          some { id := 3, kind := .ownership, holder := .person 1,
                 payload := .body .none, place := .fixed } := by decide
      rw [this]
    have hstands3 : stands l.state.started l.state.ended 3 = true := by
      unfold stands; rw [hfind3]; dsimp only
      cases hlen : l.state.started.length + 1 with
      | zero => omega
      | succ f => unfold chainLive; rw [hfind3, hend]; rfl
    have hopen : openFor Table.v3 l.state = .open := by
      unfold openFor openOf unmade
      have hfl : l.state.started.find? (fun it => it.kind == .lane) =
          some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hst, List.find?_append]
        have : v3RuleBaseStarted.find? (fun it => it.kind == .lane) =
            some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by decide
        rw [this]; rfl
      have hnu : (l.state.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by
        rw [hst, List.any_append]
        have : (v3RuleBaseStarted.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by decide
        rw [this]; rfl
      rw [hnu, hfl, hend]; simp [Table.v3]
    have hinb : inBase Table.v3 l.state.started = false := by
      unfold inBase isBase; rw [hst, List.any_append]
      have : (v3RuleBaseStarted.any (fun it => it.kind == .lane)) = true := by decide
      rw [this]; simp
    have hjp : judgingPoint Table.v3 l.state (v3RuleSlotAct n) = {} := by
      unfold judgingPoint; simp [Table.v3, v3RuleSlotAct, hreach, Stamp.later]
    have hans : l.answer Table.v3 v3DemoBase (v3RuleSlotAct n) = .judged .taken := by
      have hv1 : Table.v3.idsOnce = true := rfl
      have hv2 : Table.v3.causes = true := rfl
      have hidok : (v3RuleSlotAct n).idOk = true := rfl
      have hcause : l.causeOk (v3RuleSlotAct n) = true := rfl
      have hheld' : l.held (v3RuleSlotAct n).id = none := hheld
      unfold Line.answer
      rw [hv1, hv2, hidok, hheld', hcause]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      congr 1
      unfold judge
      dsimp only
      rw [hjp]
      have hlive : liveWith Table.v3.staleInLive (v3RuleSlotAct n) l.state.started l.state.ended = true := by
        unfold liveWith namesOk
        dsimp only [v3RuleSlotAct]
        simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
        rw [hnot_con, hstands3]
        rfl
      have hbacked : Backed (v3RuleSlotAct n) l.state.started l.state.ended {}
          (BaseRecord.at v3DemoBase 0).toSignIns Table.v3 = true := by
        unfold Backed placed mustSign caused startBacked ownsNow stood payloadOk
        simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3RuleSlotAct,
          hinb, hfind3,
          v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, makes]
      have href : refuser (v3RuleSlotAct n) (viewOf Table.v3 l.state (v3RuleSlotAct n))
          (openFor Table.v3 l.state) (BaseRecord.at v3DemoBase 0)
          (levelAt Table.v3 l.state {} (v3RuleSlotAct n)) Table.v3.code = none := by
        rw [hopen]
        unfold refuser levelAt Act.level restsOnSilence bySilence startsState
        have hos : ownerState l.state.started =
            some (2, { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) := by
          unfold ownerState
          have hnil : ((List.range n).map ruleSlotItem).filter (fun it => it.kind == .ownerState) = [] := by
            rw [List.filter_eq_nil_iff]
            intro r hr
            rcases List.mem_map.mp hr with ⟨k, _, rfl⟩
            simp [ruleSlotItem]
          rw [hst, List.filter_append, hnil, List.append_nil]
          decide
        simp [Table.v3, Table.entry, v3RuleSlotAct, hos, oncePerSlot, statesOf, maxOf]
      have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3RuleSlotAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hlive, hsi0, hnow0, hbacked, href]
      rfl
    unfold Line.step
    rw [hans]
    dsimp only
    simp only [beq_self_eq_true, ↓reduceIte, hjp]
    refine ⟨?_, ?_, ?_, ?_⟩
    · unfold State.take
      dsimp only [v3RuleSlotAct, List.map]
      rw [hst, List.range_succ, List.map_append, List.map_singleton, List.append_assoc]
      rfl
    · unfold State.take; simp [v3RuleSlotAct, hend]
    · rw [reachedOf_take]; simp [v3RuleSlotAct, hreach, Stamp.later]
    · intro aid haid
      dsimp only [v3RuleSlotAct] at haid
      rw [List.map_append, List.map_singleton] at haid
      rcases List.mem_append.mp haid with hm0 | hnew
      · rcases hrec _ hm0 with h | h | ⟨k, hkn, hk⟩
        · exact Or.inl h
        · exact Or.inr (Or.inl h)
        · exact Or.inr (Or.inr ⟨k, by omega, hk⟩)
      · simp only [List.mem_singleton] at hnew
        exact Or.inr (Or.inr ⟨n, Nat.lt_succ_self n, hnew⟩)

private theorem foldSlotRules_ruleSlotItems :
    ∀ (n : Nat),
      foldSlotRules (v3RuleBaseStarted ++ (List.range n).map ruleSlotItem) .rule (some (.part 0)) =
        (List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100)))
  | 0 => by decide
  | n + 1 => by
    rw [List.range_succ, List.map_append, List.map_singleton, ← List.append_assoc]
    unfold foldSlotRules at *
    rw [List.foldl_append]
    change (let acc := foldSlotRules (v3RuleBaseStarted ++ (List.range n).map ruleSlotItem) .rule (some (.part 0))
      if (ruleSlotItem n).kind == .rule && (some (Place.part 0)).all (· == (ruleSlotItem n).place) then
        acc.filter (fun e => e.1 != (ruleSlotItem n).slot) ++ [((ruleSlotItem n).slot, ruleOf (ruleSlotItem n))]
      else acc) = _
    rw [foldSlotRules_ruleSlotItems n]
    dsimp only [ruleSlotItem, ruleOf]
    simp only [beq_self_eq_true, Option.all, Bool.and_self, ↓reduceIte]
    have hfilt : ((List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100)))).filter
        (fun e => e.1 != some (n + 1, 0)) =
        (List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100))) := by
      have hall : ∀ e ∈ (List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100))),
          (e.1 != some (n + 1, 0)) = true := by
        intro e he
        rcases List.mem_map.mp he with ⟨k, hk, rfl⟩
        have hkn : k < n := List.mem_range.mp hk
        exact bne_iff_ne.mpr (by intro h; injection h with hp; injection hp with h1 _; omega)
      generalize (List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100))) = xs at hall
      induction xs with
      | nil => rfl
      | cons hd tl iht =>
        rw [List.filter_cons, hall hd (List.Mem.head _)]
        simp [iht (fun x hx => hall x (List.Mem.tail _ hx))]
    rw [hfilt, List.map_append, List.map_singleton]

/-- **Unbounded Rule-Slots Witness (`Table.v3` from `{}`, `∀ n : Nat`).**
Starting from `{}` under `Table.v3`, `n` `.rule` acts on distinct slots
`(k + 1, 0)` of `.part 0` accumulate `n` active `.rowsAtMost 100` rules in
`LaneKey.rules (.part 0)` (`n + 1` in `rulesOf`), forcing a single row write
`v3RuleProbeRowAct n` (`actSize = 3`) by a writer with `see` to perform `≥ n`
dynamic point reads — even with zero `.lent` items in the lane. -/
theorem unbounded_rule_slots_v3 (n : Nat) :
    let l := Machine.run Table.v3 v3DemoBase {} (v3RuleSlotsHist n)
    let tb := (tableRun Table.v3 v3DemoBase {} (v3RuleSlotsHist n)).tables
    let bt := BaseTables.ofBaseRecord v3DemoBase
    actSize (v3RuleProbeRowAct n) = 3 ∧
    (tb.get (.rules (.part 0))).length = n ∧
    (rulesOf Table.v3 l.state (.part 0)).length = n + 1 ∧
    n ≤ (stepReads Table.v3 tb bt (v3RuleProbeRowAct n)).length ∧
    n ≤ stepWork Table.v3 tb bt (v3RuleProbeRowAct n) := by
  dsimp only
  let l := Machine.run Table.v3 v3DemoBase {} (v3RuleSlotsHist n)
  let tb := (tableRun Table.v3 v3DemoBase {} (v3RuleSlotsHist n)).tables
  let bt := BaseTables.ofBaseRecord v3DemoBase
  let env := tableEnv tb bt true
  have hmatch : MatchesFold Table.v3 l tb :=
    fusion_tables v3DemoBase (v3RuleSlotsHist n) wf_v3 StateWf.empty
  have hwf_l : StateWf l.state :=
    (fusion_runFrom wf_v3 (ofBaseRecord_matches v3DemoBase) (v3RuleSlotsHist n)
      ⟨{}, []⟩ ⟨LaneTables.ofState Table.v3 {}, []⟩ StateWf.empty
      (ofState_matchesFold Table.v3 {} StateWf.empty.chain) rfl).2.2
  rcases v3RuleSlots_run_inv n with ⟨hstarted, hended, hreach, hrec⟩
  have henv : EnvMatches Table.v3 v3DemoBase l env true :=
    EnvMatches.of_tables true hmatch (ofBaseRecord_matches v3DemoBase)
  have htb_rules : tb.get (.rules (.part 0)) =
      (List.range n).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100))) := by
    rw [hmatch (.rules (.part 0)), foldLaneVal, hstarted, foldSlotRules_ruleSlotItems]
  have htb_len : (tb.get (.rules (.part 0))).length = n := by
    rw [htb_rules, List.length_map, List.length_range]
  have hrulesOf_eq : rulesOf Table.v3 l.state (.part 0) =
      (List.range n).map (fun _ => Rule.rowsAtMost 100) ++ [Rule.stale .latest] := by
    rw [← eval_tableRulesOf henv.lane_eq hwf_l.chain]
    unfold tableRulesOf
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq, Query.eval_read]
    change (let rs := (tb.get (.rules (.part 0))).filterMap (·.2)
      if Table.v3.staleIsARule && !rs.any Rule.isStale then rs ++ [.stale Table.v3.stale] else rs) = _
    rw [htb_rules]
    have hfm : ∀ (m : Nat),
        ((List.range m).map (fun k => (some (k + 1, 0), some (Rule.rowsAtMost 100)))).filterMap (·.2) =
          (List.range m).map (fun _ => Rule.rowsAtMost 100) := by
      intro m
      induction m with
      | zero => rfl
      | succ m' ihm =>
        rw [List.range_succ, List.map_append, List.filterMap_append, ihm,
            List.map_append]
        rfl
    rw [hfm n]
    have hnostale : ∀ (m : Nat),
        (((List.range m).map (fun _ => Rule.rowsAtMost 100)).any Rule.isStale) = false := by
      intro m
      induction m with
      | zero => rfl
      | succ m' ihm =>
        rw [List.range_succ, List.map_append, List.any_append, ihm]
        rfl
    simp [Table.v3, hnostale n]
  have hrulesOf_len : (rulesOf Table.v3 l.state (.part 0)).length = n + 1 := by
    rw [hrulesOf_eq, List.length_append, List.length_map, List.length_range, List.length_singleton]
  -- Evaluate `v3RuleProbeRowAct n` up to `tableRefuser` at level 3
  have hheld_none : env (.lane (.actHeld (.picked (.person 2) (10 + n)))) = none := by
    change tb.get (.actHeld (.picked (.person 2) (10 + n))) = none
    rw [hmatch (.actHeld (.picked (.person 2) (10 + n))), foldLaneVal]
    unfold Line.held
    cases hf : l.record.find? (fun j => j.act.id == .picked (.person 2) (10 + n) && j.act.idOk) with
    | none => rfl
    | some j =>
      have hm := List.mem_of_find?_eq_some hf
      have hpred := List.find?_some hf
      simp only [Bool.and_eq_true, beq_iff_eq] at hpred
      have hmem_id : .picked (.person 2) (10 + n) ∈ l.record.map (·.act.id) :=
        hpred.1 ▸ List.mem_map_of_mem hm
      rcases hrec _ hmem_id with h | h | ⟨k, _, h⟩ <;> cases h
  have hfind_row_none : find l.state.started (10000 + n) = none := by
    rw [hstarted, find_append, find_v3RuleBase_gt20 (by omega), find_map_ruleSlot]
    have hnot : ¬(100 ≤ 10000 + n ∧ 10000 + n < 100 + n) := by omega
    simp [hnot]
  have hnot_con_row : (l.state.started.map (·.id)).contains (10000 + n) = false := by
    cases hc : (l.state.started.map (·.id)).contains (10000 + n) with
    | false => rfl
    | true =>
      have hm := find_isSome_iff_mem_ids.mpr (List.contains_iff_mem.mp hc)
      rw [hfind_row_none] at hm; cases hm
  have hfind20 : find l.state.started 20 =
      some { id := 20, kind := .given, holder := .person 2, src := some 3, place := .part 0,
             payload := .body (.right { part := 0, see := true, write := true }) } := by
    rw [hstarted, find_append]
    have : find v3RuleBaseStarted 20 =
        some { id := 20, kind := .given, holder := .person 2, src := some 3, place := .part 0,
               payload := .body (.right { part := 0, see := true, write := true }) } := by decide
    rw [this]
  have hstands20 : stands l.state.started l.state.ended 20 = true := by
    unfold stands; rw [hfind20]; dsimp only
    cases hlen : l.state.started.length + 1 with
    | zero => omega
    | succ f => unfold chainLive; rw [hfind20, hended]; rfl
  have hlive_ev : (tableLiveWith Table.v3.staleInLive (v3RuleProbeRowAct n)).eval env = true := by
    rw [eval_tableLiveWith henv.lane_eq hwf_l.chain]
    unfold liveWith namesOk distinct
    dsimp only [v3RuleProbeRowAct]
    simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
    change (l.state.started.map (·.id)).contains (10000 + n) = false at hnot_con_row
    rw [hnot_con_row, hstands20]
    rfl
  have hjp_ev : (tableJudgingPoint Table.v3 (v3RuleProbeRowAct n)).eval env = {} := by
    rw [eval_tableJudgingPoint henv.lane_eq hwf_l.chain]
    change reachedOf l.state (.part 0) = {} at hreach
    unfold judgingPoint; simp [Table.v3, v3RuleProbeRowAct, hreach, Stamp.later]
  have hinb : inBase Table.v3 l.state.started = false := by
    unfold inBase isBase; rw [hstarted, List.any_append]
    have : (v3RuleBaseStarted.any (fun it => it.kind == .lane)) = true := by decide
    rw [this]; simp
  have hbacked_ev : (tableBacked Table.v3 (v3RuleProbeRowAct n) {} 0).eval env = true := by
    rw [eval_tableBacked henv hwf_l.chain _ _ _ (Or.inl rfl)]
    unfold Backed placed mustSign caused startBacked stood payloadOk
    simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3RuleProbeRowAct,
      hinb, hfind20, rightOn,
      v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, makes]
  have hcanSee : (tableMaySee (.person 2) (.part 0)).eval env = true := by
    rw [eval_tableMaySee henv.lane_eq hwf_l.chain]
    unfold maySee
    rw [List.any_eq_true]
    exact ⟨_, find_mem_list hfind20, by simp [hstands20, rightOn]⟩
  have hrowCount0 : env (.lane (.rowCount (.part 0))) = 0 := by
    change tb.get (.rowCount (.part 0)) = 0
    rw [hmatch (.rowCount (.part 0)), foldLaneVal, hstarted, List.filter_append]
    have h1 : v3RuleBaseStarted.filter (fun r => r.kind == .row && r.place == .part 0) = [] := by decide
    have h2 : ((List.range n).map ruleSlotItem).filter (fun r => r.kind == .row && r.place == .part 0) = [] := by
      rw [List.filter_eq_nil_iff]
      intro r hr
      rcases List.mem_map.mp hr with ⟨k, _, rfl⟩
      simp [ruleSlotItem]
    rw [h1, h2]; rfl
  have hrules_reads_ge : n ≤
      ((anyQuery (fun r =>
        tableRuleObjects Table.v3.code.rulesBySee true (.part 0) r
          { id := 10000 + n, kind := .row, holder := .person 2,
            slot := some (0, 0), src := some 20,
            payload := .body (.row (.value 1)) })
        ((List.range n).map (fun _ => Rule.rowsAtMost 100) ++ [Rule.stale .latest])).reads env).length := by
    have hsplit_any : ∀ (xs ys : List Rule) (f : Rule → TQuery Bool),
        (∀ x ∈ xs, (f x).eval env = false) →
        ((anyQuery f xs).reads env).length ≤ ((anyQuery f (xs ++ ys)).reads env).length := by
      intro xs ys f hfalse
      induction xs with
      | nil => simp [anyQuery, Query.reads_pure]
      | cons x tl ih =>
        simp only [List.cons_append, anyQuery]
        rw [reads_bind_length, reads_bind_length]
        have hx : (f x).eval env = false := hfalse x (List.Mem.head _)
        rw [hx]
        simp only [Bool.false_eq_true, ↓reduceIte]
        have htl := ih (fun y hy => hfalse y (List.Mem.tail _ hy))
        omega
    have hxs_false : ∀ r ∈ (List.range n).map (fun _ => Rule.rowsAtMost 100),
        (tableRuleObjects Table.v3.code.rulesBySee true (.part 0) r
          { id := 10000 + n, kind := .row, holder := .person 2,
            slot := some (0, 0), src := some 20,
            payload := .body (.row (.value 1)) }).eval env = false := by
      intro r hr
      rcases List.mem_map.mp hr with ⟨_, _, rfl⟩
      unfold tableRuleObjects
      simp [hrowCount0]
    have hxs_pos : ∀ r ∈ (List.range n).map (fun _ => Rule.rowsAtMost 100),
        1 ≤ ((tableRuleObjects Table.v3.code.rulesBySee true (.part 0) r
          { id := 10000 + n, kind := .row, holder := .person 2,
            slot := some (0, 0), src := some 20,
            payload := .body (.row (.value 1)) }).reads env).length := by
      intro r hr
      rcases List.mem_map.mp hr with ⟨_, _, rfl⟩
      unfold tableRuleObjects
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      rw [reads_bind_length]
      simp [Query.reads_read]
    have h1 := reads_anyQuery_all_false_ge env _
      ((List.range n).map (fun _ => Rule.rowsAtMost 100)) hxs_false hxs_pos
    have h2 := hsplit_any ((List.range n).map (fun _ => Rule.rowsAtMost 100))
      [Rule.stale .latest] _ hxs_false
    simp only [List.length_map, List.length_range] at h1
    omega
  have hrefuser_ge : n ≤ ((tableRefuser Table.v3 (v3RuleProbeRowAct n) {}).reads env).length := by
    have hopen : (tableOpenFor Table.v3).eval env = .open := by
      rw [eval_tableOpenFor henv.lane_eq]
      unfold openFor openOf unmade
      have hfl : l.state.started.find? (fun it => it.kind == .lane) =
          some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hstarted, List.find?_append]
        have : v3RuleBaseStarted.find? (fun it => it.kind == .lane) =
            some { id := 1, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by decide
        rw [this]; rfl
      have hnu : (l.state.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by
        rw [hstarted, List.any_append]
        have : (v3RuleBaseStarted.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by decide
        rw [this]; rfl
      rw [hnu, hfl, hended]; simp [Table.v3]
    have hlvl : (tableLevelAt Table.v3 {} (v3RuleProbeRowAct n)).eval env = 3 := by
      rw [eval_tableLevelAt henv.lane_eq]
      unfold levelAt restsOnSilence bySilence startsState Act.level
      have hos : ownerState l.state.started =
          some (2, { seats := [⟨3, 1, 1⟩], T := 1, signatures := false }) := by
        unfold ownerState
        have hnil : ((List.range n).map ruleSlotItem).filter (fun it => it.kind == .ownerState) = [] := by
          rw [List.filter_eq_nil_iff]
          intro r hr
          rcases List.mem_map.mp hr with ⟨k, _, rfl⟩
          simp [ruleSlotItem]
        rw [hstarted, List.filter_append, hnil, List.append_nil]
        decide
      simp [Table.v3, Table.entry, v3RuleProbeRowAct, hos, maxOf]
    have hlim_none : env (.lane (.limit (.part 0))) = none := by
      change tb.get (.limit (.part 0)) = none
      rw [hmatch (.limit (.part 0)), foldLaneVal, hstarted, List.filter_append]
      have h1 : v3RuleBaseStarted.filter (fun r => r.kind == .limit && r.place == .part 0) = [] := by decide
      have h2 : ((List.range n).map ruleSlotItem).filter (fun r => r.kind == .limit && r.place == .part 0) = [] := by
        rw [List.filter_eq_nil_iff]
        intro r hr
        rcases List.mem_map.mp hr with ⟨k, _, rfl⟩
        simp [ruleSlotItem]
      rw [h1, h2]; rfl
    have hpol0 : (env (.base (.policy 0))).cap = none := by
      rw [henv.pol_eq 0 (Or.inl rfl)]; rfl
    have hrs_ev : (tableRulesOf Table.v3 (.part 0)).eval env =
        (List.range n).map (fun _ => Rule.rowsAtMost 100) ++ [Rule.stale .latest] := by
      rw [eval_tableRulesOf henv.lane_eq hwf_l.chain, hrulesOf_eq]
    unfold tableRefuser
    rw [reads_bind_length, hopen]
    dsimp only
    rw [reads_bind_length, hlvl]
    have hg1 : ¬(Table.v3.code.maxAct < (v3RuleProbeRowAct n).starts.length +
        (v3RuleProbeRowAct n).ends.length + (v3RuleProbeRowAct n).standsOn.length) := by
      simp [Table.v3, v3RuleProbeRowAct]
    have hg2 : (Table.v3.code.refuseEmpty && (v3RuleProbeRowAct n).starts.isEmpty &&
        (v3RuleProbeRowAct n).ends.isEmpty) = false := rfl
    have hg3 : (Table.v3.code.eachStart && !oncePerSlot (v3RuleProbeRowAct n)) = false := rfl
    have hg4 : (!(if Table.v3.code.eachStart then statesOf (v3RuleProbeRowAct n)
        else (startsState (v3RuleProbeRowAct n)).toList).all (lawfulState Table.v3.code)) = false := rfl
    simp only [hg1, hg2, hg3, hg4, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    rw [show (allQuery _ (v3RuleProbeRowAct n).starts).eval env = true from rfl]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hunm : (Open.open == Open.unmade &&
        (v3RuleProbeRowAct n).starts.any (fun st => st.kind == .lane)) = false := rfl
    have hcls : (Open.open == Open.closed && decide (1 ≤ 3)) = false := rfl
    have hl2 : (2 : Nat) ≤ 3 := by omega
    have hl3 : (3 : Nat) ≤ 3 := by omega
    have hpl : (v3RuleProbeRowAct n).place = .part 0 := rfl
    have hwho : (v3RuleProbeRowAct n).sender.who = .person 2 := rfl
    have hstarts_eq : (v3RuleProbeRowAct n).starts = [
        { id := 10000 + n, kind := .row, holder := .person 2,
          slot := some (0, 0), src := some 20,
          payload := .body (.row (.value 1)) }
      ] := rfl
    simp only [hunm, hcls, hl2, Bool.false_eq_true, ↓reduceIte, pure_bind_q]
    rw [reads_bind_length, hpl]
    simp only [readLane_eq, Query.eval_read, hlim_none]
    rw [reads_bind_length]
    simp only [readBase_eq, Query.eval_read]
    have hlif : limitInForce none (env (.base (.policy 0))).cap = none := by
      rw [hpol0]; rfl
    rw [hlif]
    dsimp only
    simp only [pure_bind_q, Bool.false_eq_true, ↓reduceIte, hl3]
    rw [reads_bind_length, hwho, hcanSee]
    rw [reads_bind_length, hrs_ev]
    rw [reads_bind_length, reads_bind_length, hstarts_eq]
    have hsing := reads_anyQuery_singleton env
      (fun (st : Start) =>
        if st.kind != .row then pure false
        else do
          let localObj ← anyQuery (tableRuleObjects Table.v3.code.rulesBySee true (.part 0) · st)
            ((List.range n).map (fun _ => Rule.rowsAtMost 100) ++ [Rule.stale .latest])
          if localObj then pure true
          else
            anyQuery
              (tableRuleObjects Table.v3.code.rulesBySee
                (if Table.v3.code.globalByAct then false else true) (.part 0) · st)
              (Query.eval env (readBase (.policy 0))).globalRules)
      { id := 10000 + n, kind := .row, holder := .person 2,
        slot := some (0, 0), src := some 20,
        payload := .body (.row (.value 1)) }
    have hsing' := hsing
    simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, readBase_eq] at hsing'
    rw [reads_bind_length] at hsing'
    omega
  have hjudge_ge : n ≤ ((tableJudge Table.v3 (v3RuleProbeRowAct n)).reads env).length := by
    unfold tableJudge
    rw [reads_bind_length, hjp_ev]
    dsimp only
    rw [reads_bind_length, hlive_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3RuleProbeRowAct n).stamp.base) = 0 := rfl
    rw [hsi0, reads_bind_length, hbacked_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    omega
  have hans_ge : n ≤ ((tableAnswer Table.v3 (v3RuleProbeRowAct n)).reads env).length := by
    unfold tableAnswer
    have hv1 : Table.v3.idsOnce = true := rfl
    have hv2 : Table.v3.causes = true := rfl
    have hidok : (v3RuleProbeRowAct n).idOk = true := rfl
    rw [hv1, hv2, hidok]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    rw [reads_bind_length]
    simp only [readLane_eq, Query.eval_read]
    have hheld_none' : env (.lane (.actHeld (v3RuleProbeRowAct n).id)) = none := hheld_none
    dsimp only [TableVal, LaneVal] at hheld_none' ⊢
    rw [hheld_none']
    dsimp only
    have hcause_ev : (tableCauseOk (v3RuleProbeRowAct n)).eval env = true := rfl
    rw [reads_bind_length, hcause_ev]
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Query.reads_map_monad]
    omega
  have hstep_ge : n ≤ (stepReads Table.v3 tb bt (v3RuleProbeRowAct n)).length := by
    change n ≤ ((laneStepQuery Table.v3 (v3RuleProbeRowAct n)).reads env).length
    unfold laneStepQuery
    rw [reads_bind_length]
    omega
  refine ⟨rfl, htb_len, hrulesOf_len, hstep_ge, ?_⟩
  change n ≤ (stepReads Table.v3 tb bt (v3RuleProbeRowAct n)).length +
    (stepWrites Table.v3 tb bt (v3RuleProbeRowAct n)).length
  omega

/-! ### Finding 4: Unbounded `OwnerState.seats` and `Θ(n)` vs. `O(1)` challenge separation -/

def nSeatsOwnerState (n : Nat) : OwnerState :=
  { seats := (List.range (n + 1)).map (fun k => ⟨k + 1, k + 1, 1⟩)
    T := if n == 0 then 1 else 2
    timer := some 10
    signatures := false }

private theorem distinct_map_range_seats :
    ∀ (m : Nat), distinct (((List.range m).map (fun k => (⟨k + 1, k + 1, 1⟩ : Seat))).map (·.person)) = true := by
  intro m
  apply distinct_iff_nodup.mpr
  induction m with
  | zero => simp
  | succ m' ih =>
    rw [List.range_succ, List.map_append, List.map_append, List.map_singleton, List.map_singleton]
    have hnot : m' + 1 ∉ ((List.range m').map (fun k => (⟨k + 1, k + 1, 1⟩ : Seat))).map (·.person) := by
      intro hm
      rw [List.map_map] at hm
      rcases List.mem_map.mp hm with ⟨k, hk, heq⟩
      have hkn : k < m' := List.mem_range.mp hk
      have heq' : k + 1 = m' + 1 := heq
      exact Nat.ne_of_lt hkn (Nat.add_right_cancel heq')
    -- Nodup of snoc
    have hsnoc : ∀ {α : Type} {xs : List α} {x : α}, xs.Nodup → x ∉ xs → (xs ++ [x]).Nodup := by
      intro α xs x
      induction xs with
      | nil => simp
      | cons y ys ihy =>
        intro hnd hnx
        simp only [List.nodup_cons, List.mem_cons, not_or] at hnd hnx
        simp [List.cons_append, List.nodup_cons, List.mem_append, hnd.1, Ne.symm hnx.1,
          ihy hnd.2 hnx.2]
    exact hsnoc ih hnot

private theorem sum_ones_range :
    ∀ (m acc : Nat),
      (((List.range m).map (fun k => (⟨k + 1, k + 1, 1⟩ : Seat))).map (·.weight)).foldl (· + ·) acc =
        acc + m
  | 0, acc => by simp
  | m + 1, acc => by
    rw [List.range_succ, List.map_append, List.map_append, List.foldl_append,
        sum_ones_range m acc]
    simp; omega

/-- **`Table.v3.code` allows `OwnerState.seats` of arbitrarily large length `n + 1`.**
Because `maxAct` only caps `starts.length + ends.length + standsOn.length` per
single act (not `os.seats.length`), successive owner acts can grow `os.seats`
to any `n + 1` while satisfying `lawfulState Table.v3.code`. -/
theorem lawfulState_unbounded_seats_v3 (n : Nat) :
    lawfulState Table.v3.code (nSeatsOwnerState n) = true ∧
    (nSeatsOwnerState n).seats.length = n + 1 := by
  refine ⟨?_, by simp [nSeatsOwnerState]⟩
  cases n with
  | zero => decide
  | succ m =>
    unfold lawfulState nSeatsOwnerState
    have hall_pos : (((List.range (m + 2)).map (fun k => (⟨k + 1, k + 1, 1⟩ : Seat))).all
        (fun s => decide (1 ≤ s.weight))) = true := by
      apply List.all_eq_true.mpr
      intro s hs
      rcases List.mem_map.mp hs with ⟨k, _, rfl⟩
      rfl
    have hall_lt2 : (((List.range (m + 2)).map (fun k => (⟨k + 1, k + 1, 1⟩ : Seat))).all
        (fun s => decide (s.weight < 2))) = true := by
      apply List.all_eq_true.mpr
      intro s hs
      rcases List.mem_map.mp hs with ⟨k, _, rfl⟩
      rfl
    have hsum := sum_ones_range (m + 2) 0
    have hdist := distinct_map_range_seats (m + 2)
    have hne0 : (m + 1 == 0) = false := rfl
    dsimp only
    rw [hne0]
    simp only [Bool.false_eq_true, ↓reduceIte]
    rw [hsum, hall_pos, hall_lt2, hdist]
    have h2le : decide (2 ≤ 0 + (m + 2)) = true := decide_eq_true (by omega)
    rw [h2le]
    simp [Table.v3]

/-- Two-owner open lane state under `Table.v3` (`T = 2`, `signatures = false`, `timer = some 10`). -/
def v3TwoOwnerInit : State :=
  State.lane [⟨1, 1, 1⟩, ⟨2, 2, 1⟩] 2 3 4 (some 10) false

theorem v3TwoOwnerInit_wf : StateWf v3TwoOwnerInit :=
  StateWf.of_bootstrap v3TwoOwnerInit (by decide) rfl (by decide) (by decide) (by decide)

def v3ChallengeAct (k : Nat) : Act :=
  { id := .picked (.person 1) (10 + k)
    sender := { who := .person 1, verifier := 0 }
    place := .fixed
    standsOn := [1]
    starts := [
      { id := 100 + k, kind := .challenge, holder := .person 1,
        payload := .body (.person 2) }
    ] }

def v3ChallengeHist : Nat → List Act
  | 0 => []
  | n + 1 => v3ChallengeHist n ++ [v3ChallengeAct n]

def challengeItem (k : Nat) : Item :=
  { id := 100 + k, kind := .challenge, holder := .person 1, place := .fixed,
    payload := .body (.person 2) }

private theorem v3ChallengeHist_run_inv :
    ∀ (n : Nat),
      let l := Machine.run Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)
      l.state.started = v3TwoOwnerInit.started ++ (List.range n).map challengeItem ∧
      l.state.ended = [] ∧
      reachedOf l.state .fixed = {} ∧
      (∀ aid ∈ l.record.map (·.act.id), ∃ k < n, aid = .picked (.person 1) (10 + k))
  | 0 => ⟨by simp [Machine.run, v3ChallengeHist], rfl, rfl, fun _ h => by cases h⟩
  | n + 1 => by
    dsimp only
    rcases v3ChallengeHist_run_inv n with ⟨hst, hend, hreach, hrec⟩
    unfold Machine.run at *
    rw [v3ChallengeHist, List.foldl_append, List.foldl_cons, List.foldl_nil]
    let l := (v3ChallengeHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨v3TwoOwnerInit, []⟩
    have hl_def : (v3ChallengeHist n).foldl (Line.step Table.v3 v3DemoBase) ⟨v3TwoOwnerInit, []⟩ = l := rfl
    rw [hl_def] at hst hend hreach hrec ⊢
    have hheld : l.held (.picked (.person 1) (10 + n)) = none := by
      unfold Line.held
      cases hf : l.record.find? (fun j => j.act.id == .picked (.person 1) (10 + n) && j.act.idOk) with
      | none => rfl
      | some j =>
        have hm := List.mem_of_find?_eq_some hf
        have hpred := List.find?_some hf
        simp only [Bool.and_eq_true, beq_iff_eq] at hpred
        have hmem_id : .picked (.person 1) (10 + n) ∈ l.record.map (·.act.id) :=
          hpred.1 ▸ List.mem_map_of_mem hm
        rcases hrec _ hmem_id with ⟨k, hkn, h⟩
        simp [ActId.picked.injEq] at h; omega
    have hnot_con : (l.state.started.map (·.id)).contains (100 + n) = false := by
      cases hc : (l.state.started.map (·.id)).contains (100 + n) with
      | false => rfl
      | true =>
        have hm := List.contains_iff_mem.mp hc
        rw [hst, List.map_append, List.mem_append] at hm
        rcases hm with h1 | h2
        · have hids : v3TwoOwnerInit.started.map (·.id) = [1, 2, 3, 4] := rfl
          rw [hids] at h1
          unfold Machine.Id at h1
          simp only [List.mem_cons, List.not_mem_nil, or_false] at h1
          rcases h1 with h | h | h | h <;> omega
        · rcases List.mem_map.mp h2 with ⟨it, hit, hid_eq⟩
          rcases List.mem_map.mp hit with ⟨k, hk, rfl⟩
          have hkn : k < n := List.mem_range.mp hk
          change 100 + k = 100 + n at hid_eq; omega
    have hfind1 : find l.state.started 1 =
        some { id := 1, kind := .ownership, holder := .person 1,
               payload := .body .none, place := .fixed } := by
      rw [hst, find_append]
      have : find v3TwoOwnerInit.started 1 =
          some { id := 1, kind := .ownership, holder := .person 1,
                 payload := .body .none, place := .fixed } := rfl
      rw [this]
    have hstands1 : stands l.state.started l.state.ended 1 = true := by
      unfold stands; rw [hfind1]; dsimp only
      cases hlen : l.state.started.length + 1 with
      | zero => omega
      | succ f => unfold chainLive; rw [hfind1, hend]; rfl
    have hos : ownerState l.state.started =
        some (3, { seats := [⟨1, 1, 1⟩, ⟨2, 2, 1⟩], T := 2, timer := some 10, signatures := false }) := by
      unfold ownerState
      have hnil : ((List.range n).map challengeItem).filter (fun it => it.kind == .ownerState) = [] := by
        rw [List.filter_eq_nil_iff]
        intro r hr
        rcases List.mem_map.mp hr with ⟨k, _, rfl⟩
        simp [challengeItem]
      rw [hst, List.filter_append, hnil, List.append_nil]
      rfl
    have hopen : openFor Table.v3 l.state = .open := by
      unfold openFor openOf unmade
      have hfl : l.state.started.find? (fun it => it.kind == .lane) =
          some { id := 4, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := by
        rw [hst, List.find?_append]
        have : v3TwoOwnerInit.started.find? (fun it => it.kind == .lane) =
            some { id := 4, kind := .lane, holder := .system, payload := .body .none, place := .fixed } := rfl
        rw [this]; rfl
      have hnu : (l.state.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by
        rw [hst, List.any_append]
        have : (v3TwoOwnerInit.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := rfl
        rw [this]; rfl
      rw [hnu, hfl, hend]; simp [Table.v3]
    have hinb : inBase Table.v3 l.state.started = false := by
      unfold inBase isBase; rw [hst, List.any_append]
      have : (v3TwoOwnerInit.started.any (fun it => it.kind == .lane)) = true := rfl
      rw [this]; simp
    have hjp : judgingPoint Table.v3 l.state (v3ChallengeAct n) = {} := by
      unfold judgingPoint; simp [Table.v3, v3ChallengeAct, hreach, Stamp.later]
    have hans : l.answer Table.v3 v3DemoBase (v3ChallengeAct n) = .judged .taken := by
      have hv1 : Table.v3.idsOnce = true := rfl
      have hv2 : Table.v3.causes = true := rfl
      have hidok : (v3ChallengeAct n).idOk = true := rfl
      have hcause : l.causeOk (v3ChallengeAct n) = true := rfl
      have hheld' : l.held (v3ChallengeAct n).id = none := hheld
      unfold Line.answer
      rw [hv1, hv2, hidok, hheld', hcause]
      simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      congr 1
      unfold judge
      dsimp only
      rw [hjp]
      have hlive : liveWith Table.v3.staleInLive (v3ChallengeAct n) l.state.started l.state.ended = true := by
        unfold liveWith namesOk
        dsimp only [v3ChallengeAct]
        simp only [List.all_cons, List.all_nil, List.map, Bool.and_true]
        rw [hnot_con, hstands1]
        rfl
      have hbacked : Backed (v3ChallengeAct n) l.state.started l.state.ended {}
          (BaseRecord.at v3DemoBase 0).toSignIns Table.v3 = true := by
        unfold Backed placed mustSign caused startBacked ownsNow stood payloadOk unmade isBase
        have hfl_any : (l.state.started.any (fun it => it.kind == .lane)) = true := by
          rw [hst, List.any_append]
          have : (v3TwoOwnerInit.started.any (fun it => it.kind == .lane)) = true := rfl
          rw [this]; rfl
        have hnu : (l.state.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := by
          rw [hst, List.any_append]
          have : (v3TwoOwnerInit.started.any (fun it => it.kind == .lane || it.kind == .ownerState)) = true := rfl
          rw [this]; rfl
        simp [Table.v3, Table.entry, Sits.admits, Party.isReaction, v3ChallengeAct,
          hinb, hfind1, hos, hfl_any, hnu,
          v3DemoBase, BaseRecord.at, List.getD, Policy.toSignIns, makes]
      have href : refuser (v3ChallengeAct n) (viewOf Table.v3 l.state (v3ChallengeAct n))
          (openFor Table.v3 l.state) (BaseRecord.at v3DemoBase 0)
          (levelAt Table.v3 l.state {} (v3ChallengeAct n)) Table.v3.code = none := by
        rw [hopen]
        unfold refuser levelAt Act.level restsOnSilence bySilence startsState
        simp [Table.v3, Table.entry, v3ChallengeAct, hos, oncePerSlot, statesOf, maxOf]
      have hsi0 : (if Table.v3.signInAtJudging then ({} : Stamp).base else (v3ChallengeAct n).stamp.base) = 0 := rfl
      have hnow0 : ({} : Stamp).base = 0 := rfl
      rw [hlive, hsi0, hnow0, hbacked, href]
      rfl
    unfold Line.step
    rw [hans]
    dsimp only
    simp only [beq_self_eq_true, ↓reduceIte, hjp]
    refine ⟨?_, ?_, ?_, ?_⟩
    · unfold State.take
      dsimp only [v3ChallengeAct, List.map]
      rw [hst, List.range_succ, List.map_append, List.map_singleton, List.append_assoc]
      rfl
    · unfold State.take; simp [v3ChallengeAct, hend]
    · rw [reachedOf_take]; simp [v3ChallengeAct, hreach, Stamp.later]
    · intro aid haid
      dsimp only [v3ChallengeAct] at haid
      rw [List.map_append, List.map_singleton] at haid
      rcases List.mem_append.mp haid with hm0 | hnew
      · rcases hrec _ hm0 with ⟨k, hkn, hk⟩
        exact ⟨k, by omega, hk⟩
      · simp only [List.mem_singleton] at hnew
        exact ⟨n, Nat.lt_succ_self n, hnew⟩

/-- **`Θ(n)` Fold vs. `O(1)` Table-Store Separation on Challenges (`∀ n : Nat`).**
After `n` repeated `.challenge` acts against owner 2 under `Table.v3`,
`Core.openChallenges` holds `n` items (scanning `started` quadratically), whereas
`tableTimedOut` performs **1** point read (`LaneKey.challenge 2`) while returning
the exact same timeout verdict (`eval_tableTimedOut`). -/
theorem unbounded_challenges_fold_vs_table_v3 (n : Nat) (now : Stamp) :
    let l := Machine.run Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)
    let tb := (tableRun Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)).tables
    let bt := BaseTables.ofBaseRecord v3DemoBase
    (openChallenges Table.v3 2 l.state.started).length = n ∧
    ((tableTimedOut (some 10) now 2).reads (tableEnv tb bt true)).length = 1 ∧
    (tableTimedOut (some 10) now 2).eval (tableEnv tb bt true) =
      timedOut Table.v3 l.state.started (some 10) now 2 := by
  dsimp only
  let l := Machine.run Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)
  let tb := (tableRun Table.v3 v3DemoBase v3TwoOwnerInit (v3ChallengeHist n)).tables
  let bt := BaseTables.ofBaseRecord v3DemoBase
  have hmatch : MatchesFold Table.v3 l tb :=
    fusion_tables v3DemoBase (v3ChallengeHist n) wf_v3 v3TwoOwnerInit_wf
  rcases v3ChallengeHist_run_inv n with ⟨hst, _, _, _⟩
  have hopen_ch : openChallenges Table.v3 2 l.state.started = (List.range n).map challengeItem := by
    rw [hst]
    have hpre : ∀ xs, openChallenges Table.v3 2 (v3TwoOwnerInit.started ++ xs) =
        openChallenges Table.v3 2 xs := by
      intro xs
      change openChallenges Table.v3 2
        ({ id := 1, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed } ::
         { id := 2, kind := .ownership, holder := .person 2, payload := .body .none, place := .fixed } ::
         { id := 3, kind := .ownerState, holder := .system,
           payload := .body (.owners ⟨[⟨1, 1, 1⟩, ⟨2, 2, 1⟩], 2, some 10, false⟩),
           slot := some (0, 0), place := .fixed } ::
         { id := 4, kind := .lane, holder := .system, payload := .body .none, place := .fixed } :: xs) =
        openChallenges Table.v3 2 xs
      simp [openChallenges]
    have hmap : ∀ (ks : List Nat),
        openChallenges Table.v3 2 (ks.map challengeItem) = ks.map challengeItem := by
      intro ks
      induction ks with
      | nil => rfl
      | cons k tl iht =>
        simp only [List.map_cons, openChallenges]
        have hno_ans : ((tl.map challengeItem).any (answers Table.v3 2)) = false := by
          cases hc : (tl.map challengeItem).any (answers Table.v3 2) with
          | false => rfl
          | true =>
            rcases List.any_eq_true.mp hc with ⟨x, hx, hans⟩
            rcases List.mem_map.mp hx with ⟨j, _, rfl⟩
            simp [answers, challengeItem, Table.v3] at hans
        simp [challengeItem, hno_ans, iht]
    rw [hpre, hmap]
  refine ⟨by rw [hopen_ch, List.length_map, List.length_range], ?_, ?_⟩
  · unfold tableTimedOut
    rw [reads_bind_length]
    simp [Query.reads_read, Query.reads_pure]
  · exact eval_tableTimedOut (EnvMatches.of_tables true hmatch (ofBaseRecord_matches v3DemoBase)).lane_eq
      (some 10) now 2

end Fusion
