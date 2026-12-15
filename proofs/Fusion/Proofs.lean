import Fusion.Updates

/-!
# Fold-fusion theorems

For every history `h : List Act` (and every `Table` satisfying `tableWf`, which
includes both `Table.v3` and `Table.page` by `rfl`), the point-keyed table store
and `Machine/Core.lean`'s fold machine produce the exact same answers, verdicts,
and records, and every table holds what `foldLaneVal` / `BaseRecord` give:

- `tableJudge_eq_judge` and `tableAnswer_eq_answer`: single-query agreement;
- `take_preserves_stateWf`: every taken act preserves `StateWf`;
- `eval_laneStepQuery` and `step_fusion`: single-step agreement and invariant
  preservation (parameterized over both `clamped = true` for fixed-base runs and
  `clamped = false` when the act's base point already exists, reused directly in
  `Fusion.Replay`);
- `fusion_run`, `fusion_verdicts`, `fusion_replies`, `fusion_tables`: universal
  history fusion for a line against any `BaseRecord`;
- `fusion_runBase`: universal history fusion for the Base line and its
  incremental `BaseTables` changelog snapshots against `Machine.runBase`.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

/-! ## Helper lemmas on `PrefixChain`, `List`, and `Policy` projections -/

@[simp] private theorem eval_ite {α : Type} (env : (k : TableKey) → TableVal k)
    (c : Prop) [Decidable c] (q1 q2 : TQuery α) :
    (if c then q1 else q2).eval env = if c then q1.eval env else q2.eval env := by
  split <;> rfl

private theorem pure_bind_q {K : Type} {V : K → Type} {α β : Type}
    (x : α) (f : α → Query K V β) :
    (pure x >>= f) = f x := rfl

@[simp] private theorem eval_dite {α : Type} (env : (k : TableKey) → TableVal k)
    (c : Prop) [Decidable c] (q1 : c → TQuery α) (q2 : ¬c → TQuery α) :
    (if h : c then q1 h else q2 h).eval env =
      if h : c then (q1 h).eval env else (q2 h).eval env := by
  split <;> rfl

theorem PrefixChain.mem_props {started : List Item} (hc : PrefixChain started) :
    ∀ it ∈ started,
      ((it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent) → it.slot = none) ∧
      ((it.kind = .ownership ∨ it.kind = .given) → it.hangs = false) ∧
      ((it.kind = .given ∨ it.kind = .lent) → ∃ r, it.payload = .body (.right r)) := by
  induction hc with
  | nil => intro _ h; cases h
  | @snoc xs x _ _ _ _ hslot hhang hpay ih =>
    intro it hit
    rcases List.mem_append.mp hit with hxs | hx
    · exact ih it hxs
    · simp only [List.mem_singleton] at hx
      subst hx
      exact ⟨hslot, hhang, hpay⟩

private theorem isNone_map {α β : Type} (f : α → β) (o : Option α) :
    (o.map f).isNone = o.isNone := by
  cases o <;> rfl

private theorem getLast?_isNone_eq_isEmpty {α : Type} :
    ∀ (xs : List α), xs.getLast?.isNone = xs.isEmpty
  | [] => rfl
  | [_] => rfl
  | _ :: y :: ys => getLast?_isNone_eq_isEmpty (y :: ys)

private theorem find?_isNone_eq_not_any {α : Type} (p : α → Bool) :
    ∀ (xs : List α), (xs.find? p).isNone = !xs.any p
  | [] => rfl
  | x :: xs => by
    cases h : p x
    · simp [List.find?, h, find?_isNone_eq_not_any p xs]
    · simp [List.find?, h]

private theorem filter_isEmpty_eq_not_any {α : Type} (p : α → Bool) :
    ∀ (xs : List α), (xs.filter p).isEmpty = !xs.any p
  | [] => rfl
  | x :: xs => by
    cases h : p x
    · simp [List.filter, h, filter_isEmpty_eq_not_any p xs]
    · simp [List.filter, h]

private theorem map_isEmpty_eq {α β : Type} (f : α → β) :
    ∀ (xs : List α), (xs.map f).isEmpty = xs.isEmpty
  | [] => rfl
  | _ :: _ => rfl

private theorem keys_contains_eq (p k : Nat) :
    ∀ (ks : List (Nat × Nat)),
      ((ks.filter (fun x => x.1 == p)).map (·.2)).contains k = ks.contains (p, k)
  | [] => rfl
  | (q, v) :: rest => by
    by_cases hqp : q = p
    · subst hqp
      by_cases hvk : v = k
      · subst hvk; simp
      · have hne1 : (k == v) = false := beq_eq_false_iff_ne.mpr (Ne.symm hvk)
        have hne3 : ((q, k) == (q, v)) = false :=
          beq_eq_false_iff_ne.mpr (fun e => hvk (Prod.mk.inj e).2.symm)
        simp only [List.filter_cons, beq_self_eq_true, ↓reduceIte, List.map_cons,
          List.contains_cons, hne1, hne3, Bool.false_or]
        exact keys_contains_eq q k rest
    · have h1 : (q == p) = false := beq_eq_false_iff_ne.mpr hqp
      have h2 : ((p, k) == (q, v)) = false :=
        beq_eq_false_iff_ne.mpr (fun e => hqp (Prod.mk.inj e).1.symm)
      simp only [List.filter_cons, h1, Bool.false_eq_true, ↓reduceIte,
        List.contains_cons, h2, Bool.false_or]
      exact keys_contains_eq p k rest

private theorem makers_contains_eq (who : Party) (p : Nat) :
    ∀ (ms : List (Party × Nat)),
      ((ms.filter (fun m => m.2 == p)).map (·.1)).contains who = ms.contains (who, p)
  | [] => rfl
  | (w, q) :: rest => by
    by_cases hqp : q = p
    · subst hqp
      by_cases hww : w = who
      · subst hww; simp
      · have hne1 : (who == w) = false := beq_eq_false_iff_ne.mpr (Ne.symm hww)
        have hne3 : ((who, q) == (w, q)) = false :=
          beq_eq_false_iff_ne.mpr (fun e => hww (Prod.mk.inj e).1.symm)
        simp only [List.filter_cons, beq_self_eq_true, ↓reduceIte, List.map_cons,
          List.contains_cons, hne1, hne3, Bool.false_or]
        exact makers_contains_eq who q rest
    · have h1 : (q == p) = false := beq_eq_false_iff_ne.mpr hqp
      have h2 : ((who, p) == (w, q)) = false :=
        beq_eq_false_iff_ne.mpr (fun e => hqp (Prod.mk.inj e).2.symm)
      simp only [List.filter_cons, h1, Bool.false_eq_true, ↓reduceIte,
        List.contains_cons, h2, Bool.false_or]
      exact makers_contains_eq who p rest

/-- `makers` holds triples since run 3 (law 55: the id of the right in the base). -/
private theorem makers3_contains_eq (who : Party) (p : Nat) (ms : List (Machine.Id × Party × Nat)) :
    ((ms.filter (fun m => m.2.2 == p)).map (·.2.1)).contains who =
      (ms.map (·.2)).contains (who, p) := by
  rw [← makers_contains_eq who p (ms.map (·.2)), List.filter_map, List.map_map]
  rfl

private theorem all_eq_of_ball {α : Type} {f g : α → Bool} {xs : List α}
    (h : ∀ x ∈ xs, f x = g x) : xs.all f = xs.all g := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    simp [List.all_cons, h x (List.Mem.head _), ih (fun y hy => h y (List.Mem.tail _ hy))]

private theorem any_eq_of_ball {α : Type} {f g : α → Bool} {xs : List α}
    (h : ∀ x ∈ xs, f x = g x) : xs.any f = xs.any g := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    simp [List.any_cons, h x (List.Mem.head _), ih (fun y hy => h y (List.Mem.tail _ hy))]

private theorem map_eq_of_ball {α β : Type} {f g : α → β} {xs : List α}
    (h : ∀ x ∈ xs, f x = g x) : xs.map f = xs.map g := by
  induction xs with
  | nil => rfl
  | cons x tl ih =>
    simp [List.map_cons, h x (List.Mem.head _), ih (fun y hy => h y (List.Mem.tail _ hy))]

/-! ## Environment agreement and bottom-up query evaluation lemmas -/

/-- A row environment `env` agrees with `(l, base)` when every `LaneKey` matches
`foldLaneVal t l` and every `BaseKey` (all points if `clamped`, or points
`< base.length` if unclamped) matches `base.at`. -/
structure EnvMatches (t : Table) (base : BaseRecord) (l : Line)
    (env : (k : TableKey) → TableVal k) (clamped : Bool) : Prop where
  lane_eq : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k
  pol_eq : ∀ pt : Nat, (clamped = true ∨ pt < base.length) →
    env (.base (.policy pt)) = PolicyScalars.ofPolicy (base.at pt)
  per_eq : ∀ (pt p : Nat), (clamped = true ∨ pt < base.length) →
    env (.base (.person pt p)) = PersonStanding.ofPolicy (base.at pt) p

theorem EnvMatches.of_tables {t : Table} {base : BaseRecord} {l : Line}
    {tb : LaneTables} {bt : BaseTables} (clamped : Bool)
    (hm : MatchesFold t l tb) (hb : BaseMatches base bt) :
    EnvMatches t base l (tableEnv tb bt clamped) clamped :=
  ⟨hm, hb.get_policy clamped, hb.get_person clamped⟩

theorem eval_walkChainLive {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    ∀ (fuel : Nat) (curr : Id),
      (walkChainLive fuel curr).eval env = chainLive l.state.started l.state.ended fuel curr
  | 0, _ => rfl
  | fuel + 1, curr => by
    unfold walkChainLive chainLive
    simp only [Query.eval_bind_monad, readLane_eq, Query.eval_read,
      hlane (.item curr), foldLaneVal]
    cases find l.state.started curr with
    | none => rfl
    | some cit =>
      dsimp only
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
        Query.eval_read, hlane (.ended curr), foldLaneVal]
      cases l.state.ended.contains curr
      · cases cit.hangs
        · rfl
        · cases cit.src with
          | none => rfl
          | some j => exact eval_walkChainLive hlane fuel j
      · rfl

theorem eval_tableStands {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (i : Id) :
    (tableStands i).eval env = stands l.state.started l.state.ended i := by
  unfold tableStands stands
  simp only [Query.eval_bind_monad, readLane_eq, Query.eval_read, hlane (.item i), foldLaneVal]
  cases hf : find l.state.started i with
  | none => rfl
  | some it =>
    dsimp only
    by_cases hsl : it.slot.isSome = true
    · simp [hsl, hlane (.slotLatest it.kind it.place it.slot), foldLaneVal, isLatest]
    · simp only [hsl, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        Query.eval_read, hlane (.itemMeta i), foldLaneVal, foldItemMeta, hf]
      rcases hchain.rootHolder_isSome hf with ⟨r, hr⟩
      simp only [hr, Option.map, Option.getD]
      rw [eval_walkChainLive hlane, hchain.chainLive_at_depth]

theorem eval_tableRootHolder {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (i : Id) :
    (tableRootHolder i).eval env =
      rootHolder l.state.started (l.state.started.length + 1) i := by
  simp only [tableRootHolder, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane (.itemMeta i), foldLaneVal, foldItemMeta]
  have hp := hchain.chain_props i
  cases hf : find l.state.started i with
  | none =>
    rw [hf] at hp
    rw [hp.1 (l.state.started.length + 1)]
    rfl
  | some it =>
    rcases hchain.rootHolder_isSome hf with ⟨r, hr⟩
    simp [hr]

theorem eval_tableChainLength {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (i : Id) :
    (tableChainLength i).eval env = chainLength l.state.started i := by
  simp only [tableChainLength, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane (.itemMeta i), foldLaneVal, foldItemMeta]
  have hp := hchain.chain_props i
  cases hf : find l.state.started i with
  | none =>
    rw [hf] at hp
    unfold chainLength
    rw [hp.2.1 (l.state.started.length + 1)]
    rfl
  | some it =>
    rcases hchain.rootHolder_isSome hf with ⟨r, hr⟩
    simp [hr]

theorem eval_walkLenderAbove {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (who : Party) :
    ∀ (fuel : Nat) (curr : Id),
      (walkLenderAbove who fuel curr).eval env =
        (ancestors l.state.started true fuel curr).any (fun j =>
          (find l.state.started j).any (fun x => x.holder == who))
  | 0, _ => rfl
  | fuel + 1, curr => by
    unfold walkLenderAbove ancestors
    simp only [Query.eval_bind_monad, readLane_eq, Query.eval_read,
      hlane (.item curr), foldLaneVal]
    cases find l.state.started curr with
    | none => rfl
    | some it =>
      dsimp only
      cases it.hangs
      · rfl
      · simp only [Bool.not_true, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
        cases it.src with
        | none => rfl
        | some j =>
          simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
            Query.eval_read, hlane (.item j), foldLaneVal]
          dsimp only [List.any]
          cases (find l.state.started j).any (fun x => x.holder == who)
          · simpa using eval_walkLenderAbove hlane who fuel j
          · simp

theorem eval_tableLenderAbove {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (who : Party) (e : Id) :
    (tableLenderAbove who e).eval env =
      (ancestors l.state.started true (l.state.started.length + 1) e).any (fun j =>
        (find l.state.started j).any (fun x => x.holder == who)) := by
  simp only [tableLenderAbove, Query.eval_bind_monad, readLane_eq, Query.eval_read,
    hlane (.itemMeta e), foldLaneVal, foldItemMeta]
  rw [eval_walkLenderAbove hlane]
  have hp := hchain.chain_props e
  cases hf : find l.state.started e with
  | none =>
    rw [hf] at hp
    simp [hp.2.1 1, hp.2.1 (l.state.started.length + 1)]
  | some it =>
    rcases hchain.rootHolder_isSome hf with ⟨r, hr⟩
    simp only [hr, Option.map, Option.getD]
    rw [hchain.ancestors_at_depth]

theorem eval_tableStood {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tableStood a).eval env = stood a l.state.started := by
  simp only [tableStood, stood, Query.eval_bind_monad, Query.eval_pure_monad,
    eval_filterMapQuery, readLane_eq, Query.eval_read]
  have hfn : (fun x => env (.lane (.item x))) = find l.state.started := by
    funext x; exact hlane (.item x)
  rw [hfn]

theorem eval_tableActRoot {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (a : Act) :
    (tableActRoot a).eval env = actRoot a l.state.started := by
  unfold tableActRoot actRoot
  cases a.sender.who with
  | person _ => rfl
  | _ =>
    simp only [Query.eval_bind_monad, eval_tableStood hlane]
    cases (stood a l.state.started).head? with
    | none => rfl
    | some it =>
      dsimp only
      simp [eval_tableRootHolder hlane hchain]

private theorem stands_implies_not_ended {started : List Item} {ended : List Id}
    {it : Item} (hf : find started it.id = some it) (hslot : it.slot = none)
    (hst : stands started ended it.id = true) :
    (!ended.contains it.id) = true := by
  unfold stands at hst
  rw [hf] at hst
  dsimp only at hst
  rw [hslot] at hst
  simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, chainLive, hf,
    Bool.and_eq_true] at hst
  exact hst.1

theorem eval_tableMaySee {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (who : Party) (pl : Place) :
    (tableMaySee who pl).eval env = maySee l.state who pl := by
  cases pl with
  | fixed | policy | person _ =>
    simp only [tableMaySee, Query.eval_pure_monad, maySee, rightOn, Option.any]
    symm; rw [List.any_eq_false]; intro _ _; simp
  | part p =>
    simp only [tableMaySee, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
      eval_anyQuery, readLane_eq, Query.eval_read, hlane (.partyOwners who),
      hlane (.rightsByHolderPart who p), foldLaneVal]
    apply Bool.eq_iff_iff.mpr
    constructor
    · intro h
      by_cases hown :
          ((l.state.started.filter (fun r =>
            r.kind == .ownership && r.holder == who && !l.state.ended.contains r.id)).map
            (·.id)).any (fun oid => (tableStands oid).eval env) = true
      · rcases List.any_eq_true.mp hown with ⟨oid, hoid_mem, hst⟩
        rw [eval_tableStands hlane hchain] at hst
        rcases List.mem_map.mp hoid_mem with ⟨it, hit_f, rfl⟩
        rcases List.mem_filter.mp hit_f with ⟨hit_mem, hpred⟩
        simp only [Bool.and_eq_true, beq_iff_eq] at hpred
        rw [maySee, List.any_eq_true]
        exact ⟨it, hit_mem, by simp [hpred.1.2, rightOn, hpred.1.1, hst]⟩
      · simp only [hown, Bool.false_eq_true, ↓reduceIte] at h
        rcases List.any_eq_true.mp h with ⟨rid, hrid_mem, hrid_ok⟩
        rcases List.mem_map.mp hrid_mem with ⟨it, hit_f, rfl⟩
        rcases List.mem_filter.mp hit_f with ⟨hit_mem, hpred⟩
        have hfind : find l.state.started it.id = some it :=
          find_of_mem_nodup hchain.nodup hit_mem
        rw [hlane (.item it.id), foldLaneVal, hfind] at hrid_ok
        dsimp only at hrid_ok
        by_cases hsee : (rightOn it (.part p)).any (·.see) = true
        · simp only [hsee, ↓reduceIte, eval_tableStands hlane hchain] at hrid_ok
          simp only [Bool.and_eq_true, beq_iff_eq] at hpred
          rw [maySee, List.any_eq_true]
          exact ⟨it, hit_mem, by simp [hpred.1.1.2, hsee, hrid_ok]⟩
        · simp [hsee] at hrid_ok
    · intro h
      rw [maySee, List.any_eq_true] at h
      rcases h with ⟨it, hit_mem, hpred⟩
      simp only [Bool.and_eq_true, beq_iff_eq] at hpred
      rcases hpred with ⟨⟨hhold, hsee⟩, hst⟩
      have hfind : find l.state.started it.id = some it :=
        find_of_mem_nodup hchain.nodup hit_mem
      have hprops := hchain.mem_props it hit_mem
      by_cases hko : it.kind = .ownership
      · have hslot : it.slot = none := hprops.1 (Or.inl hko)
        have hne_end : (!l.state.ended.contains it.id) = true :=
          stands_implies_not_ended hfind hslot hst
        have hnot_mem : it.id ∉ l.state.ended := by simpa using hne_end
        have hown :
            ((l.state.started.filter (fun r =>
              r.kind == .ownership && r.holder == who && !l.state.ended.contains r.id)).map
              (·.id)).any (fun oid => (tableStands oid).eval env) = true := by
          rw [List.any_eq_true]
          refine ⟨it.id, List.mem_map.mpr ⟨it, List.mem_filter.mpr ⟨hit_mem, ?_⟩, rfl⟩, ?_⟩
          · simp [hko, hhold, hnot_mem]
          · rw [eval_tableStands hlane hchain]; exact hst
        simp only [hown, ↓reduceIte]
      · have hsee' := hsee
        unfold rightOn at hsee
        simp only [beq_eq_false_iff_ne.mpr hko, Bool.false_eq_true, ↓reduceIte] at hsee
        by_cases hgl : (it.kind == .given || it.kind == .lent) = true
        · simp only [hgl, ↓reduceIte] at hsee
          have hgl_or : it.kind = .given ∨ it.kind = .lent := by
            simpa [Bool.or_eq_true, beq_iff_eq] using hgl
          have hslot : it.slot = none := hprops.1 (Or.inr hgl_or)
          have hne_end : (!l.state.ended.contains it.id) = true :=
            stands_implies_not_ended hfind hslot hst
          have hnot_mem : it.id ∉ l.state.ended := by simpa using hne_end
          have hpart : isPartRight it p = true := by
            unfold isPartRight
            cases hp : it.payload with
            | names _ _ => simp [hp] at hsee
            | body b =>
              cases b with
              | right rt =>
                simp only [hp] at hsee ⊢
                by_cases hrt : (rt.part == p) = true
                · exact hrt
                · simp [hrt] at hsee
              | _ => simp [hp] at hsee
          by_cases hown :
              ((l.state.started.filter (fun r =>
                r.kind == .ownership && r.holder == who && !l.state.ended.contains r.id)).map
                (·.id)).any (fun oid => (tableStands oid).eval env) = true
          · simp only [hown, ↓reduceIte]
          · simp only [hown, Bool.false_eq_true, ↓reduceIte, List.any_eq_true]
            refine ⟨it.id, List.mem_map.mpr ⟨it, List.mem_filter.mpr ⟨hit_mem, ?_⟩, rfl⟩, ?_⟩
            · simp [hgl, hhold, hpart, hnot_mem]
            · rw [hlane (.item it.id), foldLaneVal, hfind]
              dsimp only
              simp [hsee', eval_tableStands hlane hchain, hst]
        · simp [hgl] at hsee

theorem eval_tableOwnerState {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    tableOwnerState.eval env = ownerState l.state.started := by
  simp only [tableOwnerState, ownerState, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane .ownerState, foldLaneVal]
  cases (l.state.started.filter (fun r => r.kind == .ownerState)).getLast? with
  | none => rfl
  | some it => cases it.payload with
    | names _ _ => rfl
    | body b => cases b <;> rfl

theorem eval_tableIsBase {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    tableIsBase.eval env = isBase l.state.started := by
  simp only [tableIsBase, isBase, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane .firstLane, foldLaneVal, isNone_map,
    find?_isNone_eq_not_any]

theorem eval_tableUnmade {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    tableUnmade.eval env = unmade l.state.started := by
  simp only [tableUnmade, unmade, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane .firstLane, hlane .ownerState, foldLaneVal,
    isNone_map, find?_isNone_eq_not_any, getLast?_isNone_eq_isEmpty,
    filter_isEmpty_eq_not_any]
  clear hlane
  induction l.state.started with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.any_cons, Bool.not_or]
    rw [← ih]
    cases (x.kind == .lane) <;> cases (x.kind == .ownerState) <;> simp

theorem eval_tableInBase {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    (tableInBase t).eval env = inBase t l.state.started := by
  simp only [tableInBase, inBase, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
    eval_tableIsBase hlane, eval_tableUnmade hlane]
  cases isBase l.state.started <;> cases t.lanesAreMade <;> cases unmade l.state.started <;> rfl

private theorem eval_openOf_aux {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    (do
      let fl? ← readLane .firstLane
      match fl? with
      | none => pure Open.base
      | some lid =>
        let cl ← readLane (.ended lid)
        pure (if cl then Open.closed else Open.open)).eval env = openOf l.state := by
  simp only [openOf, Query.eval_bind_monad, readLane_eq,
    Query.eval_read, hlane .firstLane, foldLaneVal]
  cases hf : l.state.started.find? (fun r => r.kind == .lane) with
  | none => rfl
  | some it =>
    dsimp only
    simp [hlane (.ended it.id), foldLaneVal]

theorem eval_tableOpenFor {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) :
    (tableOpenFor t).eval env = openFor t l.state := by
  unfold tableOpenFor openFor
  cases hlm : t.lanesAreMade
  · simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte]
    exact eval_openOf_aux hlane
  · simp only [Bool.true_and, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad,
      eval_ite, eval_tableUnmade hlane]
    cases unmade l.state.started
    · exact eval_openOf_aux hlane
    · rfl

private theorem filter_row_place_slot (started : List Item) (pl : Place)
    (sl : Option (Nat × Nat)) :
    (started.filter (fun it => it.kind == .row && it.place == pl)).filter
      (fun r => r.slot == sl) = slotItems started .row pl sl := by
  unfold slotItems
  rw [List.filter_filter]
  apply List.filter_congr
  intro x _
  cases (x.kind == .row) <;> cases (x.place == pl) <;> cases (x.slot == sl) <;> rfl

theorem eval_tableStaleUnder {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (m : Stale) (pl : Place) (st : Start) (x : Id) :
    (tableStaleUnder m pl st x).eval env =
      staleUnder m (l.state.started.filter (fun it => it.kind == .row && it.place == pl)) st x := by
  unfold tableStaleUnder staleUnder
  dsimp only
  rw [filter_row_place_slot]
  cases m with
  | latest =>
    simp [hlane (.slotLatest .row pl st.slot), foldLaneVal]
  | notReplaced =>
    simp [hlane (.rowReplaced pl st.slot x), foldLaneVal]
  | allLive =>
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq,
      Query.eval_read, hlane (.cellLive pl st.slot), foldLaneVal, bne]
    rw [cellLive_eq_single_iff]
  | never => rfl

theorem eval_tableNamesOk {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (m : Stale) (pl : Place) (st : Start) :
    (tableNamesOk m pl st).eval env = namesOk m l.state.started pl st := by
  unfold tableNamesOk namesOk
  cases st.replaces with
  | none => rfl
  | some x =>
    simp only [Query.eval_bind_monad, readLane_eq, Query.eval_read,
      hlane (.item x), foldLaneVal]
    cases hf : find l.state.started x with
    | none => rfl
    | some it =>
      dsimp only
      by_cases hok :
          (it.kind == st.kind && it.place == pl && it.slot == st.slot && it.slot.isSome) = true
      · simp only [hok, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
          eval_ite, Query.eval_map_monad]
        have hxeq : it.id = x := find_id_eq hf
        simp only [Bool.and_eq_true, beq_iff_eq] at hok
        rcases hok with ⟨⟨⟨hkind, hplace⟩, hslot⟩, _⟩
        by_cases hrow : (st.kind == .row) = true
        · simp only [hrow, ↓reduceIte, eval_tableStaleUnder hlane]
          simp only [beq_iff_eq] at hrow
          unfold staleUnder
          dsimp only
          rw [filter_row_place_slot]
          cases m with
          | latest =>
            unfold isLatest
            rw [hkind, hrow, hplace, hslot, hxeq]
            simp [bne]
          | notReplaced => rfl
          | allLive => simp [bne]
          | never => rfl
        · simp [hrow, hlane (.slotLatest it.kind it.place it.slot), foldLaneVal, isLatest]
      · simp [hok]

theorem eval_tableLiveWith {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (m : Stale) (a : Act) :
    (tableLiveWith m a).eval env = liveWith m a l.state.started l.state.ended := by
  unfold tableLiveWith liveWith
  have h1 : (allQuery (fun st => Option.isNone <$> readLane (.item st.id)) a.starts).eval env =
      a.starts.all (fun st => !(l.state.started.map (·.id)).contains st.id) := by
    rw [eval_allQuery]
    apply all_eq_of_ball
    intro st _
    simp only [Query.eval_map_monad, readLane_eq, Query.eval_read,
      hlane (.item st.id), foldLaneVal]
    cases hf : find l.state.started st.id with
    | none =>
      have hn : st.id ∉ l.state.started.map (·.id) := find_eq_none_iff_not_mem_ids.mp hf
      cases hc : (l.state.started.map (·.id)).contains st.id with
      | false => rfl
      | true => exact absurd (List.contains_iff_mem.mp hc) hn
    | some it =>
      have hm : st.id ∈ l.state.started.map (·.id) := by
        rw [← find_isSome_iff_mem_ids, hf]; rfl
      have hc : (l.state.started.map (·.id)).contains st.id = true :=
        List.contains_iff_mem.mpr hm
      rw [hc]; rfl
  have h2 : (allQuery (fun e => do
        let it? ← readLane (.item e)
        if it?.isNone then pure false
        else (!·) <$> readLane (.ended e)) a.ends).eval env =
      a.ends.all (fun e => (l.state.started.map (·.id)).contains e && !l.state.ended.contains e) := by
    rw [eval_allQuery]
    apply all_eq_of_ball
    intro e _
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, Query.eval_map_monad, eval_ite,
      readLane_eq, Query.eval_read, hlane (.item e), hlane (.ended e), foldLaneVal]
    cases hf : find l.state.started e with
    | none =>
      have hn : e ∉ l.state.started.map (·.id) := find_eq_none_iff_not_mem_ids.mp hf
      cases hc : (l.state.started.map (·.id)).contains e with
      | false => rfl
      | true => exact absurd (List.contains_iff_mem.mp hc) hn
    | some it =>
      have hm : e ∈ l.state.started.map (·.id) := by
        rw [← find_isSome_iff_mem_ids, hf]; rfl
      have hc : (l.state.started.map (·.id)).contains e = true :=
        List.contains_iff_mem.mpr hm
      rw [hc]; rfl
  have h3 : (allQuery (fun i => do
        let ok ← tableStands i
        let it? ← readLane (.item i)
        pure (ok && !it?.any (·.kind == .row))) a.standsOn).eval env =
      a.standsOn.all (fun i => ([] : List Id).contains i ||
        (stands l.state.started l.state.ended i &&
          !(find l.state.started i).any (·.kind == .row))) := by
    rw [eval_allQuery]
    exact all_eq_of_ball (fun x _ => by
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq, Query.eval_read,
        hlane (.item x), foldLaneVal, eval_tableStands hlane hchain x]
      rfl)
  have h4 : (allQuery (tableNamesOk m a.place) a.starts).eval env =
      a.starts.all (namesOk m l.state.started a.place) := by
    rw [eval_allQuery]
    exact all_eq_of_ball (fun x _ => eval_tableNamesOk hlane m a.place x)
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, h1, h2, h3, h4]
  cases a.starts.all (fun st => !(l.state.started.map (·.id)).contains st.id) <;>
    cases distinct (a.starts.map (·.id)) <;>
    cases a.ends.all (fun e => (l.state.started.map (·.id)).contains e && !l.state.ended.contains e) <;>
    cases a.standsOn.all (fun i => ([] : List Id).contains i ||
        (stands l.state.started l.state.ended i &&
          !(find l.state.started i).any (·.kind == .row))) <;> simp

theorem eval_tablePlaced {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tablePlaced t a).eval env = placed t a l.state.started := by
  unfold tablePlaced placed
  have hs : (allQuery (fun st => do
      let lentHere ← if st.hangs then
          anyQuery (fun j => do
            let x? ← readLane (.item j)
            pure (x?.any (·.place == a.place))) st.src.toList
        else pure false
      pure <| ((t.entry st.kind).sits.admits a.place || lentHere) &&
        ((t.entry st.kind).sits != .person ||
          a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who)))
      a.starts).eval env =
    a.starts.all (fun st =>
      ((t.entry st.kind).sits.admits a.place ||
          (st.hangs && st.src.any (fun j => (find l.state.started j).any (·.place == a.place)))) &&
        ((t.entry st.kind).sits != .person ||
          a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who))) := by
    rw [eval_allQuery]
    apply all_eq_of_ball
    intro st _
    cases hh : st.hangs <;> cases hs : st.src <;>
      simp [hh, hs, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_anyQuery,
        readLane_eq, Query.eval_read, hlane (.item _), foldLaneVal]
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, hs]
  simp only [eval_allQuery, readLane_eq, Query.eval_read, Query.eval_bind_monad,
    Query.eval_pure_monad]
  have hfn : a.ends.all (fun e => (env (.lane (.item e))).any (fun it =>
        (t.entry it.kind).sits == .anywhere || it.place == a.place)) =
      a.ends.all (fun e => (find l.state.started e).any (fun it =>
        (t.entry it.kind).sits == .anywhere || it.place == a.place)) :=
    all_eq_of_ball (fun e _ => by rw [hlane (.item e)]; rfl)
  rw [hfn]
  cases a.starts.all (fun st =>
      ((t.entry st.kind).sits.admits a.place ||
          (st.hangs && st.src.any (fun j => (find l.state.started j).any (·.place == a.place)))) &&
        ((t.entry st.kind).sits != .person ||
          a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who))) <;> simp

theorem eval_tableSigned {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (henv : EnvMatches t base l env clamped) (a : Act) (siPt : Nat)
    (hpt : clamped = true ∨ siPt < base.length) :
    (tableSigned a siPt).eval env = signed a (base.at siPt).toSignIns := by
  unfold tableSigned signed
  cases a.sender.who with
  | person p =>
    cases a.sender.key with
    | none => rfl
    | some k =>
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, readBase_eq,
        Query.eval_read, henv.per_eq siPt p hpt, PersonStanding.ofPolicy]
      exact keys_contains_eq p k (base.at siPt).keys
  | _ => rfl

theorem eval_tableTimedOut {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (timer : Option Nat) (now : Stamp) (p : Nat) :
    (tableTimedOut timer now p).eval env = timedOut t l.state.started timer now p := by
  unfold tableTimedOut timedOut
  cases timer with
  | none => rfl
  | some set =>
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq,
      Query.eval_read, hlane (.challenge p), foldLaneVal]
    exact minChallengeTime_any_le t p l.state.started set now.time

theorem eval_tableBySilence {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (a : Act) (now : Stamp) (os : OwnerState) (voters : List Id) :
    (tableBySilence a now os voters).eval env = bySilence t a l.state.started now os voters := by
  unfold tableBySilence bySilence
  cases startsState a with
  | none => rfl
  | some os' =>
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_allQuery, eval_anyQuery]
    have hseats : a.ends.all (fun o =>
          os.seats.any (fun s =>
            if s.id == o then (tableTimedOut os.timer now s.person).eval env else false)) =
        a.ends.all (fun o =>
          os.seats.any (fun s => s.id == o && timedOut t l.state.started os.timer now s.person)) := by
      apply all_eq_of_ball
      intro o _
      apply any_eq_of_ball
      intro s _
      rw [eval_tableTimedOut hlane]
      cases (s.id == o) <;> rfl
    rw [hseats]
    cases (!a.ends.isEmpty && (a.starts.length == 1)) <;>
      cases a.ends.all (fun o =>
        os.seats.any (fun s => s.id == o && timedOut t l.state.started os.timer now s.person)) <;>
      simp

theorem eval_tableTBacked {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (a : Act) (now : Stamp) :
    (tableTBacked t a now).eval env = tBacked t a l.state.started now := by
  unfold tableTBacked tBacked
  simp only [Query.eval_bind_monad, eval_tableOwnerState hlane]
  cases ownerState l.state.started with
  | none => rfl
  | some pair =>
    rcases pair with ⟨sid, os⟩
    dsimp only
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_filterMapQuery,
      readLane_eq, Query.eval_read]
    have hfn : (fun x => env (.lane (.item x))) = find l.state.started := by
      funext x; exact hlane (.item x)
    rw [hfn, eval_tableBySilence hlane]
    cases ((a.standsOn.contains sid || !(t.tActsOnState || (startsState a).isSome)) &&
      a.starts.all (fun st => (bodyOf st).isSome) &&
      ((a.standsOn.filterMap (find l.state.started)).filter (fun it => it.kind == .voice)).all
        (fun v =>
          (match v.payload with
           | .names c' under =>
             c' == contentOf a &&
               (if t.voiceKeepsState then !t.voiceDiesWithState || under == some sid
                else under == (if a.standsOn.contains sid then some sid else none))
           | _ => false) &&
          v.src.any (fun o => os.seats.any (fun s => s.id == o)))) <;>
      cases os.family.wins
        (((a.standsOn.filterMap (find l.state.started)).filter
          (fun it => it.kind == .voice)).filterMap (·.src)) <;> simp

theorem eval_tableSeatsAccount {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (a : Act) (os : OwnerState) :
    (tableSeatsAccount a os).eval env = seatsAccount a l.state.started l.state.ended os := by
  simp [tableSeatsAccount, seatsAccount, hlane .liveOwnerships, foldLaneVal]

theorem eval_tableVoiceSigned {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (c : Content) :
    (tableVoiceSigned t c).eval env = voiceSigned t l.state.started c := by
  unfold tableVoiceSigned voiceSigned
  have hfn : c.ends.any (fun e => (env (.lane (.item e))).any (fun it => it.kind == .lane)) =
      c.ends.any (fun e => (find l.state.started e).any (fun it => it.kind == .lane)) :=
    any_eq_of_ball (fun e _ => by rw [hlane (.item e)]; rfl)
  simp only [Query.eval_bind_monad, eval_tableIsBase hlane]
  cases isBase l.state.started
  · simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_or,
      pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_anyQuery,
      eval_tableOwnerState hlane, readLane_eq, Query.eval_read]
    rw [hfn]
    cases (ownerState l.state.started).any (fun x => x.2.signatures) <;>
      cases t.tActsOnState <;>
      cases c.starts.any (fun st => st.kind == .ownerState) <;> simp
  · simp only [↓reduceIte, Bool.not_true, Bool.false_eq_true, Bool.true_or, Bool.true_and,
      pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_anyQuery,
      readLane_eq, Query.eval_read]
    rw [hfn]
    cases t.tActsOnState <;>
      cases c.starts.any (fun st => st.kind == .ownerState) <;> simp

theorem eval_tableMakes {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tableMakes t a).eval env = makes t a l.state.started := by
  unfold tableMakes makes
  cases t.lanesAreMade <;> simp [eval_tableUnmade hlane]

theorem eval_tableMustSign {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tableMustSign t a).eval env = mustSign t a l.state.started := by
  unfold tableMustSign mustSign
  by_cases hpre : (t.signFixed && a.place == .fixed && a.sender.who != .system) = true
  · simp only [hpre, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
      Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_tableUnmade hlane,
      eval_tableIsBase hlane, eval_tableOwnerState hlane]
    cases unmade l.state.started <;> cases isBase l.state.started <;> simp
  · simp [hpre]

theorem eval_tableCaused (t : Table) (a : Act) (started : List Item) :
    tableCaused t a (stood a started) = caused t a started := by
  unfold tableCaused caused released
  cases a.cause with
  | none => rfl
  | some c =>
    cases c.place <;> rfl

theorem eval_tablePayloadOk {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (henv : EnvMatches t base l env clamped) (a : Act) (siPt : Nat)
    (hpt : clamped = true ∨ siPt < base.length) (st : Start) :
    (tablePayloadOk t a siPt st).eval env =
      payloadOk t a l.state.started l.state.ended (base.at siPt).toSignIns st := by
  unfold tablePayloadOk payloadOk
  cases st.kind <;> cases st.payload <;> (dsimp only; try rfl)
  all_goals
    try (rename_i b; cases b <;> (dsimp only; try rfl))
  · -- ownerState
    exact eval_tableSeatsAccount henv.lane_eq a _
  · -- voice
    by_cases hh : st.holder = a.sender.who
    · have hbeq : (st.holder == a.sender.who) = true := beq_iff_eq.mpr hh
      have hbne : (st.holder != a.sender.who) = false := by simp [bne, hbeq]
      rw [hbne, hbeq]
      simp only [Bool.false_eq_true, ↓reduceIte, Bool.true_and]
      cases st.src with
      | none => simp [pure_bind_q]
      | some sid =>
        dsimp only [Option.bind]
        simp only [pure_bind_q, Query.eval_bind_monad, readLane_eq, Query.eval_read,
          henv.lane_eq (.item sid), foldLaneVal, eval_ite]
        by_cases hsrc : ((find l.state.started sid).any (fun it =>
            it.kind == .ownership && it.holder == a.sender.who &&
              a.standsOn.contains it.id)) = true
        · simp only [hsrc, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
          cases t.voiceKeepsState
          · simp only [Bool.not_false, ↓reduceIte, Bool.true_or, Bool.true_and,
              eval_tableVoiceSigned henv.lane_eq]
            cases voiceSigned t l.state.started _
            · simp
            · simp [eval_tableSigned henv a siPt hpt]
          · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.false_or,
              eval_tableOwnerState henv.lane_eq]
            cases (_ == (ownerState l.state.started).map (·.1))
            · simp
            · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
                eval_tableVoiceSigned henv.lane_eq]
              cases voiceSigned t l.state.started _
              · simp
              · simp [eval_tableSigned henv a siPt hpt]
        · cases hf : find l.state.started sid with
          | none => simp
          | some x =>
            rw [hf] at hsrc
            dsimp only [Option.any] at hsrc
            have hx : (x.kind == .ownership && x.holder == a.sender.who &&
                a.standsOn.contains x.id) = false := Bool.eq_false_iff.mpr hsrc
            change (if (!(x.kind == .ownership && x.holder == a.sender.who &&
                a.standsOn.contains x.id)) = true then _ else _) =
              ((x.kind == .ownership && x.holder == a.sender.who &&
                a.standsOn.contains x.id) && _ && _)
            rw [hx]
            simp
    · have hbeq : (st.holder == a.sender.who) = false := beq_eq_false_iff_ne.mpr hh
      have hbne : (st.holder != a.sender.who) = true := by simp [bne, hbeq]
      simp [hbeq, hbne]
  · -- challenge
    rename_i p
    by_cases hp : a.sender.who = .person p
    · simp [hp]
    · have hne : (a.sender.who != .person p) = true := bne_iff_ne.mpr hp
      simp [hp, hne, eval_tableOwnerState henv.lane_eq]

private def lastsOkOf (e : Entry) (st : Start) : Bool :=
  match e.lasts with
  | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
  | .untilReplaced => !st.hangs && st.slot.isSome
  | _ => !st.hangs && st.slot.isNone

theorem eval_tableStartBacked {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (henv : EnvMatches t base l env clamped)
    (hchain : PrefixChain l.state.started)
    (a : Act) (now : Stamp) (siPt : Nat)
    (hpt : clamped = true ∨ siPt < base.length) (st : Start) :
    (tableStartBacked t a now siPt (stood a l.state.started) st).eval env =
      startBacked t a l.state.started l.state.ended now (base.at siPt).toSignIns st := by
  unfold tableStartBacked startBacked
  simp only [Query.eval_bind_monad, eval_tableMakes henv.lane_eq]
  try dsimp only
  have hbase_step : ∀ (cont : Bool → TQuery Bool),
      Query.eval env (if (!(t.entry st.kind).baseOnly) = true then pure true >>= cont
                      else tableInBase t >>= cont) =
      Query.eval env (cont (!(t.entry st.kind).baseOnly || inBase t l.state.started)) := by
    intro cont
    cases (t.entry st.kind).baseOnly
    · simp
    · simp [eval_tableInBase henv.lane_eq]
  rw [hbase_step]
  try dsimp only
  by_cases hb1 : (!(t.entry st.kind).baseOnly || inBase t l.state.started) = true
  · simp only [hb1, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
    rw [eval_ite]
    rw [show (!_) = !lastsOkOf (t.entry st.kind) st by
      unfold lastsOkOf; cases (t.entry st.kind).lasts <;> rfl]
    by_cases hb2 : lastsOkOf (t.entry st.kind) st = true
    · simp only [hb2, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
      have hdrop : ∀ {x nam pay starter : Bool}, x = true →
          (((x && nam) && pay) && starter) = ((nam && pay) && starter) := by
        intro _ _ _ _ hx; simp [hx]
      rw [hdrop (by
        have hb2' : lastsOkOf (t.entry st.kind) st = true := hb2
        revert hb2'
        unfold lastsOkOf
        cases (t.entry st.kind).lasts <;> exact id)]
      have hfalse : ∀ {b : Bool}, (!b) = true → b = false := by
        intro b h; cases b <;> simp_all
      have hnot_not : ∀ {b : Bool}, ¬((!b) = true) → b = true := by
        intro b h; cases b <;> simp_all
      cases (t.entry st.kind).naming
      dsimp only; simp only [pure_bind_q]; rotate_left
      dsimp only; simp only [pure_bind_q]; rotate_left
      dsimp only; simp only [pure_bind_q]; rotate_left
      dsimp only
      by_cases hrs : st.replaces.isSome = true
      simp only [hrs, ↓reduceIte, Bool.true_or, pure_bind_q]; rotate_left
      have hrs_f : st.replaces.isSome = false := Bool.eq_false_iff.mpr hrs
      simp only [hrs_f, Bool.false_eq_true, ↓reduceIte, Bool.false_or,
        Query.eval_bind_monad, Query.eval_map_monad, readLane_eq, Query.eval_read,
        henv.lane_eq (.slotLatest st.kind a.place st.slot), foldLaneVal,
        isNone_map, getLast?_isNone_eq_isEmpty]
      all_goals (
        rw [eval_ite]
        split
        · rename_i hnb
          have hbf := hfalse hnb
          try rw [hbf]
          simp
        · rename_i hnb
          have hbt := hnot_not hnb
          try rw [hbt]
          simp only [Bool.true_and, Query.eval_bind_monad, eval_tablePayloadOk henv a siPt hpt]
          by_cases hb4 : payloadOk t a l.state.started l.state.ended (base.at siPt).toSignIns st = true
          · simp only [hb4, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
            cases (t.entry st.kind).startedBy with
            | write | ownerAct | door | nobody => rfl
            | making =>
              cases statesOf a with
              | nil => rfl
              | cons os tl => cases tl <;> rfl
            | oneOwner | herself => simp [ownsNow]
            | winning | winningOrWrite | winningOrHanded =>
              simp [eval_tableTBacked henv.lane_eq]
            | upload =>
              simp only [pure_bind_q]
              cases t.holdOfRoot
              · simp only [Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
                congr 1
              · simp only [↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad,
                  eval_tableActRoot henv.lane_eq hchain]
                congr 1
            | give =>
              cases st.holder with
              | person p =>
                cases st.payload with
                | names _ _ => rfl
                | body b =>
                  cases b with
                  | right r =>
                    cases (st.src.bind (fun i => (stood a l.state.started).find? (fun it => it.id == i))) with
                    | none => rfl
                    | some it =>
                      dsimp only [Option.bind]
                      cases rightOn it a.place with
                      | none => rfl
                      | some s =>
                        simp only [pure_bind_q]
                        cases (!it.hangs && s.give && r.within s)
                        · simp
                        · cases (it.kind != .ownership || t.ownerGive == .one)
                          · simp [eval_tableTBacked henv.lane_eq]
                          · simp
                  | _ => rfl
              | _ => rfl
            | lend =>
              cases st.payload with
              | names _ _ => rfl
              | body b =>
                cases b with
                | right r =>
                  cases (st.src.bind (fun i => (stood a l.state.started).find? (fun it => it.id == i))) with
                  | none => rfl
                  | some it =>
                    dsimp only [Option.bind]
                    cases rightOn it a.place with
                    | none => rfl
                    | some s =>
                      try dsimp only
                      cases r.within s
                      · simp
                      · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
                        cases st.holder with
                        | person _ =>
                          dsimp only
                          cases s.give
                          · simp [pure_bind_q]
                          · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
                            cases (it.kind != .ownership || t.ownerGive == .one)
                            · simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_or,
                                Query.eval_bind_monad, eval_tableTBacked henv.lane_eq]
                              cases tBacked t a l.state.started now
                              · simp
                              · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
                                  Query.eval_bind_monad, readBase_eq, Query.eval_read,
                                  henv.pol_eq siPt hpt, PolicyScalars.ofPolicy]
                                cases lendMax t.maxChain (base.at siPt).maxLends
                                · simp
                                · simp [eval_tableChainLength henv.lane_eq hchain]
                            · simp only [↓reduceIte, Bool.true_or, Bool.true_and,
                                pure_bind_q, Bool.not_true, Bool.false_eq_true,
                                Query.eval_bind_monad, readBase_eq, Query.eval_read,
                                henv.pol_eq siPt hpt, PolicyScalars.ofPolicy]
                              cases lendMax t.maxChain (base.at siPt).maxLends
                              · simp
                              · simp [eval_tableChainLength henv.lane_eq hchain]
                        | _ =>
                          dsimp only
                          simp only [pure_bind_q, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
                            Query.eval_bind_monad, readBase_eq, Query.eval_read,
                            henv.pol_eq siPt hpt, PolicyScalars.ofPolicy]
                          cases lendMax t.maxChain (base.at siPt).maxLends
                          · simp
                          · simp [eval_tableChainLength henv.lane_eq hchain]
                | _ => rfl
            | ownKey =>
              cases st.holder with
              | person p =>
                by_cases hwho : (a.sender.who == .person p) = true
                · have hne : (a.sender.who != .person p) = false := by simp [bne, hwho]
                  simp only [hwho, hne, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
                    Query.eval_bind_monad, eval_tableSigned henv a siPt hpt]
                  cases signed a (base.at siPt).toSignIns
                  · simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_or]
                    cases t.firstKeyEver
                    · simp [henv.lane_eq (.liveKeys p), foldLaneVal,
                        filter_isEmpty_eq_not_any]
                    · simp [henv.lane_eq (.everHadKey p), foldLaneVal]
                  · rfl
                · have hne : (a.sender.who != .person p) = true := by simp [bne, hwho]
                  simp [hwho, hne]
              | _ => rfl
          · simp [hb4]
      )
    · simp only [hb2, Bool.not_false, ↓reduceIte, Query.eval_pure_monad]
      have hb2_f : lastsOkOf (t.entry st.kind) st = false := Bool.eq_false_iff.mpr hb2
      revert hb2_f
      unfold lastsOkOf
      cases (t.entry st.kind).lasts <;>
        (intro hb2_f; dsimp only at hb2_f ⊢; rw [hb2_f]; simp)
  · simp [hb1]

theorem eval_tableGiverByName {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (who : Party) (it : Item) :
    (tableGiverByName who it).eval env =
      (it.src.any (fun g => (find l.state.started g).any (fun x => x.holder == who)) &&
        l.state.started.any (fun r =>
          r.holder == who && stands l.state.started l.state.ended r.id &&
            (match it.payload with
             | .body (.right x) => (rightOn r (.part x.part)).any (fun s => x.within s)
             | _ => false))) := by
  unfold tableGiverByName
  cases it.src with
  | none =>
    simp [pure_bind_q]
  | some g =>
    rw [show Option.any (fun g => (find l.state.started g).any (fun x => x.holder == who)) (some g) =
      (find l.state.started g).any (fun x => x.holder == who) from rfl]
    simp only [pure_bind_q, Query.eval_bind_monad, eval_ite,
      readLane_eq, Query.eval_read, hlane (.item g), foldLaneVal]
    cases hf : find l.state.started g with
    | none => simp
    | some x =>
      rw [show Option.any (fun x => x.holder == who) (some x) = (x.holder == who) from rfl]
      by_cases hsb : (x.holder == who) = true
      · simp only [hsb, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
        cases hpay : it.payload with
        | names _ _ =>
          simp only [Query.eval_pure_monad, Bool.and_false]
          symm; apply List.any_eq_false.mpr; intro _ _; simp
        | body b =>
          cases b with
          | right rx =>
            simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite, eval_anyQuery,
              Query.eval_read, hlane (.partyOwners who),
              hlane (.rightsByHolderPart who rx.part), foldLaneVal]
            apply Bool.eq_iff_iff.mpr
            constructor
            · intro h
              split at h
              · rename_i hown
                rcases List.any_eq_true.mp hown with ⟨oid, hoid_mem, hoid_ok⟩
                rcases List.mem_map.mp hoid_mem with ⟨r, hr_f, rfl⟩
                rcases List.mem_filter.mp hr_f with ⟨hr_mem, hpred⟩
                have hfind : find l.state.started r.id = some r :=
                  find_of_mem_nodup hchain.nodup hr_mem
                rw [hlane (.item r.id), foldLaneVal, hfind] at hoid_ok
                dsimp only at hoid_ok
                by_cases hw : (rightOn r (.part rx.part)).any (fun s => rx.within s) = true
                · simp only [hw, ↓reduceIte, eval_tableStands hlane hchain] at hoid_ok
                  simp only [Bool.and_eq_true, beq_iff_eq] at hpred
                  rw [List.any_eq_true]
                  exact ⟨r, hr_mem, by simp [hpred.1.2, hoid_ok, hw]⟩
                · simp [hw] at hoid_ok
              · rcases List.any_eq_true.mp h with ⟨rid, hrid_mem, hrid_ok⟩
                rcases List.mem_map.mp hrid_mem with ⟨r, hr_f, rfl⟩
                rcases List.mem_filter.mp hr_f with ⟨hr_mem, hpred⟩
                have hfind : find l.state.started r.id = some r :=
                  find_of_mem_nodup hchain.nodup hr_mem
                rw [hlane (.item r.id), foldLaneVal, hfind] at hrid_ok
                dsimp only at hrid_ok
                by_cases hw : (rightOn r (.part rx.part)).any (fun s => rx.within s) = true
                · simp only [hw, ↓reduceIte, eval_tableStands hlane hchain] at hrid_ok
                  simp only [Bool.and_eq_true, beq_iff_eq] at hpred
                  rw [List.any_eq_true]
                  exact ⟨r, hr_mem, by simp [hpred.1.1.2, hrid_ok, hw]⟩
                · simp [hw] at hrid_ok
            · intro h
              rcases List.any_eq_true.mp h with ⟨r, hr_mem, hpred⟩
              simp only [Bool.and_eq_true, beq_iff_eq] at hpred
              rcases hpred with ⟨⟨hhold, hst⟩, hw⟩
              have hfind : find l.state.started r.id = some r :=
                find_of_mem_nodup hchain.nodup hr_mem
              have hprops := hchain.mem_props r hr_mem
              by_cases hko : r.kind = .ownership
              · have hslot : r.slot = none := hprops.1 (Or.inl hko)
                have hne_end : (!l.state.ended.contains r.id) = true :=
                  stands_implies_not_ended hfind hslot hst
                have hnot_mem : r.id ∉ l.state.ended := by simpa using hne_end
                split
                · rfl
                · rename_i hnot_own
                  exfalso
                  apply hnot_own
                  rw [List.any_eq_true]
                  refine ⟨r.id, List.mem_map.mpr ⟨r, List.mem_filter.mpr ⟨hr_mem, ?_⟩, rfl⟩, ?_⟩
                  · simp [hko, hhold, hnot_mem]
                  · rw [hlane (.item r.id), foldLaneVal, hfind]
                    dsimp only
                    simp [hw, eval_tableStands hlane hchain, hst]
              · have hw' := hw
                unfold rightOn at hw'
                simp only [beq_eq_false_iff_ne.mpr hko, Bool.false_eq_true, ↓reduceIte] at hw'
                by_cases hgl : (r.kind == .given || r.kind == .lent) = true
                · simp only [hgl, ↓reduceIte] at hw'
                  have hgl_or : r.kind = .given ∨ r.kind = .lent := by
                    simpa [Bool.or_eq_true, beq_iff_eq] using hgl
                  have hslot : r.slot = none := hprops.1 (Or.inr hgl_or)
                  have hne_end : (!l.state.ended.contains r.id) = true :=
                    stands_implies_not_ended hfind hslot hst
                  have hnot_mem : r.id ∉ l.state.ended := by simpa using hne_end
                  have hpart : isPartRight r rx.part = true := by
                    unfold isPartRight
                    cases hp : r.payload with
                    | names _ _ => simp [hp] at hw'
                    | body b =>
                      cases b with
                      | right rt =>
                        simp only [hp] at hw' ⊢
                        by_cases hrt : (rt.part == rx.part) = true
                        · exact hrt
                        · simp [hrt] at hw'
                      | _ => simp [hp] at hw'
                  split
                  · rfl
                  · rw [List.any_eq_true]
                    refine ⟨r.id, List.mem_map.mpr ⟨r, List.mem_filter.mpr ⟨hr_mem, ?_⟩, rfl⟩, ?_⟩
                    · simp [hgl, hhold, hpart, hnot_mem]
                    · rw [hlane (.item r.id), foldLaneVal, hfind]
                      dsimp only
                      simp [hw, eval_tableStands hlane hchain, hst]
                · simp [hgl] at hw'
          | _ =>
            simp only [Query.eval_pure_monad, Bool.and_false]
            symm; apply List.any_eq_false.mpr; intro _ _; simp
      · have hx : (x.holder == who) = false := Bool.eq_false_iff.mpr hsb
        simp [hx]

theorem eval_tableEndBacked {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started)
    (a : Act) (now : Stamp) (e : Id) :
    (tableEndBacked t a now (stood a l.state.started) e).eval env =
      endBacked t a l.state.started l.state.ended now e := by
  unfold tableEndBacked endBacked
  simp only [Query.eval_bind_monad, readLane_eq, Query.eval_read, hlane (.item e), foldLaneVal]
  cases find l.state.started e with
  | none => rfl
  | some it =>
    dsimp only
    rw [eval_anyQuery]
    apply any_eq_of_ball
    intro en _
    cases en with
    | holder => rfl
    | giverById =>
      cases it.src with
      | none => rfl
      | some g =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
          Query.eval_read, hlane (.item g), foldLaneVal, Option.any,
          eval_tableStands hlane hchain]
        cases (match find l.state.started g with
          | some x => x.holder == a.sender.who
          | none => false) <;> simp
    | giverByName => exact eval_tableGiverByName hlane hchain a.sender.who it
    | lenderAbove => exact eval_tableLenderAbove hlane hchain a.sender.who e
    | oneOwner => simp [ownsNow]
    | winning => exact eval_tableTBacked hlane a now
    | ownerAct => rfl
    | handed => rfl

theorem eval_tableBacked {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (henv : EnvMatches t base l env clamped)
    (hchain : PrefixChain l.state.started)
    (a : Act) (now : Stamp) (siPt : Nat)
    (hpt : clamped = true ∨ siPt < base.length) :
    (tableBacked t a now siPt).eval env =
      Backed a l.state.started l.state.ended now (base.at siPt).toSignIns t := by
  unfold tableBacked Backed
  simp only [Query.eval_bind_monad, eval_tablePlaced henv.lane_eq]
  cases placed t a l.state.started
  · simp
  · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and]
    try dsimp only
    have hver_step : ∀ (cont : Bool → TQuery Bool),
        Query.eval env
          (if (a.sender.who == .system || (t.causes && a.sender.who.isReaction)) = true then
             pure true >>= cont
           else
             readBase (.policy siPt) >>= fun psc =>
               pure (psc.ways.contains a.sender.verifier) >>= cont) =
        Query.eval env (cont (a.sender.who == .system || (t.causes && a.sender.who.isReaction) ||
          (base.at siPt).toSignIns.ways.contains a.sender.verifier)) := by
      intro cont
      cases (a.sender.who == .system || (t.causes && a.sender.who.isReaction))
      · simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_or,
          Query.eval_bind_monad, Query.eval_pure_monad, readBase_eq, Query.eval_read,
          henv.pol_eq siPt hpt]
        rfl
      · simp
    rw [hver_step]
    try dsimp only
    cases (a.sender.who == .system || (t.causes && a.sender.who.isReaction) ||
      (base.at siPt).toSignIns.ways.contains a.sender.verifier)
    · simp
    · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
        Query.eval_bind_monad, eval_tableMustSign henv.lane_eq]
      try dsimp only
      have hsig_step : ∀ (cont : Bool → TQuery Bool),
          Query.eval env (if (!mustSign t a l.state.started) = true then pure true >>= cont
                          else tableSigned a siPt >>= cont) =
          Query.eval env (cont (!mustSign t a l.state.started ||
            signed a (base.at siPt).toSignIns)) := by
        intro cont
        cases mustSign t a l.state.started
        · simp
        · simp [eval_tableSigned henv a siPt hpt]
      rw [hsig_step]
      try dsimp only
      cases (!mustSign t a l.state.started || signed a (base.at siPt).toSignIns)
      · simp
      · have hfn : (fun x => env (.lane (.item x))) = find l.state.started := by
          funext x; exact henv.lane_eq (.item x)
        have hst : a.starts.all (fun x =>
              (tableStartBacked t a now siPt (stood a l.state.started) x).eval env) =
            a.starts.all (startBacked t a l.state.started l.state.ended now
              (base.at siPt).toSignIns) :=
          all_eq_of_ball (fun x _ => eval_tableStartBacked henv hchain a now siPt hpt x)
        have hend : a.ends.all (fun x =>
              (tableEndBacked t a now (stood a l.state.started) x).eval env) =
            a.ends.all (endBacked t a l.state.started l.state.ended now) :=
          all_eq_of_ball (fun x _ => eval_tableEndBacked henv.lane_eq hchain a now x)
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
          Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
          eval_allQuery, eval_filterMapQuery, eval_tableStood henv.lane_eq,
          readLane_eq, Query.eval_read, hfn, eval_tableCaused, hst, hend]
        cases (!t.causes || caused t a l.state.started) <;>
          cases (a.standsOn.filterMap (find l.state.started)).all (fun it =>
            !(it.kind == .ownership || it.kind == .given || it.kind == .lent) ||
              it.holder == a.sender.who) <;>
          cases a.starts.all (startBacked t a l.state.started l.state.ended now
            (base.at siPt).toSignIns) <;>
          simp

theorem eval_tableEndLevel {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (e : Id) :
    (tableEndLevel t e).eval env = endLevel t l.state.started e := by
  simp only [tableEndLevel, endLevel, Query.eval_bind_monad, Query.eval_pure_monad,
    readLane_eq, Query.eval_read, hlane (.item e), foldLaneVal]
  cases find l.state.started e <;> rfl

theorem eval_tableSilentShape {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (c : Content) :
    (tableSilentShape c).eval env = silentShape l.state.started c := by
  simp only [tableSilentShape, silentShape, Query.eval_bind_monad, Query.eval_pure_monad,
    eval_tableOwnerState hlane]
  cases ownerState l.state.started with
  | none => rfl
  | some pair =>
    rcases pair with ⟨_, os⟩
    cases c.starts with
    | nil => rfl
    | cons st tl => cases tl <;> rfl

theorem eval_tableContentLevel {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (c : Content) :
    (tableContentLevel t c).eval env = contentLevel t l.state.started c := by
  unfold tableContentLevel contentLevel
  have hends : c.ends.map (fun x => (tableEndLevel t x).eval env) =
      c.ends.map (endLevel t l.state.started) :=
    map_eq_of_ball (fun x _ => eval_tableEndLevel hlane x)
  cases t.closedTakesSilence
  · simp only [Bool.false_eq_true, ↓reduceIte, Bool.false_and,
      pure_bind_q, Query.eval_bind_monad, Query.eval_pure_monad, eval_mapQuery, hends]
    congr 2
  · simp only [↓reduceIte, Bool.true_and, Query.eval_bind_monad, eval_tableSilentShape hlane]
    cases silentShape l.state.started c
    · simp only [Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        Query.eval_pure_monad, eval_mapQuery, hends]
      congr 2
    · simp

theorem eval_tableActLevel {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tableActLevel t a).eval env = a.level t l.state.started := by
  unfold tableActLevel Act.level
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_mapQuery]
  have he : a.ends.map (fun x => (tableEndLevel t x).eval env) =
      a.ends.map (endLevel t l.state.started) :=
    map_eq_of_ball (fun x _ => eval_tableEndLevel hlane x)
  rw [he]
  congr 2
  apply map_eq_of_ball
  intro st _
  cases (t.entry st.kind).level with
  | is n => rfl
  | named =>
    cases st.payload with
    | body _ => rfl
    | names c _ => exact eval_tableContentLevel hlane c

theorem eval_tableLevelAt {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (now : Stamp) (a : Act) :
    (tableLevelAt t now a).eval env = levelAt t l.state now a := by
  unfold tableLevelAt levelAt restsOnSilence votersOf
  cases t.closedTakesSilence
  · simp [eval_tableActLevel hlane]
  · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.true_and,
      Query.eval_bind_monad, eval_tableOwnerState hlane]
    cases ownerState l.state.started with
    | none =>
      dsimp only
      simp [eval_tableActLevel hlane]
    | some pair =>
      rcases pair with ⟨sid, os⟩
      dsimp only
      simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
        eval_filterMapQuery, readLane_eq, Query.eval_read, eval_tableActLevel hlane]
      have hfn : (fun x => env (.lane (.item x))) = find l.state.started := by
        funext x; exact hlane (.item x)
      rw [hfn, eval_tableBySilence hlane]

theorem eval_tableJudgingPoint {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (a : Act) :
    (tableJudgingPoint t a).eval env = judgingPoint t l.state a := by
  unfold tableJudgingPoint judgingPoint
  by_cases hb : (t.blindAtOwnStamp && a.place != .fixed) = true
  · simp only [hb, ↓reduceIte, Bool.true_and, Query.eval_bind_monad, Query.eval_pure_monad,
      eval_ite, eval_tableMaySee hlane hchain, readLane_eq, Query.eval_read,
      hlane (.reached a.place), foldLaneVal]
  · simp only [hb, Bool.false_eq_true, ↓reduceIte, Bool.false_and,
      Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq, Query.eval_read,
      hlane (.reached a.place), foldLaneVal]

theorem eval_tableRulesOf {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (hchain : PrefixChain l.state.started) (pl : Place) :
    (tableRulesOf t pl).eval env = rulesOf t l.state pl := by
  unfold tableRulesOf rulesOf
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq,
    Query.eval_read, hlane (.rules pl), foldLaneVal,
    foldSlotRules_place_filterMap l.state.started pl hchain.nodup]

theorem eval_tableRuleObjects {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k)
    (bySee canSee : Bool) (pl : Place) (r : Rule) (st : Start) :
    (tableRuleObjects bySee canSee pl r st).eval env =
      r.objects bySee st
        (if canSee then
          some (l.state.started.filter (fun it => it.kind == .row && it.place == pl))
         else none) := by
  unfold tableRuleObjects Rule.objects
  cases st.payload with
  | names _ _ => rfl
  | body b =>
    cases b with
    | row val d bo =>
      cases canSee
      · rfl
      · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Rule.says]
        cases r with
        | valueAtMost n => rfl
        | rowsAtMost n =>
          simp [hlane (.rowCount pl), foldLaneVal]
        | bigRowsAtMost over n =>
          cases val with
          | value x =>
            by_cases hov : over < x
            · simp [hov, hlane (.rowCount pl), foldLaneVal]
            · simp [hov]
          | _ => rfl
        | stale m =>
          cases st.replaces with
          | none => rfl
          | some x => exact eval_tableStaleUnder hlane m pl st x
    | _ => rfl

theorem eval_tableMayMake {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (henv : EnvMatches t base l env clamped) (nowPt : Nat)
    (hpt : clamped = true ∨ nowPt < base.length) (a : Act) :
    (tableMayMake nowPt a).eval env = mayMake (base.at nowPt) a := by
  unfold tableMayMake mayMake
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_allQuery,
    readBase_eq, Query.eval_read, henv.pol_eq nowPt hpt, PolicyScalars.ofPolicy]
  apply all_eq_of_ball
  intro os _
  apply all_eq_of_ball
  intro s _
  simp only [henv.per_eq nowPt s.person hpt, PersonStanding.ofPolicy]
  rw [makers3_contains_eq a.sender.who s.person, makers3_contains_eq (.person s.person) s.person]

private def refuserOwnerOk (t : Table) (base : BaseRecord) (l : Line) (a : Act)
    (now : Stamp) (st : Start) : Bool :=
  st.kind != Kind.ownership ||
    match st.holder with
    | .person p =>
      (base.at now.base).signedIn.contains p &&
        (!(openFor t l.state == Open.base ||
            (if t.code.eachStart then statesOf a else (startsState a).toList).any
              (·.signatures)) ||
          (base.at now.base).keys.any (fun k => k.1 == p))
    | _ => false

theorem eval_tableRefuser {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (hwf_t : tableWf t = true)
    (henv : EnvMatches t base l env clamped)
    (hchain : PrefixChain l.state.started)
    (a : Act) (now : Stamp)
    (hpt : clamped = true ∨ now.base < base.length) :
    (tableRefuser t a now).eval env =
      refuser a (viewOf t l.state a) (openFor t l.state) (base.at now.base)
        (levelAt t l.state now a) t.code := by
  have hno_ch : t.countHeld = false := by
    unfold tableWf at hwf_t
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at hwf_t
    exact hwf_t.1.1.1.1
  unfold tableRefuser refuser
  simp only [Query.eval_bind_monad, eval_tableOpenFor henv.lane_eq,
    eval_tableLevelAt henv.lane_eq]
  by_cases g1 : t.code.maxAct < a.starts.length + a.ends.length + a.standsOn.length
  · simp [g1]
  simp only [g1, ↓reduceIte]
  by_cases g2 : (t.code.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty) = true
  · simp [g2]
  simp only [g2, Bool.false_eq_true, ↓reduceIte]
  by_cases g3 : (t.code.eachStart && !oncePerSlot a) = true
  · simp [g3]
  simp only [g3, Bool.false_eq_true, ↓reduceIte]
  by_cases g4 : (!(if t.code.eachStart then statesOf a else (startsState a).toList).all
      (lawfulState t.code)) = true
  · simp [g4]
  simp only [g4, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad, eval_allQuery]
  rw [eval_ite]
  rw [show a.starts.all (fun x => Query.eval env _) =
      a.starts.all (refuserOwnerOk t base l a now) by
    apply all_eq_of_ball
    intro st _
    unfold refuserOwnerOk
    by_cases hk : (st.kind != Kind.ownership) = true
    · simp [hk]
    · simp only [hk, Bool.false_eq_true, ↓reduceIte, Bool.false_or]
      cases st.holder with
      | person p =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, readBase_eq,
          Query.eval_read, henv.per_eq now.base p hpt, PersonStanding.ofPolicy]
        rw [map_isEmpty_eq, filter_isEmpty_eq_not_any, Bool.not_not]
      | _ => rfl]
  try dsimp only
  rw [show (a.starts.all fun st => st.kind != .ownership || _) =
      a.starts.all (refuserOwnerOk t base l a now) by
    apply all_eq_of_ball
    intro st _
    unfold refuserOwnerOk
    cases st.holder <;> rfl]
  by_cases g5 : (!a.starts.all (refuserOwnerOk t base l a now)) = true
  · simp only [g5, ↓reduceIte, Query.eval_pure_monad]
  simp only [g5, Bool.false_eq_true, ↓reduceIte]
  try dsimp only
  have hmk_step : ∀ (cont : Bool → TQuery (Option Why)),
      Query.eval env
        (if (openFor t l.state == .unmade && a.starts.any (fun st => st.kind == .lane)) = true then
           ((!·) <$> tableMayMake now.base a) >>= cont
         else pure false >>= cont) =
      Query.eval env (cont (openFor t l.state == .unmade &&
        a.starts.any (fun st => st.kind == .lane) && !mayMake (base.at now.base) a)) := by
    intro cont
    cases (openFor t l.state == .unmade && a.starts.any (fun st => st.kind == .lane))
    · simp
    · simp [eval_tableMayMake henv now.base hpt]
  rw [hmk_step]
  try dsimp only
  by_cases g6 : (openFor t l.state == .unmade && a.starts.any (fun st => st.kind == .lane) &&
      !mayMake (base.at now.base) a) = true
  · simp [g6]
  simp only [g6, Bool.false_eq_true, ↓reduceIte]
  by_cases g7 : (openFor t l.state == .closed && decide (1 ≤ levelAt t l.state now a)) = true
  · simp only [Bool.and_eq_true, decide_eq_true_eq] at g7
    simp [g7.1, g7.2]
  simp only [g7, Bool.false_eq_true, ↓reduceIte]
  have htail3 :
      Query.eval env
        (if 3 ≤ levelAt t l.state now a then do
           let canSee ← tableMaySee a.sender.who a.place
           let rs ← tableRulesOf t a.place
           let psc ← readBase (.policy now.base)
           let ruleFail ← anyQuery (fun st =>
             if st.kind != .row then pure false
             else do
               let localObj ← anyQuery (fun r =>
                 tableRuleObjects t.code.rulesBySee canSee a.place r st) rs
               if localObj then pure true
               else
                 anyQuery (fun r =>
                   tableRuleObjects t.code.rulesBySee
                     (if t.code.globalByAct then false else canSee)
                     a.place r st) psc.globalRules) a.starts
           pure (if ruleFail then some Why.rule else none)
         else pure none) =
      if (decide (3 ≤ levelAt t l.state now a) &&
          a.starts.any (fun st =>
            st.kind == .row &&
              ((viewOf t l.state a).rules.any (fun r =>
                  r.objects t.code.rulesBySee st (viewOf t l.state a).rows) ||
                (base.at now.base).globalRules.any (fun r =>
                  r.objects t.code.rulesBySee st
                    (if t.code.globalByAct then none else (viewOf t l.state a).rows))))) = true then
        some Why.rule
      else none := by
    by_cases hl3 : 3 ≤ levelAt t l.state now a
    · simp only [hl3, decide_true, Bool.true_and, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
        eval_anyQuery, eval_tableMaySee henv.lane_eq hchain,
        eval_tableRulesOf henv.lane_eq hchain, readBase_eq, Query.eval_read,
        henv.pol_eq now.base hpt, PolicyScalars.ofPolicy]
      have hrules :
          a.starts.any (fun st =>
            if st.kind != .row then false
            else
              if (rulesOf t l.state a.place).any (fun r =>
                  (tableRuleObjects t.code.rulesBySee (maySee l.state a.sender.who a.place)
                    a.place r st).eval env) then true
              else
                (base.at now.base).globalRules.any (fun r =>
                  (tableRuleObjects t.code.rulesBySee
                    (if t.code.globalByAct then false else maySee l.state a.sender.who a.place)
                    a.place r st).eval env)) =
          a.starts.any (fun st =>
            st.kind == .row &&
              ((viewOf t l.state a).rules.any (fun r =>
                  r.objects t.code.rulesBySee st (viewOf t l.state a).rows) ||
                (base.at now.base).globalRules.any (fun r =>
                  r.objects t.code.rulesBySee st
                    (if t.code.globalByAct then none else (viewOf t l.state a).rows)))) := by
        apply any_eq_of_ball
        intro st _
        by_cases hrow : (st.kind == .row) = true
        · have hne : (st.kind != .row) = false := by simp [bne, hrow]
          simp only [hrow, hne, Bool.false_eq_true, ↓reduceIte, Bool.true_and, viewOf]
          have hloc : (rulesOf t l.state a.place).any (fun r =>
                (tableRuleObjects t.code.rulesBySee (maySee l.state a.sender.who a.place)
                  a.place r st).eval env) =
              (rulesOf t l.state a.place).any (fun r =>
                r.objects t.code.rulesBySee st
                  (if maySee l.state a.sender.who a.place then
                    some (l.state.started.filter (fun it => it.kind == .row && it.place == a.place))
                   else none)) :=
            any_eq_of_ball (fun r _ => eval_tableRuleObjects henv.lane_eq _ _ _ r st)
          have hglob : (base.at now.base).globalRules.any (fun r =>
                (tableRuleObjects t.code.rulesBySee
                  (if t.code.globalByAct then false else maySee l.state a.sender.who a.place)
                  a.place r st).eval env) =
              (base.at now.base).globalRules.any (fun r =>
                r.objects t.code.rulesBySee st
                  (if t.code.globalByAct then none
                   else if maySee l.state a.sender.who a.place then
                    some (l.state.started.filter (fun it => it.kind == .row && it.place == a.place))
                   else none)) := by
            apply any_eq_of_ball
            intro r _
            rw [eval_tableRuleObjects henv.lane_eq]
            cases t.code.globalByAct <;> rfl
          rw [hloc, hglob]
          cases (rulesOf t l.state a.place).any (fun r =>
            r.objects t.code.rulesBySee st
              (if maySee l.state a.sender.who a.place then
                some (l.state.started.filter (fun it => it.kind == .row && it.place == a.place))
               else none)) <;> simp
        · have hne : (st.kind != .row) = true := by simp [bne, hrow]
          simp [hrow, hne]
      rw [hrules]
    · simp [hl3]
  rw [eval_ite]
  by_cases hl2 : 2 ≤ levelAt t l.state now a
  · simp only [hl2, decide_true, Bool.true_and, ↓reduceIte,
      Query.eval_bind_monad, readLane_eq, readBase_eq, Query.eval_read,
      henv.lane_eq (.limit a.place), henv.pol_eq now.base hpt, PolicyScalars.ofPolicy,
      foldLaneVal, viewOf]
    cases limitInForce
      ((l.state.started.filter (fun r => r.kind == .limit && r.place == a.place)).getLast?.bind numOf)
      (base.at now.base).cap with
    | none =>
      simp only [pure_bind_q]
      rw [eval_ite]
      simp only [Bool.false_eq_true, ↓reduceIte]
      dsimp only [viewOf] at htail3
      exact htail3
    | some n =>
      dsimp only [readLane]
      rw [Query.eval_bind_monad, eval_tableActRoot henv.lane_eq hchain,
          Query.eval_bind_monad, Query.eval_read,
          henv.lane_eq (.quota (actRoot a l.state.started) a.place),
          pure_bind_q, eval_ite]
      have hcnt_eq : foldLaneVal t l (.quota (actRoot a l.state.started) a.place) =
          countFor t l.state a := by
        dsimp only [foldLaneVal]
        simp [countFor, hno_ch]
      rw [hcnt_eq]
      by_cases hlim : n < countFor t l.state a + a.starts.length
      · simp [hlim]
      · simp only [hlim, decide_false, Bool.false_eq_true, ↓reduceIte]
        dsimp only [viewOf] at htail3
        exact htail3
  · have hl3_not : ¬(3 ≤ levelAt t l.state now a) := by omega
    simp [pure_bind_q, hl2, hl3_not]

private theorem judgingPoint_base_lt (t : Table) (s : State) (a : Act) (L : Nat)
    (ha : a.stamp.base < L) (hr : (reachedOf s a.place).base < L) :
    (judgingPoint t s a).base < L := by
  unfold judgingPoint
  split
  · exact ha
  · unfold Stamp.later
    dsimp only
    exact Nat.max_lt.mpr ⟨ha, hr⟩

/-- **Single-query judge fusion.** Under `EnvMatches` and `PrefixChain`,
`tableJudge` evaluates to `Machine.judge`. -/
theorem tableJudge_eq_judge {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (hwf_t : tableWf t = true)
    (henv : EnvMatches t base l env clamped)
    (hchain : PrefixChain l.state.started)
    (a : Act)
    (hpts : clamped = true ∨
      (a.stamp.base < base.length ∧ (reachedOf l.state a.place).base < base.length)) :
    (tableJudge t a).eval env = judge t base l.state a := by
  have hnow : clamped = true ∨ (judgingPoint t l.state a).base < base.length := by
    rcases hpts with rfl | ⟨ha, hr⟩
    · exact Or.inl rfl
    · exact Or.inr (judgingPoint_base_lt t l.state a base.length ha hr)
  have hsi : clamped = true ∨
      (if t.signInAtJudging then (judgingPoint t l.state a).base else a.stamp.base) <
        base.length := by
    rcases hpts with rfl | ⟨ha, hr⟩
    · exact Or.inl rfl
    · refine Or.inr ?_
      cases t.signInAtJudging
      · exact ha
      · exact judgingPoint_base_lt t l.state a base.length ha hr
  unfold tableJudge judge
  simp only [Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
    eval_tableJudgingPoint henv.lane_eq hchain,
    eval_tableLiveWith henv.lane_eq hchain,
    eval_tableBacked henv hchain a (judgingPoint t l.state a) _ hsi,
    eval_tablePlaced henv.lane_eq,
    eval_tableRefuser hwf_t henv hchain a (judgingPoint t l.state a) hnow]
  cases liveWith t.staleInLive a l.state.started l.state.ended <;>
    cases Backed a l.state.started l.state.ended (judgingPoint t l.state a)
      (base.at (if t.signInAtJudging then (judgingPoint t l.state a).base else a.stamp.base)).toSignIns t <;>
    simp
  cases refuser a (viewOf t l.state a) (openFor t l.state) (base.at (judgingPoint t l.state a).base)
    (levelAt t l.state (judgingPoint t l.state a) a) t.code <;> rfl

theorem eval_tableCauseOk {t : Table} {l : Line} {env : (k : TableKey) → TableVal k}
    (hlane : ∀ k : LaneKey, env (.lane k) = foldLaneVal t l k) (a : Act) :
    (tableCauseOk a).eval env = l.causeOk a := by
  unfold tableCauseOk Line.causeOk
  cases a.cause with
  | none => rfl
  | some c =>
    simp only [Query.eval_bind_monad, Query.eval_pure_monad, readLane_eq,
      Query.eval_read, hlane (.actHeld c.act), foldLaneVal]
    cases l.held c.act <;> rfl

/-- **Single-query answer fusion.** Under `EnvMatches` and `PrefixChain`,
`tableAnswer` evaluates to `Line.answer`. -/
theorem tableAnswer_eq_answer {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (hwf_t : tableWf t = true)
    (henv : EnvMatches t base l env clamped)
    (hchain : PrefixChain l.state.started)
    (a : Act)
    (hpts : clamped = true ∨
      (a.stamp.base < base.length ∧ (reachedOf l.state a.place).base < base.length)) :
    (tableAnswer t a).eval env = l.answer t base a := by
  unfold tableAnswer Line.answer
  cases t.idsOnce
  · simp [tableJudge_eq_judge hwf_t henv hchain a hpts]
  · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, eval_ite]
    cases a.idOk
    · rfl
    · simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        readLane_eq, Query.eval_read, henv.lane_eq (.actHeld a.id), foldLaneVal]
      cases l.held a.id with
      | some j => rfl
      | none =>
        dsimp only
        cases t.causes
        · simp [tableJudge_eq_judge hwf_t henv hchain a hpts]
        · simp only [↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad, eval_ite,
            eval_tableCauseOk henv.lane_eq]
          cases l.causeOk a <;>
            simp [tableJudge_eq_judge hwf_t henv hchain a hpts]

/-! ## Preservation of `StateWf` across a taken act -/

private theorem tableWf_entry_whileSource {t : Table} (hwf : tableWf t = true)
    (k : Kind) (hws : (t.entry k).lasts = .whileSource) :
    (t.entry k).startedBy = .lend ∨ k = .voice := by
  unfold tableWf at hwf
  simp only [Bool.and_eq_true] at hwf
  have hall := hwf.2
  unfold Table.entry at hws ⊢
  cases hf : t.kinds.find? (fun e => e.1 == k) with
  | none =>
    rw [hf] at hws; cases hws
  | some pair =>
    have hmem := List.mem_of_find?_eq_some hf
    have heq : pair.1 = k := by simpa using List.find?_some hf
    have hp := List.all_eq_true.mp hall pair hmem
    rcases pair with ⟨k', ent⟩
    dsimp only at heq hws hp ⊢
    subst heq
    rw [hf] at hws
    dsimp only at hws
    rw [hws] at hp
    simpa [Bool.or_eq_true, beq_iff_eq] using hp

private theorem srcItem_some_implies_src_mem {a : Act} {started : List Item}
    {src : Option Id} {it : Item}
    (h : src.bind (fun i => (stood a started).find? (fun x => x.id == i)) = some it) :
    ∃ j, src = some j ∧ j ∈ started.map (·.id) := by
  cases src with
  | none => cases h
  | some j =>
    dsimp only [Option.bind] at h
    have hm_stood : it ∈ stood a started := List.mem_of_find?_eq_some h
    have hid : it.id = j := by simpa using List.find?_some h
    unfold stood at hm_stood
    have hm_fm := (List.mem_filter.mp hm_stood).1
    rcases List.mem_filterMap.mp hm_fm with ⟨k, _, hfk⟩
    have hm_s : it ∈ started := find_mem_list hfk
    exact ⟨j, rfl, hid ▸ List.mem_map_of_mem hm_s⟩

/-- Every taken act under a well-formed `Table` (`Table.v3`, `Table.page`)
preserves `StateWf`. -/
theorem take_preserves_stateWf {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (hwf_t : tableWf t = true) (hwf_s : StateWf s)
    (hjudge : judge t base s a = .taken) :
    StateWf (s.take a (judgingPoint t s a)) := by
  unfold judge at hjudge
  dsimp only at hjudge
  have hlive : liveWith t.staleInLive a s.started s.ended = true := by
    cases h : liveWith t.staleInLive a s.started s.ended <;> simp_all
  simp only [hlive, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hjudge
  let now := judgingPoint t s a
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns
  have hbacked : Backed a s.started s.ended now si t = true := by
    cases h : Backed a s.started s.ended now si t
    · simp [now, si, h] at hjudge
    · rfl
  have hlive_parts := hlive
  unfold liveWith at hlive_parts
  simp only [Bool.and_eq_true] at hlive_parts
  rcases hlive_parts with ⟨⟨⟨⟨hfresh, hdist⟩, hends_ok⟩, _⟩, _⟩
  have hbacked_parts := hbacked
  unfold Backed at hbacked_parts
  simp only [Bool.and_eq_true] at hbacked_parts
  have hstarts_backed := hbacked_parts.1.2

  -- Extract `tableWf` components for counted kinds and slot/hang rules
  have hwf_parts := hwf_t
  unfold tableWf at hwf_parts
  simp only [Bool.and_eq_true, List.all_cons, List.all_nil, Bool.and_true] at hwf_parts
  rcases hwf_parts with ⟨⟨⟨⟨_, hcnt_sb⟩, hown_giv_lasts⟩, hlent_lasts⟩, _⟩

  have hnd_starts : (a.starts.map (·.id)).Nodup := distinct_iff_nodup.mp hdist
  refine ⟨?_, ?_⟩
  · -- Prove `PrefixChain (s.started ++ a.starts.map ...)` by snoc induction on prefixes of `a.starts`
    have hsub : ∀ (sts : List Start),
        (sts.map (·.id)).Nodup →
        (∀ st ∈ sts, st ∈ a.starts) →
        PrefixChain (s.started ++ sts.map (fun st => { st with place := a.place, stamp := now })) := by
      intro sts
      induction sts using listSnocInd with
      | nil => intros; simpa using hwf_s.chain
      | snoc pre st ih =>
        intro hnd_sts hmem_sts
        rw [List.map_append, List.map_singleton] at hnd_sts
        have hsplit : ∀ {α : Type} {xs : List α} {x : α}, (xs ++ [x]).Nodup → xs.Nodup ∧ x ∉ xs := by
          intro α xs x
          induction xs with
          | nil => simp
          | cons y tl ihy =>
            intro h
            simp only [List.cons_append, List.nodup_cons, List.mem_append,
              List.mem_cons, List.not_mem_nil, or_false] at h ⊢
            rcases ihy h.2 with ⟨htl, hxtl⟩
            exact ⟨⟨fun hm => h.1 (Or.inl hm), htl⟩,
              fun | Or.inl e => h.1 (Or.inr e.symm) | Or.inr hm => hxtl hm⟩
        rcases hsplit hnd_sts with ⟨hnd_pre, hnot_pre⟩
        have hst_mem : st ∈ a.starts :=
          hmem_sts st (List.mem_append_right _ (List.Mem.head _))
        have hpre_chain := ih hnd_pre (fun x hx => hmem_sts x (List.mem_append_left _ hx))
        rw [List.map_append, List.map_singleton, ← List.append_assoc]
        let it : Item := { st with place := a.place, stamp := now }
        have hnot_s : st.id ∉ s.started.map (·.id) := by
          have hf := List.all_eq_true.mp hfresh st hst_mem
          intro hm
          have hc := List.contains_iff_mem.mpr hm
          rw [hc] at hf; simp at hf
        have hnot_all : it.id ∉ (s.started ++ pre.map (fun x : Start => ({ x with place := a.place, stamp := now } : Item))).map (·.id) := by
          rw [List.map_append, List.mem_append]
          have hmap_pre : (pre.map (fun x : Start => ({ x with place := a.place, stamp := now } : Item))).map (·.id) =
              pre.map (·.id) := by
            induction pre with
            | nil => rfl
            | cons _ tl iht => simp [List.map_cons]
          rw [hmap_pre]
          exact fun | Or.inl h1 => hnot_s h1 | Or.inr h2 => hnot_pre h2
        have hsb : startBacked t a s.started s.ended now si st = true :=
          List.all_eq_true.mp hbacked_parts.1.2 st hst_mem
        unfold startBacked at hsb
        simp only [Bool.and_eq_true] at hsb
        rcases hsb with ⟨⟨⟨⟨_, hlasts⟩, _⟩, hpayOk⟩, hstarter⟩
        have hmem_lift : ∀ {j : Id}, j ∈ s.started.map (·.id) →
            j ∈ (s.started ++ pre.map (fun x : Start => ({ x with place := a.place, stamp := now } : Item))).map (·.id) := by
          intro j hj
          rw [List.map_append]; exact List.mem_append_left _ hj
        refine PrefixChain.snoc hpre_chain hnot_all ?_ ?_ ?_ ?_ ?_
        · -- `it.hangs = true → ∃ j, it.src = some j ∧ j ∈ ...`
          intro hhang
          have hhang_st : st.hangs = true := hhang
          have hws_kind : (t.entry st.kind).lasts = .whileSource := by
            cases hl : (t.entry st.kind).lasts <;> simp [hl, hhang_st] at hlasts
            rfl
          rcases tableWf_entry_whileSource hwf_t st.kind hws_kind with hsb_lend | hk_voice
          · rw [hsb_lend] at hstarter
            cases hp : st.payload with
            | names _ _ => simp [hp] at hstarter
            | body b =>
              cases b with
              | right r =>
                cases hsi_eq : st.src.bind (fun i => (stood a s.started).find? (fun x => x.id == i)) with
                | none => simp [hp, hsi_eq] at hstarter
                | some srcIt =>
                  rcases srcItem_some_implies_src_mem hsi_eq with ⟨j, hsrc_j, hj_mem⟩
                  exact ⟨j, hsrc_j, hmem_lift hj_mem⟩
              | _ => simp [hp] at hstarter
          · unfold payloadOk at hpayOk
            rw [hk_voice] at hpayOk
            cases hp : st.payload with
            | body _ => simp [hp] at hpayOk
            | names c under =>
              simp only [hp, Bool.and_eq_true] at hpayOk
              have hsrc_ok := hpayOk.1.1.2
              cases hsrc_st : st.src with
              | none => simp [hsrc_st] at hsrc_ok
              | some j =>
                simp only [hsrc_st, Option.bind] at hsrc_ok
                cases hfj : find s.started j with
                | none => simp [hfj] at hsrc_ok
                | some jit =>
                  have hj_mem : j ∈ s.started.map (·.id) := by
                    rw [← find_isSome_iff_mem_ids, hfj]; rfl
                  exact ⟨j, rfl, hmem_lift hj_mem⟩
        · -- `(it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent) → ∃ j, ...`
          intro hcnt
          have hsb_three : (t.entry st.kind).startedBy = .write ∨
              (t.entry st.kind).startedBy = .give ∨
              (t.entry st.kind).startedBy = .lend := by
            rcases hcnt with hk | hk | hk
            · change st.kind = .row at hk; rw [hk]
              simpa [Bool.or_eq_true, beq_iff_eq, or_assoc] using hcnt_sb.1
            · change st.kind = .given at hk; rw [hk]
              simpa [Bool.or_eq_true, beq_iff_eq, or_assoc] using hcnt_sb.2.1
            · change st.kind = .lent at hk; rw [hk]
              simpa [Bool.or_eq_true, beq_iff_eq, or_assoc] using hcnt_sb.2.2
          rcases hsb_three with hsb_w | hsb_g | hsb_l
          · rw [hsb_w] at hstarter
            cases hsi_eq : st.src.bind (fun i => (stood a s.started).find? (fun x => x.id == i)) with
            | none => simp [hsi_eq] at hstarter
            | some srcIt =>
              rcases srcItem_some_implies_src_mem hsi_eq with ⟨j, hsrc_j, hj_mem⟩
              exact ⟨j, hsrc_j, hmem_lift hj_mem⟩
          · rw [hsb_g] at hstarter
            cases hsi_eq : st.src.bind (fun i => (stood a s.started).find? (fun x => x.id == i)) with
            | none =>
              cases st.holder <;> cases st.payload <;> simp [hsi_eq] at hstarter
              all_goals try (rename_i b; cases b <;> simp [hsi_eq] at hstarter)
            | some srcIt =>
              rcases srcItem_some_implies_src_mem hsi_eq with ⟨j, hsrc_j, hj_mem⟩
              exact ⟨j, hsrc_j, hmem_lift hj_mem⟩
          · rw [hsb_l] at hstarter
            cases hsi_eq : st.src.bind (fun i => (stood a s.started).find? (fun x => x.id == i)) with
            | none =>
              cases st.payload <;> simp [hsi_eq] at hstarter
              all_goals try (rename_i b; cases b <;> simp [hsi_eq] at hstarter)
            | some srcIt =>
              rcases srcItem_some_implies_src_mem hsi_eq with ⟨j, hsrc_j, hj_mem⟩
              exact ⟨j, hsrc_j, hmem_lift hj_mem⟩
        · -- `(it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent) → it.slot = none`
          intro hk
          have hnot_ur : (t.entry st.kind).lasts ≠ .untilReplaced := by
            rcases hk with h1 | h2 | h3
            · change st.kind = .ownership at h1; rw [h1]
              simpa [bne_iff_ne] using hown_giv_lasts.1.1
            · change st.kind = .given at h2; rw [h2]
              simpa [bne_iff_ne] using hown_giv_lasts.2.1
            · change st.kind = .lent at h3; rw [h3]
              simpa [bne_iff_ne] using hlent_lasts
          cases hl : (t.entry st.kind).lasts with
          | untilReplaced => exact absurd hl hnot_ur
          | whileSource =>
            rw [hl] at hlasts
            simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hlasts
            exact hlasts.2
          | once | mark =>
            rw [hl] at hlasts
            simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hlasts
            exact hlasts.2
        · -- `(it.kind = .ownership ∨ it.kind = .given) → it.hangs = false`
          intro hk
          have hnot_both : (t.entry st.kind).lasts ≠ .untilReplaced ∧
              (t.entry st.kind).lasts ≠ .whileSource := by
            rcases hk with h1 | h2
            · change st.kind = .ownership at h1; rw [h1]
              exact ⟨by simpa [bne_iff_ne] using hown_giv_lasts.1.1,
                     by simpa [bne_iff_ne] using hown_giv_lasts.1.2⟩
            · change st.kind = .given at h2; rw [h2]
              exact ⟨by simpa [bne_iff_ne] using hown_giv_lasts.2.1,
                     by simpa [bne_iff_ne] using hown_giv_lasts.2.2⟩
          cases hl : (t.entry st.kind).lasts with
          | untilReplaced => exact absurd hl hnot_both.1
          | whileSource => exact absurd hl hnot_both.2
          | once | mark =>
            rw [hl] at hlasts
            simp only [Bool.and_eq_true, Bool.not_eq_true'] at hlasts
            exact hlasts.1
        · -- `(it.kind = .given ∨ it.kind = .lent) → ∃ r, it.payload = .body (.right r)`
          intro hk
          unfold payloadOk at hpayOk
          rcases hk with h1 | h2
          · change st.kind = .given at h1; rw [h1] at hpayOk
            cases hp : st.payload with
            | names _ _ => simp [hp] at hpayOk
            | body b =>
              cases b with
              | right r => exact ⟨r, rfl⟩
              | _ => simp [hp] at hpayOk
          · change st.kind = .lent at h2; rw [h2] at hpayOk
            cases hp : st.payload with
            | names _ _ => simp [hp] at hpayOk
            | body b =>
              cases b with
              | right r => exact ⟨r, rfl⟩
              | _ => simp [hp] at hpayOk
    exact hsub a.starts hnd_starts (fun _ h => h)
  · -- `endedSub` for `(s.take a now).ended = s.ended ++ a.ends`
    intro e he
    unfold State.take at he ⊢
    dsimp only at he ⊢
    rw [List.map_append]
    rcases List.mem_append.mp he with he_old | he_new
    · exact List.mem_append_left _ (hwf_s.endedSub e he_old)
    · have he_ok := List.all_eq_true.mp hends_ok e he_new
      simp only [Bool.and_eq_true] at he_ok
      exact List.mem_append_left _ (List.contains_iff_mem.mp he_ok.1)

/-! ## Single-step `laneStepQuery` and `TableLine.step` fusion -/

private theorem held_append_singleton (rec : List Judged) (j : Judged) (aid : ActId) :
    Line.held { state := s, record := rec ++ [j] } aid =
      match Line.held { state := s, record := rec } aid with
      | some j0 => some j0
      | none => if j.act.id == aid && j.act.idOk then some j else none := by
  unfold Line.held
  dsimp only
  rw [List.find?_append]
  cases List.find? (fun x => x.act.id == aid && x.act.idOk) rec with
  | some j0 => rfl
  | none =>
    dsimp only [Option.or, List.find?]
    cases (j.act.id == aid && j.act.idOk) <;> rfl

/-- **Single-step `laneStepQuery` fusion** over any matching environment `env`
(used both for `TableLine.step` with `clamped = true` and for `Replay.lean`'s
unclamped multi-line steps with `clamped = false`). -/
theorem eval_laneStepQuery {t : Table} {base : BaseRecord} {l : Line}
    {env : (k : TableKey) → TableVal k} {clamped : Bool}
    (hwf_t : tableWf t = true)
    (henv : EnvMatches t base l env clamped)
    (hwf_s : StateWf l.state)
    (a : Act)
    (hpts : clamped = true ∨
      (a.stamp.base < base.length ∧ (reachedOf l.state a.place).base < base.length)) :
    let ((ans, j?), ws) := (laneStepQuery t a).eval env
    let l' := l.step t base a
    ans = l.answer t base a ∧
    (match j? with | some j => l.record ++ [j] | none => l.record) = l'.record ∧
    (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) ∧
    (∀ k : LaneKey, applyEnv env ws (.lane k) = foldLaneVal t l' k) ∧
    StateWf l'.state := by
  dsimp only
  unfold laneStepQuery Line.step
  simp only [Query.eval_bind_monad, tableAnswer_eq_answer hwf_t henv hwf_s.chain a hpts]
  cases hans : l.answer t base a with
  | again v | used =>
    dsimp only
    exact ⟨rfl, rfl, fun _ h => (by cases h), henv.lane_eq, hwf_s⟩
  | judged v =>
    dsimp only
    simp only [Query.eval_bind_monad,
      eval_tableJudgingPoint henv.lane_eq hwf_s.chain,
      eval_tableActRoot henv.lane_eq hwf_s.chain]
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started
    let j : Judged := ⟨a, v, now, root⟩
    let ws0_val : List TWrite :=
      if a.idOk then
        if (env (.lane (.actHeld a.id))).isNone then
          [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
        else []
      else []
    try dsimp only
    have hws0_step : ∀ (cont : List TWrite → TQuery ((Answer × Option Judged) × List TWrite)),
        Query.eval env
          (if a.idOk = true then
             readLane (.actHeld a.id) >>= fun held? =>
               if held?.isNone = true then
                 pure [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩] >>= cont
               else pure [] >>= cont
           else pure [] >>= cont) =
        Query.eval env (cont ws0_val) := by
      intro cont
      dsimp only [ws0_val]
      cases a.idOk
      · simp
      · simp only [↓reduceIte, Query.eval_bind_monad, readLane_eq, Query.eval_read]
        by_cases hnone : (env (.lane (.actHeld a.id))).isNone = true <;> simp [hnone]
    rw [hws0_step]
    try dsimp only
    -- Establish `ws0_val` agreement with `{ state := l.state, record := l.record ++ [j] }`
    have hws0 :
        (∀ w ∈ ws0_val, ∃ lk, w.1 = TableKey.lane lk) ∧
        (∀ k : LaneKey, applyEnv env ws0_val (.lane k) =
          foldLaneVal t { state := l.state, record := l.record ++ [j] } k) := by
      dsimp only [ws0_val]
      by_cases hid : a.idOk = true
      · simp only [hid, ↓reduceIte, henv.lane_eq (.actHeld a.id), foldLaneVal]
        cases hh : l.held a.id with
        | some j0 =>
          simp only [Option.isNone, Bool.false_eq_true, ↓reduceIte]
          refine ⟨fun _ h => (by cases h), ?_⟩
          intro k
          by_cases hk : ∃ aid, k = .actHeld aid
          · rcases hk with ⟨aid, rfl⟩
            rw [applyEnv_nil, henv.lane_eq (.actHeld aid)]
            dsimp only [foldLaneVal]
            rw [held_append_singleton]
            by_cases haid : a.id = aid
            · subst haid; change l.held a.id = _; simp [hh]
            · have hne' : (a.id == aid) = false := beq_eq_false_iff_ne.mpr haid
              change l.held aid = match l.held aid with | some j0 => some j0 | none => _
              cases l.held aid <;> simp [j, hne']
          · rw [applyEnv_nil, henv.lane_eq]
            cases k with
            | actHeld aid => exact False.elim (hk ⟨aid, rfl⟩)
            | _ => rfl
        | none =>
          simp only [Option.isNone, ↓reduceIte]
          refine ⟨fun w hw => ?_, ?_⟩
          · simp only [List.mem_singleton] at hw; subst hw; exact ⟨.actHeld a.id, rfl⟩
          · intro k
            by_cases hk : ∃ aid, k = .actHeld aid
            · rcases hk with ⟨aid, rfl⟩
              dsimp only [foldLaneVal]
              rw [held_append_singleton]
              by_cases haid : aid = a.id
              · subst haid
                have hwr : applyEnv env [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
                    (.lane (.actHeld a.id)) = some j := by
                  simp [applyEnv, writeEnv]
                rw [hwr]
                change _ = match l.held a.id with | some j0 => some j0 | none => _
                simp [hh, j, hid]
              · have hne : TableKey.lane (.actHeld aid) ≠ TableKey.lane (.actHeld a.id) :=
                  fun e => haid (by cases e; rfl)
                have hwr : applyEnv env [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
                    (.lane (.actHeld aid)) = env (.lane (.actHeld aid)) := by
                  simp [applyEnv, writeEnv_ne _ _ hne]
                rw [hwr, henv.lane_eq (.actHeld aid)]
                dsimp only [foldLaneVal]
                change l.held aid = match l.held aid with | some j0 => some j0 | none => _
                have hne' : (a.id == aid) = false := beq_eq_false_iff_ne.mpr (Ne.symm haid)
                cases l.held aid <;> simp [j, hne']
            · have hne : TableKey.lane k ≠ TableKey.lane (.actHeld a.id) :=
                fun e => hk ⟨a.id, by cases e; rfl⟩
              have hwr : applyEnv env [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
                  (.lane k) = env (.lane k) := by
                simp [applyEnv, writeEnv_ne _ _ hne]
              rw [hwr, henv.lane_eq k]
              cases k with
              | actHeld aid => exact False.elim (hk ⟨aid, rfl⟩)
              | _ => rfl
      · simp only [hid, Bool.false_eq_true, ↓reduceIte]
        refine ⟨fun _ h => (by cases h), ?_⟩
        intro k
        by_cases hk : ∃ aid, k = .actHeld aid
        · rcases hk with ⟨aid, rfl⟩
          rw [applyEnv_nil, henv.lane_eq (.actHeld aid)]
          dsimp only [foldLaneVal]
          rw [held_append_singleton]
          change l.held aid = match l.held aid with | some j0 => some j0 | none => _
          cases l.held aid <;> simp [j, hid]
        · rw [applyEnv_nil, henv.lane_eq]
          cases k with
          | actHeld aid => exact False.elim (hk ⟨aid, rfl⟩)
          | _ => rfl
    rcases hws0 with ⟨hws0_lane, hws0_match⟩
    by_cases hv : (v == .taken) = true
    · simp only [hv, ↓reduceIte, Query.eval_bind_monad, Query.eval_pure_monad,
        readOverlayLane_eq, eval_readOverlay]
      try dsimp only
      have hvt : v = .taken := beq_iff_eq.mp hv
      subst hvt
      -- Show `judge t base l.state a = .taken` from `l.answer t base a = .judged .taken`
      have hjudge_taken : judge t base l.state a = .taken := by
        unfold Line.answer at hans
        by_cases h1 : (!t.idsOnce) = true
        · simp [h1] at hans; exact hans
        · simp only [h1, Bool.false_eq_true, ↓reduceIte] at hans
          by_cases h2 : (!a.idOk) = true
          · simp [h2] at hans
          · simp only [h2, Bool.false_eq_true, ↓reduceIte] at hans
            cases hh : l.held a.id with
            | some j0 =>
              rw [hh] at hans
              dsimp only at hans
              by_cases hs : (j0.act.sent == a.sent) = true <;> simp [hs] at hans
            | none =>
              rw [hh] at hans
              dsimp only at hans
              by_cases h3 : (t.causes && !l.causeOk a) = true
              · simp [h3] at hans
              · simp [h3] at hans; exact hans
      have hwf_next : StateWf (l.state.take a now) :=
        take_preserves_stateWf hwf_t hwf_s hjudge_taken
      let newIts : List Item := a.starts.map (fun st => { st with place := a.place, stamp := now })
      have hchain_new : PrefixChain (l.state.started ++ newIts) := hwf_next.chain
      have hnotEnd_new : ∀ it ∈ newIts, l.state.ended.contains it.id = false := by
        have hnd_all : ((l.state.started ++ newIts).map (·.id)).Nodup := hchain_new.nodup
        intro it hit
        cases hc : l.state.ended.contains it.id with
        | false => rfl
        | true =>
          have hm_end : it.id ∈ l.state.ended := List.contains_iff_mem.mp hc
          have hm_st : it.id ∈ l.state.started.map (·.id) := hwf_s.endedSub it.id hm_end
          have hm_new : it.id ∈ newIts.map (·.id) := List.mem_map_of_mem hit
          rw [List.map_append] at hnd_all
          have hdisj : ∀ (xs : List Id), (xs ++ newIts.map (·.id)).Nodup →
              ∀ x ∈ xs, x ∉ newIts.map (·.id) := by
            intro xs
            induction xs with
            | nil => intro _ _ h; cases h
            | cons y ys ihy =>
              intro hnd_y x hx
              simp only [List.cons_append, List.nodup_cons, List.mem_append] at hnd_y
              rcases List.mem_cons.mp hx with rfl | hxs
              · exact fun h => hnd_y.1 (Or.inr h)
              · exact ihy hnd_y.2 x hxs
          exact False.elim (hdisj (l.state.started.map (·.id)) hnd_all it.id hm_st hm_new)
      rcases foldl_pushStartWrites_matches t env ws0_val
          { state := l.state, record := l.record ++ [j] } newIts
          hws0_match hws0_lane hchain_new hnotEnd_new with ⟨hws1_lane, hws1_match⟩
      rcases foldl_pushEndWrites_matches t env _
          { state := { l.state with started := l.state.started ++ newIts },
            record := l.record ++ [j] }
          a.ends hws1_match hws1_lane hchain_new.nodup with ⟨hws2_lane, hws2_match⟩
      refine ⟨by simp, by simp, putLane_writes_lane hws2_lane, ?_, hwf_next⟩
      intro k
      cases k with
      | reached pl =>
        rw [hws2_match (.reached a.place)]
        dsimp only [foldLaneVal]
        by_cases hpl : pl = a.place
        · subst hpl
          rw [applyEnv_putLane_self, reachedOf_take]
          simp [reachedOf]
        · have hne : LaneKey.reached pl ≠ LaneKey.reached a.place :=
            fun e => hpl (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, hws2_match (.reached pl)]
          dsimp only [foldLaneVal]
          rw [reachedOf_take]
          simp [beq_eq_false_iff_ne.mpr hpl, reachedOf]
      | _ =>
        rw [applyEnv_putLane_ne _ _ _ (by intro e; cases e), hws2_match]
        rfl
    · simp only [hv, Bool.false_eq_true, ↓reduceIte, Query.eval_pure_monad]
      exact ⟨by simp, by simp, hws0_lane, hws0_match, hwf_s⟩

/-- **Single-step fusion on `TableLine`.** -/
theorem step_fusion {t : Table} {base : BaseRecord} {l : Line}
    {tl : TableLine} {bt : BaseTables} {clamped : Bool}
    (hwf_t : tableWf t = true)
    (hwf_s : StateWf l.state)
    (hmatch : MatchesFold t l tl.tables)
    (hrec : tl.record = l.record)
    (hbt : BaseMatches base bt)
    (a : Act)
    (hpts : clamped = true ∨
      (a.stamp.base < base.length ∧ (reachedOf l.state a.place).base < base.length)) :
    let (tl', ans) := tl.step t bt a clamped
    let l' := l.step t base a
    ans = l.answer t base a ∧
    tl'.record = l'.record ∧
    MatchesFold t l' tl'.tables ∧
    StateWf l'.state := by
  dsimp only
  unfold TableLine.step
  dsimp only
  have henv : EnvMatches t base l (tableEnv tl.tables bt clamped) clamped :=
    EnvMatches.of_tables clamped hmatch hbt
  have hstep := eval_laneStepQuery hwf_t henv hwf_s a hpts
  rcases hev : (laneStepQuery t a).eval (tableEnv tl.tables bt clamped) with ⟨⟨ans, j?⟩, ws⟩
  rw [hev] at hstep
  dsimp only at hstep ⊢
  rcases hstep with ⟨hans, hjrec, hlane, hval, hwf'⟩
  refine ⟨hans, ?_, ?_, hwf'⟩
  · rw [hrec]; exact hjrec
  · intro k
    rw [LaneTables.get_applyWrites tl.tables (bt.get clamped) ws hlane k]
    exact hval k

/-! ## Universal history fusion theorems -/

theorem fusion_runFrom {t : Table} {base : BaseRecord} {bt : BaseTables}
    (hwf_t : tableWf t = true) (hbt : BaseMatches base bt) :
    ∀ (h : List Act) (l : Line) (tl : TableLine),
      StateWf l.state →
      MatchesFold t l tl.tables →
      tl.record = l.record →
      let tl' := tableRunFrom t bt tl h
      let l' := h.foldl (Line.step t base) l
      tl'.record = l'.record ∧
      MatchesFold t l' tl'.tables ∧
      StateWf l'.state
  | [], l, tl, hwf_s, hmatch, hrec => ⟨hrec, hmatch, hwf_s⟩
  | a :: rest, l, tl, hwf_s, hmatch, hrec => by
    have h1 := step_fusion (clamped := true) hwf_t hwf_s hmatch hrec hbt a (Or.inl rfl)
    dsimp only at h1
    rcases h1 with ⟨_, hrec1, hmatch1, hwf1⟩
    exact fusion_runFrom hwf_t hbt rest (l.step t base a) (tl.step t bt a true).1
      hwf1 hmatch1 hrec1

/-- **Universal record fusion (`tableRun` vs. `Machine.run`).**
For every history `h : List Act`, every `BaseRecord`, every well-formed `Table`
(`Table.v3`, `Table.page`), and every `StateWf` initial state `s`, the table
store and the fold machine produce the exact same record of judged acts. -/
theorem fusion_run {t : Table} (base : BaseRecord) {s : State} (h : List Act)
    (hwf_t : tableWf t = true) (hwf_s : StateWf s) :
    (tableRun t base s h).record = (Machine.run t base s h).record := by
  have hbt := ofBaseRecord_matches base
  have hm0 := ofState_matchesFold t s hwf_s.chain
  exact (fusion_runFrom hwf_t hbt h ⟨s, []⟩ ⟨LaneTables.ofState t s, []⟩ hwf_s hm0 rfl).1

/-- **Universal verdict fusion (`tableRun` vs. `Machine.run`).** -/
theorem fusion_verdicts {t : Table} (base : BaseRecord) {s : State} (h : List Act)
    (hwf_t : tableWf t = true) (hwf_s : StateWf s) :
    (tableRun t base s h).verdicts = (Machine.run t base s h).verdicts := by
  unfold TableLine.verdicts Line.verdicts
  rw [fusion_run base h hwf_t hwf_s]

/-- **Universal table-state fusion (`MatchesFold` after every history).** -/
theorem fusion_tables {t : Table} (base : BaseRecord) {s : State} (h : List Act)
    (hwf_t : tableWf t = true) (hwf_s : StateWf s) :
    MatchesFold t (Machine.run t base s h) (tableRun t base s h).tables := by
  have hbt := ofBaseRecord_matches base
  have hm0 := ofState_matchesFold t s hwf_s.chain
  exact (fusion_runFrom hwf_t hbt h ⟨s, []⟩ ⟨LaneTables.ofState t s, []⟩ hwf_s hm0 rfl).2.1

/-- **Universal reply fusion (`tableReplies` vs. `Machine.replies`).** -/
theorem fusion_replies {t : Table} (base : BaseRecord) {s : State} (h : List Act)
    (hwf_t : tableWf t = true) (hwf_s : StateWf s) :
    tableReplies t base s h = Machine.replies t base s h := by
  unfold tableReplies tableRepliesFrom Machine.replies
  have hbt := ofBaseRecord_matches base
  have hm0 := ofState_matchesFold t s hwf_s.chain
  suffices hloop : ∀ (acts : List Act) (l : Line) (tl : TableLine) (acc : List Answer),
      StateWf l.state →
      MatchesFold t l tl.tables →
      tl.record = l.record →
      (acts.foldl (fun (p : TableLine × List Answer) a =>
        let (tl', ans) := p.1.step t (BaseTables.ofBaseRecord base) a
        (tl', p.2 ++ [ans])) (tl, acc)).2 =
      (acts.foldl (fun (x : Line × List Answer) a =>
        (x.1.step t base a, x.2 ++ [x.1.answer t base a])) (l, acc)).2 by
    exact hloop h ⟨s, []⟩ ⟨LaneTables.ofState t s, []⟩ [] hwf_s hm0 rfl
  intro acts
  induction acts with
  | nil => intros; rfl
  | cons a rest ih =>
    intro l tl acc hwf_l hmatch hrec
    have h1 := step_fusion (clamped := true) hwf_t hwf_l hmatch hrec hbt a (Or.inl rfl)
    dsimp only at h1
    rcases h1 with ⟨hans, hrec1, hmatch1, hwf1⟩
    simp only [List.foldl_cons]
    rw [hans]
    exact ih (l.step t base a) (tl.step t (BaseTables.ofBaseRecord base) a true).1
      (acc ++ [l.answer t base a]) hwf1 hmatch1 hrec1

/-! ## Base-line and incremental `BaseTables` fusion (`tableRunBase` vs. `Machine.runBase`) -/

private theorem filter_congr_mem {α : Type} {f g : α → Bool} :
    ∀ {xs : List α}, (∀ x ∈ xs, f x = g x) → xs.filter f = xs.filter g
  | [], _ => rfl
  | x :: xs, h => by
    simp only [List.filter_cons, h x (List.Mem.head _),
      filter_congr_mem (fun y hy => h y (List.Mem.tail _ hy))]

private theorem untouch_fold_standing_unchanged {t : Table} {l : Line} {tb : LaneTables}
    (hwf_s : StateWf l.state) (hmatch : MatchesFold t l tb)
    (a : Act) (now : Stamp) (rec' : List Judged) (p : Nat)
    (hnot : p ∉ touchedBasePersons tb a) :
    let l' : Line := { state := l.state.take a now, record := rec' }
    foldLaneVal t l' (.personSignedIn p) = foldLaneVal t l (.personSignedIn p) ∧
    foldLaneVal t l' (.liveKeys p) = foldLaneVal t l (.liveKeys p) ∧
    foldLaneVal t l' (.personMakers p) = foldLaneVal t l (.personMakers p) := by
  have hnot_starts : ∀ st ∈ a.starts,
      (st.kind == .key || st.kind == .vault || st.kind == .maker) = true →
      st.holder ≠ .person p := by
    intro st hst hk hhold
    apply hnot
    unfold touchedBasePersons
    rw [mem_dedupNat, List.mem_append]
    refine Or.inl (List.mem_filterMap.mpr ⟨st, hst, ?_⟩)
    simp [hk, hhold]
  have hnot_ends : ∀ it ∈ l.state.started,
      (it.kind == .key || it.kind == .maker) = true →
      it.holder = .person p →
      a.ends.contains it.id = false := by
    intro it hit hk hhold
    cases hc : a.ends.contains it.id with
    | false => rfl
    | true =>
      exfalso
      apply hnot
      unfold touchedBasePersons
      rw [mem_dedupNat, List.mem_append]
      refine Or.inr (List.mem_filterMap.mpr ⟨it.id, List.contains_iff_mem.mp hc, ?_⟩)
      have hf : tb.get (.item it.id) = some it := by
        rw [hmatch (.item it.id), foldLaneVal]
        exact find_of_mem_nodup hwf_s.chain.nodup hit
      simp [hf, hk, hhold]
  dsimp only [foldLaneVal, State.take]
  refine ⟨?_, ?_, ?_⟩
  · rw [List.any_append]
    have hnew : ((a.starts.map (fun st : Start =>
        ({ st with place := a.place, stamp := now } : Item))).any
        (fun r => r.kind == .vault && r.holder == .person p)) = false := by
      apply Bool.eq_false_iff.mpr
      intro h
      rcases List.any_eq_true.mp h with ⟨it, hit, hp_it⟩
      rcases List.mem_map.mp hit with ⟨st, hst, rfl⟩
      simp only [Bool.and_eq_true, beq_iff_eq] at hp_it
      exact hnot_starts st hst (by simp [hp_it.1]) hp_it.2
    rw [hnew, Bool.or_false]
  · rw [List.filter_append]
    have hnew : ((a.starts.map (fun st : Start =>
        ({ st with place := a.place, stamp := now } : Item))).filter
        (fun r => r.kind == .key && r.holder == .person p &&
          !(l.state.ended ++ a.ends).contains r.id)) = [] := by
      apply List.filter_eq_nil_iff.mpr
      intro it hit hp_it
      rcases List.mem_map.mp hit with ⟨st, hst, rfl⟩
      simp only [Bool.and_eq_true, beq_iff_eq] at hp_it
      exact hnot_starts st hst (by simp [hp_it.1.1]) hp_it.1.2
    rw [hnew, List.append_nil]
    congr 1
    apply filter_congr_mem
    intro r hr
    by_cases hk : (r.kind == .key && r.holder == .person p) = true
    · simp only [Bool.and_eq_true, beq_iff_eq] at hk
      have ha_not : r.id ∉ a.ends := by
        have ha_f := hnot_ends r hr (by simp [hk.1]) hk.2
        intro hm; rw [List.contains_iff_mem.mpr hm] at ha_f; cases ha_f
      simp [hk.1, hk.2, ha_not]
    · cases h1 : (r.kind == .key) <;> cases h2 : (r.holder == .person p) <;> simp_all
  · rw [List.filter_append]
    have hnew : ((a.starts.map (fun st : Start =>
        ({ st with place := a.place, stamp := now } : Item))).filter
        (fun r => r.kind == .maker && r.holder == .person p &&
          !(l.state.ended ++ a.ends).contains r.id)) = [] := by
      apply List.filter_eq_nil_iff.mpr
      intro it hit hp_it
      rcases List.mem_map.mp hit with ⟨st, hst, rfl⟩
      simp only [Bool.and_eq_true, beq_iff_eq] at hp_it
      exact hnot_starts st hst (by simp [hp_it.1.1]) hp_it.1.2
    rw [hnew, List.append_nil]
    congr 1
    apply filter_congr_mem
    intro r hr
    by_cases hk : (r.kind == .maker && r.holder == .person p) = true
    · simp only [Bool.and_eq_true, beq_iff_eq] at hk
      have ha_not : r.id ∉ a.ends := by
        have ha_f := hnot_ends r hr (by simp [hk.1]) hk.2
        intro hm; rw [List.contains_iff_mem.mpr hm] at ha_f; cases ha_f
      simp [hk.1, hk.2, ha_not]
    · cases h1 : (r.kind == .maker) <;> cases h2 : (r.holder == .person p) <;> simp_all

theorem tableBaseStep_fusion {t : Table} {l : Line} {base : BaseRecord}
    {tl : TableLine} {bt : BaseTables}
    (hwf_t : tableWf t = true)
    (hwf_s : StateWf l.state)
    (hmatch : MatchesFold t l tl.tables)
    (hrec : tl.record = l.record)
    (hbt : BaseMatches base bt)
    (hlen : 1 ≤ base.length)
    (hlast : base.getD (base.length - 1) {} = policyOf l.state)
    (a : Act) :
    let (tl', bt') := tableBaseStep t (tl, bt) a
    let (l', base') := baseStep t (l, base) a
    tl'.record = l'.record ∧
    MatchesFold t l' tl'.tables ∧
    StateWf l'.state ∧
    BaseMatches base' bt' ∧
    1 ≤ base'.length ∧
    base'.getD (base'.length - 1) {} = policyOf l'.state := by
  dsimp only
  unfold tableBaseStep baseStep
  dsimp only
  rw [hbt.tip_eq]
  let a' := if t.baseAtOwnPosition then
      { a with stamp := { a.stamp with base := base.length } }
    else a
  have h1 := step_fusion (clamped := true) hwf_t hwf_s hmatch hrec hbt a' (Or.inl rfl)
  dsimp only at h1
  rcases h1 with ⟨_, hrec', hmatch', hwf'⟩
  let l' := l.step t base a'
  let tl' := (tl.step t bt a' true).1
  have hbm' : BaseMatches (base ++ [policyOf l'.state])
      (bt.pushSnapshot tl'.tables
        (dedupNat (touchedBasePersons tl.tables a' ++ touchedBasePersons tl'.tables a'))) := by
    refine pushSnapshot_matches t base bt l' tl'.tables _
      hbt hmatch' hwf'.chain.nodup (nodup_dedupNat _) ?_
    intro p hp
    have hne0 : base.length ≠ 0 := by omega
    simp only [hne0, ↓reduceIte, hlast]
    have hnot_pre : p ∉ touchedBasePersons tl.tables a' := fun hm =>
      hp (mem_dedupNat.mpr (List.mem_append_left _ hm))
    rw [← extractPersonStanding_eq t l' tl'.tables p hmatch',
        ← extractPersonStanding_eq t l tl.tables p hmatch]
    unfold extractPersonStanding
    rw [hmatch' (.personSignedIn p), hmatch' (.liveKeys p), hmatch' (.personMakers p),
        hmatch (.personSignedIn p), hmatch (.liveKeys p), hmatch (.personMakers p)]
    unfold Line.step
    cases l.answer t base a' with
    | again _ | used => rfl
    | judged v =>
      dsimp only
      cases v == .taken
      · simp [foldLaneVal]
      · simp only [↓reduceIte]
        rcases untouch_fold_standing_unchanged hwf_s hmatch a'
          (judgingPoint t l.state a')
          (l.record ++ [⟨a', v, judgingPoint t l.state a', actRoot a' l.state.started⟩])
          p hnot_pre with ⟨h1_eq, h2_eq, h3_eq⟩
        rw [h1_eq, h2_eq, h3_eq]
  have hlen' : 1 ≤ (base ++ [policyOf l'.state]).length := by simp
  have hlast' :
      (base ++ [policyOf l'.state]).getD ((base ++ [policyOf l'.state]).length - 1) {} =
        policyOf l'.state := by
    simp [List.getD]
  exact ⟨hrec', hmatch', hwf', hbm', hlen', hlast'⟩

/-- **Universal Base fusion (`tableRunBase` vs. `Machine.runBase`).**
For every history `h : List Act` of Base acts, `tableRunBase` produces the exact
same Base record as `Machine.runBase`, its `LaneTables` match `foldLaneVal`, and
its incremental `BaseTables` changelog snapshots match every historical base
point of `(Machine.runBase t s h).2`. -/
theorem fusion_runBase {t : Table} {s : State} (h : List Act)
    (hwf_t : tableWf t = true) (hwf_s : StateWf s) :
    (tableRunBase t s h).1.record = (Machine.runBase t s h).1.record ∧
    MatchesFold t (Machine.runBase t s h).1 (tableRunBase t s h).1.tables ∧
    BaseMatches (Machine.runBase t s h).2 (tableRunBase t s h).2 := by
  unfold tableRunBase Machine.runBase
  rcases tableInitBase_matches t s hwf_s.chain with ⟨hm0, hrec0, hbt0⟩
  suffices hloop : ∀ (acts : List Act) (l : Line) (base : BaseRecord)
      (tl : TableLine) (bt : BaseTables),
      StateWf l.state →
      MatchesFold t l tl.tables →
      tl.record = l.record →
      BaseMatches base bt →
      1 ≤ base.length →
      base.getD (base.length - 1) {} = policyOf l.state →
      let (tl', bt') := acts.foldl (tableBaseStep t) (tl, bt)
      let (l', base') := acts.foldl (baseStep t) (l, base)
      tl'.record = l'.record ∧
      MatchesFold t l' tl'.tables ∧
      BaseMatches base' bt' by
    exact hloop h ⟨s, []⟩ [policyOf s] (tableInitBase t s).1 (tableInitBase t s).2
      hwf_s hm0 hrec0 hbt0 (by simp) rfl
  intro acts
  induction acts with
  | nil =>
    intro l base tl bt _ hm hrec hbt _ _
    exact ⟨hrec, hm, hbt⟩
  | cons a rest ih =>
    intro l base tl bt hwf_l hm hrec hbt hlen hlast
    have hstep := tableBaseStep_fusion hwf_t hwf_l hm hrec hbt hlen hlast a
    dsimp only at hstep
    rcases hstep with ⟨hrec1, hm1, hwf1, hbt1, hlen1, hlast1⟩
    exact ih (baseStep t (l, base) a).1 (baseStep t (l, base) a).2
      (tableBaseStep t (tl, bt) a).1 (tableBaseStep t (tl, bt) a).2
      hwf1 hm1 hrec1 hbt1 hlen1 hlast1

/-! ### Specialized zero-hypothesis corollaries for `Table.v3` and `Table.page` from `{}` -/

theorem fusion_run_v3_empty (base : BaseRecord) (h : List Act) :
    (tableRun Table.v3 base {} h).record = (Machine.run Table.v3 base {} h).record :=
  fusion_run base h wf_v3 StateWf.empty

theorem fusion_replies_v3_empty (base : BaseRecord) (h : List Act) :
    tableReplies Table.v3 base {} h = Machine.replies Table.v3 base {} h :=
  fusion_replies base h wf_v3 StateWf.empty

theorem fusion_runBase_v3_empty (h : List Act) :
    (tableRunBase Table.v3 {} h).1.record = (Machine.runBase Table.v3 {} h).1.record ∧
    MatchesFold Table.v3 (Machine.runBase Table.v3 {} h).1 (tableRunBase Table.v3 {} h).1.tables ∧
    BaseMatches (Machine.runBase Table.v3 {} h).2 (tableRunBase Table.v3 {} h).2 :=
  fusion_runBase h wf_v3 StateWf.empty

theorem fusion_run_page_empty (base : BaseRecord) (h : List Act) :
    (tableRun Table.page base {} h).record = (Machine.run Table.page base {} h).record :=
  fusion_run base h wf_page StateWf.empty

end Fusion
