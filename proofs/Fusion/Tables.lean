import Machine.Core
import Fusion.Query

/-!
# The table store

A computable point-keyed table store for the machine of `Machine/Core.lean`,
built on `Fusion.Query` so that every row read and row write of a step is
tracked by key.

## Tables and keys

- `LaneKey` names each row of a line's tables:
  - `actHeld aid` — the line's record of judged act ids (law 54);
  - `item i` — a started item by its id;
  - `itemMeta i` — `(rootHolder, chainLength)` fixed when `i` starts;
  - `ended i` — whether `i` has been ended;
  - `reached pl` — the stamp `pl` has reached (law 7);
  - `slotLatest k pl sl` — the latest item id of a slot;
  - `rowReplaced pl sl i` and `cellLive pl sl` — per-cell conflict state for
    `:replaces` under `.notReplaced` and `.allLive` (law 39);
  - `rowCount pl`, `limit pl`, `rules pl` — per-place row count, limit and
    active stored rules;
  - `quota who pl` — count of items started at `pl` by root person `who`
    (law 43);
  - `firstLane`, `ownerState`, `liveOwnerships` — fixed-path control rows;
  - `challenge p` — earliest open challenge timestamp against owner `p`
    (law 21);
  - `everHadKey p`, `liveKeys p`, `personSignedIn p`, `personMakers p`,
    `baseWays`, `baseMaxLends`, `baseCap`, `baseGlobalRules`,
    `baseLanesByRight` — base rows;
  - `partyOwners who`, `rightsByHolderPart who part` — live ownerships and
    non-ended part rights by holder.
- `BaseKey` names historical snapshots of the base by point `pt`:
  - `policy pt` — person-independent policy scalars at `pt` (law 9);
  - `person pt p` — standing, keys, and lane-making rights of person `p` at
    `pt` (law 3).

## What "bounded" means

- `actSize a` counts the syntactic entries of `a` (1 + starts + ends +
  standsOn + proposed owner seats + voice-named entries).
- `stepReads` and `stepWrites` are the exact dynamic lists of point reads and
  point writes executed by `laneStepQuery`; `stepWork = stepReads.length +
  stepWrites.length`.
- `ActBounded` states that `stepWork` is bounded by a function of `actSize a`
  alone, independent of history length.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

/-! ## Overlay helpers for single-step write batching -/

/-- Latest pending value written to `k` in `ws`, if any. -/
def latestPending [DecidableEq K] {V : K → Type} :
    List (RowWrite K V) → (k : K) → Option (V k)
  | [], _ => none
  | w :: rest, k =>
    match latestPending rest k with
    | some v => some v
    | none => if h : k = w.1 then some (h ▸ w.2) else none

theorem applyEnv_eq_latestPending [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws : List (RowWrite K V)) (k : K) :
    applyEnv env ws k = (latestPending ws k).getD (env k) := by
  induction ws generalizing env with
  | nil => rfl
  | cons w rest ih =>
    rw [applyEnv_cons, ih (writeEnv env w)]
    simp only [latestPending]
    cases latestPending rest k with
    | some v => rfl
    | none =>
      by_cases h : k = w.1
      · subst h; simp [writeEnv]
      · simp [writeEnv, h]

/-- Read a row through pending writes `ws`, querying the store only if `k` has
not been written yet in this step. -/
def readOverlay [DecidableEq K] {V : K → Type}
    (ws : List (RowWrite K V)) (k : K) : Query K V (V k) :=
  match latestPending ws k with
  | some v => pure v
  | none => Query.read k

@[simp] theorem eval_readOverlay [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws : List (RowWrite K V)) (k : K) :
    (readOverlay ws k).eval env = applyEnv env ws k := by
  unfold readOverlay
  rw [applyEnv_eq_latestPending]
  cases latestPending ws k <;> rfl

/-- Record a write to `k`, replacing any earlier write to `k` in `ws` so each
modified key appears at most once in `ws`. -/
def putWrite [DecidableEq K] {V : K → Type}
    (ws : List (RowWrite K V)) (k : K) (v : V k) : List (RowWrite K V) :=
  ws.filter (fun w => !(w.1 == k)) ++ [⟨k, v⟩]

theorem latestPending_append [DecidableEq K] {V : K → Type}
    (ws₁ ws₂ : List (RowWrite K V)) (k : K) :
    latestPending (ws₁ ++ ws₂) k = (latestPending ws₂ k).orElse (fun _ => latestPending ws₁ k) := by
  induction ws₁ with
  | nil =>
    simp only [List.nil_append, latestPending]
    cases latestPending ws₂ k <;> rfl
  | cons w rest ih =>
    simp only [List.cons_append, latestPending, ih]
    cases latestPending ws₂ k with
    | some v => rfl
    | none =>
      cases latestPending rest k <;> rfl

theorem latestPending_filter_ne [DecidableEq K] {V : K → Type}
    (ws : List (RowWrite K V)) {k k' : K} (hne : k' ≠ k) :
    latestPending (ws.filter (fun w => !(w.1 == k))) k' = latestPending ws k' := by
  induction ws with
  | nil => rfl
  | cons w rest ih =>
    by_cases hw : w.1 = k
    · have hfb : (!(w.1 == k)) = false := by simp [hw]
      simp only [List.filter, hfb, ih]
      have hne' : k' ≠ w.1 := hw ▸ hne
      simp only [latestPending]
      cases latestPending rest k' with
      | some v => rfl
      | none => simp [hne']
    · have hfb : (!(w.1 == k)) = true := by simp [beq_eq_false_iff_ne.mpr hw]
      simp only [List.filter, hfb, latestPending, ih]

theorem applyEnv_putWrite [DecidableEq K] {V : K → Type}
    (env : (k : K) → V k) (ws : List (RowWrite K V)) (k : K) (v : V k) :
    ∀ k', applyEnv env (putWrite ws k v) k' = writeEnv (applyEnv env ws) ⟨k, v⟩ k' := by
  intro k'
  rw [applyEnv_eq_latestPending]
  unfold putWrite
  rw [latestPending_append]
  by_cases hk : k' = k
  · subst hk
    simp [latestPending]
  · have hlast : latestPending [ (⟨k, v⟩ : RowWrite K V) ] k' = none := by
      simp [latestPending, hk]
    rw [hlast, latestPending_filter_ne ws hk]
    simp [Option.orElse, writeEnv_ne _ v hk, ← applyEnv_eq_latestPending]

theorem mem_putWrite_keys [DecidableEq K] {V : K → Type}
    (ws : List (RowWrite K V)) (k : K) (v : V k) {k' : K}
    (h : k' ∈ (putWrite ws k v).map (·.1)) :
    k' = k ∨ k' ∈ ws.map (·.1) := by
  unfold putWrite at h
  rw [List.map_append, List.mem_append] at h
  rcases h with h1 | h2
  · rw [List.mem_map] at h1
    obtain ⟨w, hw, rfl⟩ := h1
    exact Or.inr (List.mem_map_of_mem (List.mem_filter.mp hw).1)
  · simp only [List.map, List.mem_singleton] at h2
    exact Or.inl h2

theorem length_putWrite_le [DecidableEq K] {V : K → Type}
    (ws : List (RowWrite K V)) (k : K) (v : V k) :
    (putWrite ws k v).length ≤ ws.length + 1 := by
  unfold putWrite
  rw [List.length_append, List.length_singleton]
  exact Nat.add_le_add_right (List.length_filter_le _ ws) 1

/-! ## Query combinators over lists -/

def mapQuery {K : Type} {V : K → Type} {α β : Type}
    (f : α → Query K V β) : List α → Query K V (List β)
  | [] => pure []
  | x :: xs => do
    let y ← f x
    let ys ← mapQuery f xs
    pure (y :: ys)

def filterMapQuery {K : Type} {V : K → Type} {α β : Type}
    (f : α → Query K V (Option β)) : List α → Query K V (List β)
  | [] => pure []
  | x :: xs => do
    let y? ← f x
    let ys ← filterMapQuery f xs
    match y? with
    | some y => pure (y :: ys)
    | none => pure ys

def allQuery {K : Type} {V : K → Type} {α : Type}
    (f : α → Query K V Bool) : List α → Query K V Bool
  | [] => pure true
  | x :: xs => do
    let b ← f x
    if b then allQuery f xs else pure false

def anyQuery {K : Type} {V : K → Type} {α : Type}
    (f : α → Query K V Bool) : List α → Query K V Bool
  | [] => pure false
  | x :: xs => do
    let b ← f x
    if b then pure true else anyQuery f xs

def foldlQuery {K : Type} {V : K → Type} {α β : Type}
    (f : β → α → Query K V β) (init : β) : List α → Query K V β
  | [] => pure init
  | x :: xs => do
    let acc ← f init x
    foldlQuery f acc xs

/-! ## Cell state and Base row shapes -/

/-- 3-state summary of `liveRows` in one `(place, slot)` cell for `.allLive`. -/
inductive CellState where
  | empty
  | single (id : Id)
  | conflict
deriving DecidableEq, Repr, Inhabited

def CellState.push (cs : CellState) (id : Id) (hasReplaces : Bool) : CellState :=
  if hasReplaces then .single id
  else match cs with
    | .empty => .single id
    | _ => .conflict

/-- Person-independent policy scalars of the base at a base point (law 9). -/
structure PolicyScalars where
  ways : List Nat := []
  maxLends : Option Nat := none
  cap : Option Nat := none
  globalRules : List Rule := []
  lanesByRight : Bool := false
deriving DecidableEq, Repr, Inhabited

/-- One person's standing, keys, and lane-making rights in the base at a base
point (laws 3, 16, 32, 55, 56). -/
structure PersonStanding where
  signedIn : Bool := false
  keys : List Nat := []
  makersFor : List Party := []
deriving DecidableEq, Repr, Inhabited

def PolicyScalars.ofPolicy (pol : Policy) : PolicyScalars :=
  { ways := pol.ways,
    maxLends := pol.maxLends,
    cap := pol.cap,
    globalRules := pol.globalRules,
    lanesByRight := pol.lanesByRight }

def PersonStanding.ofPolicy (pol : Policy) (p : Nat) : PersonStanding :=
  { signedIn := pol.signedIn.contains p,
    keys := (pol.keys.filter (fun k => k.1 == p)).map (·.2),
    makersFor := (pol.makers.filter (fun m => m.2.2 == p)).map (·.2.1) }

/-! ## Keys and row types -/

/-- Row keys of one line's tables. -/
inductive LaneKey where
  | actHeld (aid : ActId)
  | item (i : Id)
  | itemMeta (i : Id)
  | ended (i : Id)
  | reached (pl : Place)
  | slotLatest (k : Kind) (pl : Place) (sl : Option (Nat × Nat))
  | rowReplaced (pl : Place) (sl : Option (Nat × Nat)) (i : Id)
  | cellLive (pl : Place) (sl : Option (Nat × Nat))
  | rowCount (pl : Place)
  | limit (pl : Place)
  | rules (pl : Place)
  | quota (who : Party) (pl : Place)
  | firstLane
  | ownerState
  | liveOwnerships
  | challenge (p : Nat)
  | everHadKey (p : Nat)
  | liveKeys (p : Nat)
  | partyOwners (who : Party)
  | rightsByHolderPart (who : Party) (part : Nat)
  -- Base-line incremental projection rows
  | baseWays
  | baseMaxLends
  | baseCap
  | baseGlobalRules
  | baseLanesByRight
  | personSignedIn (p : Nat)
  | personMakers (p : Nat)
deriving DecidableEq, Repr

/-- Value type of each `LaneKey`. -/
abbrev LaneVal : LaneKey → Type
  | .actHeld _ => Option Judged
  | .item _ => Option Item
  | .itemMeta _ => Option (Party × Nat)
  | .ended _ => Bool
  | .reached _ => Stamp
  | .slotLatest _ _ _ => Option Id
  | .rowReplaced _ _ _ => Bool
  | .cellLive _ _ => CellState
  | .rowCount _ => Nat
  | .limit _ => Option Nat
  | .rules _ => List (Option (Nat × Nat) × Option Rule)
  | .quota _ _ => Nat
  | .firstLane => Option Id
  | .ownerState => Option Item
  | .liveOwnerships => List Item
  | .challenge _ => Option Nat
  | .everHadKey _ => Bool
  | .liveKeys _ => List (Id × Option Nat)
  | .partyOwners _ => List Id
  | .rightsByHolderPart _ _ => List Id
  | .baseWays => List (Id × Nat)
  | .baseMaxLends => Option Nat
  | .baseCap => Option Nat
  | .baseGlobalRules => List ((Place × Option (Nat × Nat)) × Option Rule)
  | .baseLanesByRight => Bool
  | .personSignedIn _ => Bool
  | .personMakers _ => List Id

/-- Historical base point-read keys. -/
inductive BaseKey where
  | policy (pt : Nat)
  | person (pt : Nat) (p : Nat)
deriving DecidableEq, Repr

abbrev BaseVal : BaseKey → Type
  | .policy _ => PolicyScalars
  | .person _ _ => PersonStanding

/-- Combined key space seen by one line's step (its own mutable `LaneKey`s plus
read-only `BaseKey`s). -/
inductive TableKey where
  | lane (k : LaneKey)
  | base (k : BaseKey)
deriving DecidableEq, Repr

abbrev TableVal : TableKey → Type
  | .lane k => LaneVal k
  | .base k => BaseVal k

/-! ## Computable table structures -/

/-- Concrete finite tables of one line. -/
structure LaneTables where
  actHeld : AssocMap ActId Judged := []
  items : AssocMap Id Item := []
  itemMeta : AssocMap Id (Party × Nat) := []
  ended : AssocMap Id Bool := []
  reached : AssocMap Place Stamp := []
  slotLatest : AssocMap (Kind × Place × Option (Nat × Nat)) Id := []
  rowReplaced : AssocMap (Place × Option (Nat × Nat) × Id) Bool := []
  cellLive : AssocMap (Place × Option (Nat × Nat)) CellState := []
  rowCount : AssocMap Place Nat := []
  limit : AssocMap Place (Option Nat) := []
  rules : AssocMap Place (List (Option (Nat × Nat) × Option Rule)) := []
  quota : AssocMap (Party × Place) Nat := []
  firstLane : Option Id := none
  ownerState : Option Item := none
  liveOwnerships : List Item := []
  challenge : AssocMap Nat (Option Nat) := []
  everHadKey : AssocMap Nat Bool := []
  liveKeys : AssocMap Nat (List (Id × Option Nat)) := []
  partyOwners : AssocMap Party (List Id) := []
  rightsByHolderPart : AssocMap (Party × Nat) (List Id) := []
  baseWays : List (Id × Nat) := []
  baseMaxLends : Option Nat := none
  baseCap : Option Nat := none
  baseGlobalRules : List ((Place × Option (Nat × Nat)) × Option Rule) := []
  baseLanesByRight : Bool := false
  personSignedIn : AssocMap Nat Bool := []
  personMakers : AssocMap Nat (List Id) := []
deriving DecidableEq, Repr, Inhabited

def LaneTables.get (tb : LaneTables) : (k : LaneKey) → LaneVal k
  | .actHeld aid => tb.actHeld.get? aid
  | .item i => tb.items.get? i
  | .itemMeta i => tb.itemMeta.get? i
  | .ended i => tb.ended.getD i false
  | .reached pl => tb.reached.getD pl {}
  | .slotLatest k pl sl => tb.slotLatest.get? (k, pl, sl)
  | .rowReplaced pl sl i => tb.rowReplaced.getD (pl, sl, i) false
  | .cellLive pl sl => tb.cellLive.getD (pl, sl) .empty
  | .rowCount pl => tb.rowCount.getD pl 0
  | .limit pl => tb.limit.getD pl none
  | .rules pl => tb.rules.getD pl []
  | .quota who pl => tb.quota.getD (who, pl) 0
  | .firstLane => tb.firstLane
  | .ownerState => tb.ownerState
  | .liveOwnerships => tb.liveOwnerships
  | .challenge p => tb.challenge.getD p none
  | .everHadKey p => tb.everHadKey.getD p false
  | .liveKeys p => tb.liveKeys.getD p []
  | .partyOwners who => tb.partyOwners.getD who []
  | .rightsByHolderPart who part => tb.rightsByHolderPart.getD (who, part) []
  | .baseWays => tb.baseWays
  | .baseMaxLends => tb.baseMaxLends
  | .baseCap => tb.baseCap
  | .baseGlobalRules => tb.baseGlobalRules
  | .baseLanesByRight => tb.baseLanesByRight
  | .personSignedIn p => tb.personSignedIn.getD p false
  | .personMakers p => tb.personMakers.getD p []

private def putOptMap [DecidableEq K] (m : AssocMap K V) (k : K) : Option V → AssocMap K V
  | some v => m.put k v
  | none => m.filter (fun e => !decide (e.1 = k))

private theorem get?_putOptMap_self [DecidableEq K] (m : AssocMap K V) (k : K) (v : Option V) :
    (putOptMap m k v).get? k = v := by
  cases v with
  | some val => exact AssocMap.get?_put_self m k val
  | none =>
    unfold putOptMap AssocMap.get?
    rw [List.find?_filter]
    suffices h : List.find? (fun x : K × V => (!decide (x.1 = k)) && decide (x.1 = k)) m = none by
      exact congrArg (Option.map (·.2)) h
    rw [List.find?_eq_none]
    intro x _
    by_cases hx : x.1 = k <;> simp [hx]

private theorem get?_putOptMap_ne [DecidableEq K] (m : AssocMap K V) {k k' : K}
    (v : Option V) (hne : k' ≠ k) :
    (putOptMap m k v).get? k' = m.get? k' := by
  cases v with
  | some val => exact AssocMap.get?_put_ne m val hne
  | none =>
    unfold putOptMap AssocMap.get?
    rw [List.find?_filter]
    have hpred : (fun a : K × V => (!decide (a.1 = k)) && decide (a.1 = k')) =
        (fun e => decide (e.1 = k')) := by
      funext e
      by_cases he : e.1 = k'
      · simp [he, hne]
      · simp [he]
    exact congrArg (Option.map (·.2)) (congrArg (fun p => m.find? p) hpred)

def LaneTables.put (tb : LaneTables) : (k : LaneKey) → LaneVal k → LaneTables
  | .actHeld aid, v => { tb with actHeld := putOptMap tb.actHeld aid v }
  | .item i, v => { tb with items := putOptMap tb.items i v }
  | .itemMeta i, v => { tb with itemMeta := putOptMap tb.itemMeta i v }
  | .ended i, v => { tb with ended := tb.ended.put i v }
  | .reached pl, v => { tb with reached := tb.reached.put pl v }
  | .slotLatest k pl sl, v => { tb with slotLatest := putOptMap tb.slotLatest (k, pl, sl) v }
  | .rowReplaced pl sl i, v => { tb with rowReplaced := tb.rowReplaced.put (pl, sl, i) v }
  | .cellLive pl sl, v => { tb with cellLive := tb.cellLive.put (pl, sl) v }
  | .rowCount pl, v => { tb with rowCount := tb.rowCount.put pl v }
  | .limit pl, v => { tb with limit := tb.limit.put pl v }
  | .rules pl, v => { tb with rules := tb.rules.put pl v }
  | .quota who pl, v => { tb with quota := tb.quota.put (who, pl) v }
  | .firstLane, v => { tb with firstLane := v }
  | .ownerState, v => { tb with ownerState := v }
  | .liveOwnerships, v => { tb with liveOwnerships := v }
  | .challenge p, v => { tb with challenge := tb.challenge.put p v }
  | .everHadKey p, v => { tb with everHadKey := tb.everHadKey.put p v }
  | .liveKeys p, v => { tb with liveKeys := tb.liveKeys.put p v }
  | .partyOwners who, v => { tb with partyOwners := tb.partyOwners.put who v }
  | .rightsByHolderPart who part, v =>
      { tb with rightsByHolderPart := tb.rightsByHolderPart.put (who, part) v }
  | .baseWays, v => { tb with baseWays := v }
  | .baseMaxLends, v => { tb with baseMaxLends := v }
  | .baseCap, v => { tb with baseCap := v }
  | .baseGlobalRules, v => { tb with baseGlobalRules := v }
  | .baseLanesByRight, v => { tb with baseLanesByRight := v }
  | .personSignedIn p, v => { tb with personSignedIn := tb.personSignedIn.put p v }
  | .personMakers p, v => { tb with personMakers := tb.personMakers.put p v }

theorem LaneTables.get_put_self (tb : LaneTables) (k : LaneKey) (v : LaneVal k) :
    (tb.put k v).get k = v := by
  cases k <;> simp [LaneTables.put, LaneTables.get, get?_putOptMap_self, AssocMap.getD_put_self]

theorem LaneTables.get_put_ne (tb : LaneTables) {k k' : LaneKey} (v : LaneVal k)
    (hne : k' ≠ k) :
    (tb.put k v).get k' = tb.get k' := by
  cases k <;> cases k' <;> try rfl
  all_goals
    simp only [LaneTables.put, LaneTables.get]
    first
    | exact get?_putOptMap_ne _ v (fun h => hne (by cases h; rfl))
    | exact AssocMap.getD_put_ne _ v _ (fun h => hne (by cases h; rfl))
    | exact False.elim (hne rfl)

def LaneTables.applyWrites (tb : LaneTables) (ws : List (RowWrite TableKey TableVal)) :
    LaneTables :=
  ws.foldl (fun acc w =>
    match w with
    | ⟨TableKey.lane k, v⟩ => acc.put k v
    | ⟨TableKey.base _, _⟩ => acc) tb

@[simp] theorem LaneTables.applyWrites_nil (tb : LaneTables) :
    tb.applyWrites [] = tb := rfl

@[simp] theorem LaneTables.applyWrites_cons_lane (tb : LaneTables) (lk : LaneKey)
    (tv : LaneVal lk) (rest : List (RowWrite TableKey TableVal)) :
    tb.applyWrites (⟨TableKey.lane lk, tv⟩ :: rest) = (tb.put lk tv).applyWrites rest := rfl

theorem LaneTables.get_applyWrites (tb : LaneTables) (baseEnv : (k : BaseKey) → BaseVal k)
    (ws : List (RowWrite TableKey TableVal))
    (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ k, (tb.applyWrites ws).get k =
      applyEnv (fun
        | TableKey.lane lk => tb.get lk
        | TableKey.base bk => baseEnv bk) ws (TableKey.lane k) := by
  induction ws generalizing tb with
  | nil => intro _; rfl
  | cons w rest ih =>
    intro k
    have hw := hlane w (List.Mem.head _)
    have hrest : ∀ w' ∈ rest, ∃ lk, w'.1 = TableKey.lane lk :=
      fun w' hw' => hlane w' (List.Mem.tail _ hw')
    rcases w with ⟨tk, tv⟩
    rcases hw with ⟨lk, htk⟩
    cases htk
    rw [LaneTables.applyWrites_cons_lane, applyEnv_cons, ih (tb.put lk tv) hrest k]
    have hfun : (fun
        | TableKey.lane lk' => (tb.put lk tv).get lk'
        | TableKey.base bk => baseEnv bk) =
      writeEnv (fun
        | TableKey.lane lk' => tb.get lk'
        | TableKey.base bk => baseEnv bk) ⟨TableKey.lane lk, tv⟩ := by
      funext key
      cases key with
      | lane lk' =>
        by_cases h : lk' = lk
        · subst h; simp [LaneTables.get_put_self]
        · have hne : TableKey.lane lk' ≠ TableKey.lane lk := fun e => h (by cases e; rfl)
          simp [LaneTables.get_put_ne tb tv h, writeEnv_ne _ tv hne]
      | base bk =>
        simp [writeEnv]
    rw [hfun]

/-! ## Incremental Base historical tables (with per-person changelogs) -/

/-- Historical Base tables: policy scalars per base point `pt`, and per-person
revision lists `List (Nat × PersonStanding)` so a Base act modifies only the
persons it touches (law 9) while answering `(pt, p)` by taking the latest
revision `≤ pt`. -/
structure BaseTables where
  tip : Nat := 0
  policies : AssocMap Nat PolicyScalars := []
  personRevs : AssocMap Nat (List (Nat × PersonStanding)) := []
deriving DecidableEq, Repr, Inhabited

/-- Latest entry in a revision list stamped at or before `pt`. -/
def latestAtOrBefore {α : Type} (d : α) (pt : Nat) (revs : List (Nat × α)) : α :=
  match (revs.filter (fun r => r.1 ≤ pt)).getLast? with
  | some e => e.2
  | none => d

/-- Point lookup of `BaseKey` against `BaseTables`. When `clamped = true`
(single-line mode against a fixed `BaseRecord`), points past `tip - 1` clamp to
`tip - 1` just as `BaseRecord.at` does; when `clamped = false` (multi-line
interleaving mode where law 5 guarantees `pt < tip`), `pt` is read directly
without reading `tip`. -/
def BaseTables.get (bt : BaseTables) (clamped : Bool) : (k : BaseKey) → BaseVal k
  | .policy pt =>
    if clamped && bt.tip == 0 then {}
    else
      let q := if clamped then min pt (bt.tip - 1) else pt
      bt.policies.getD q {}
  | .person pt p =>
    if clamped && bt.tip == 0 then {}
    else
      let q := if clamped then min pt (bt.tip - 1) else pt
      latestAtOrBefore {} q (bt.personRevs.getD p [])

/-- Deduplicate a list of `Nat`s while preserving membership (`x ∈ dedupNat xs ↔ x ∈ xs`). -/
def dedupNat : List Nat → List Nat
  | [] => []
  | x :: xs => if xs.contains x then dedupNat xs else x :: dedupNat xs

theorem mem_dedupNat {x : Nat} : ∀ {xs : List Nat}, x ∈ dedupNat xs ↔ x ∈ xs
  | [] => Iff.rfl
  | y :: ys => by
    simp only [dedupNat]
    by_cases h : ys.contains y = true
    · simp only [h, ↓reduceIte, mem_dedupNat, List.mem_cons]
      have hy : y ∈ ys := List.contains_iff_mem.mp h
      exact ⟨Or.inr, fun | Or.inl rfl => hy | Or.inr hm => hm⟩
    · simp only [h, Bool.false_eq_true, ↓reduceIte, List.mem_cons, mem_dedupNat]

/-- Append an explicit `Policy` snapshot at `bt.tip` (used when loading an
arbitrary `BaseRecord`). -/
def BaseTables.pushPolicy (bt : BaseTables) (pol : Policy) : BaseTables :=
  let pt := bt.tip
  let pols' := bt.policies.put pt (PolicyScalars.ofPolicy pol)
  let persons := dedupNat (pol.signedIn ++ pol.keys.map (·.1) ++ pol.makers.map (·.2.2))
  let pRevs' := persons.foldl (fun m p =>
    let prev := m.getD p []
    m.put p (prev ++ [(pt, PersonStanding.ofPolicy pol p)])) bt.personRevs
  { tip := pt + 1, policies := pols', personRevs := pRevs' }

/-- Build `BaseTables` from an existing `BaseRecord` (for arbitrary initial
fixed `base` inputs). Includes every person mentioned anywhere in `base` so
synthetic `BaseRecord`s that drop a person at a later index still record her
cleared standing at that index. -/
def BaseTables.ofBaseRecord (base : BaseRecord) : BaseTables :=
  let allPersons := dedupNat (base.flatMap (fun pol =>
    pol.signedIn ++ pol.keys.map (·.1) ++ pol.makers.map (·.2.2)))
  base.foldl (fun bt pol =>
    let pt := bt.tip
    let pols' := bt.policies.put pt (PolicyScalars.ofPolicy pol)
    let pRevs' := allPersons.foldl (fun m p =>
      let prev := m.getD p []
      m.put p (prev ++ [(pt, PersonStanding.ofPolicy pol p)])) bt.personRevs
    { tip := pt + 1, policies := pols', personRevs := pRevs' }) {}

/-! ## The table step as a `Query TableKey TableVal` computation -/

abbrev TQuery := Query TableKey TableVal
abbrev TWrite := RowWrite TableKey TableVal

def readLane (k : LaneKey) : TQuery (LaneVal k) :=
  Query.read (TableKey.lane k)

def readBase (k : BaseKey) : TQuery (BaseVal k) :=
  Query.read (TableKey.base k)

def readOverlayLane (ws : List TWrite) (k : LaneKey) : TQuery (LaneVal k) :=
  readOverlay ws (TableKey.lane k)

def putLane (ws : List TWrite) (k : LaneKey) (v : LaneVal k) : List TWrite :=
  putWrite ws (TableKey.lane k) v

/-- Walk a hanging chain in the table store using bounded item-depth fuel. -/
def walkChainLive : Nat → Id → TQuery Bool
  | 0, _ => pure false
  | fuel + 1, curr => do
    let cit? ← readLane (.item curr)
    match cit? with
    | none => pure false
    | some cit =>
      let isEnd ← readLane (.ended curr)
      if isEnd then pure false
      else if !cit.hangs then pure true
      else
        match cit.src with
        | some j => walkChainLive fuel j
        | none => pure false

/-- Table-store `stands`: slot items check `slotLatest`; others check
`walkChainLive` bounded by the item's recorded depth + 1. -/
def tableStands (i : Id) : TQuery Bool := do
  let it? ← readLane (.item i)
  match it? with
  | none => pure false
  | some it =>
    if it.slot.isSome then
      let lat ← readLane (.slotLatest it.kind it.place it.slot)
      pure (lat == some it.id)
    else
      let meta? ← readLane (.itemMeta i)
      let fuel := (meta?.map (·.2)).getD 0 + 1
      walkChainLive fuel i

def tableRootHolder (i : Id) : TQuery (Option Party) := do
  let meta? ← readLane (.itemMeta i)
  pure (meta?.map (·.1))

def tableChainLength (i : Id) : TQuery Nat := do
  let meta? ← readLane (.itemMeta i)
  pure ((meta?.map (·.2)).getD 0)

def walkLenderAbove (who : Party) : Nat → Id → TQuery Bool
  | 0, _ => pure false
  | fuel + 1, curr => do
    let it? ← readLane (.item curr)
    match it? with
    | none => pure false
    | some it =>
      if !it.hangs then pure false
      else
        match it.src with
        | none => pure false
        | some j =>
          let jit? ← readLane (.item j)
          if jit?.any (fun x => x.holder == who) then pure true
          else walkLenderAbove who fuel j

def tableLenderAbove (who : Party) (e : Id) : TQuery Bool := do
  let meta? ← readLane (.itemMeta e)
  let fuel := (meta?.map (·.2)).getD 0 + 1
  walkLenderAbove who fuel e

def tableStood (a : Act) : TQuery (List Item) := do
  let its ← filterMapQuery (fun i => readLane (.item i)) a.standsOn
  pure (its.filter (fun it => it.holder == a.sender.who))

def tableActRoot (a : Act) : TQuery Party := do
  match a.sender.who with
  | .person p => pure (.person p)
  | w =>
    let mine ← tableStood a
    match mine.head? with
    | some it =>
      let r? ← tableRootHolder it.id
      pure (r?.getD w)
    | none => pure w

def tableMaySee (who : Party) (pl : Place) : TQuery Bool :=
  match pl with
  | .part p => do
    let oids ← readLane (.partyOwners who)
    let hasOwn ← anyQuery tableStands oids
    if hasOwn then pure true
    else
      let rids ← readLane (.rightsByHolderPart who p)
      anyQuery (fun rid => do
        let it? ← readLane (.item rid)
        match it? with
        | some it =>
          if (rightOn it (.part p)).any (·.see) then tableStands rid
          else pure false
        | none => pure false) rids
  | _ => pure false

def tableOwnerState : TQuery (Option (Id × OwnerState)) := do
  let it? ← readLane .ownerState
  pure <| match it? with
    | some it =>
      match it.payload with
      | .body (.owners os) => some (it.id, os)
      | _ => none
    | none => none

def tableIsBase : TQuery Bool := do
  let fl? ← readLane .firstLane
  pure fl?.isNone

def tableUnmade : TQuery Bool := do
  let fl? ← readLane .firstLane
  let os? ← readLane .ownerState
  pure (fl?.isNone && os?.isNone)

def tableInBase (t : Table) : TQuery Bool := do
  let ib ← tableIsBase
  if !ib then pure false
  else if !t.lanesAreMade then pure true
  else
    let um ← tableUnmade
    pure (!um)

def tableOpenFor (t : Table) : TQuery Open := do
  if t.lanesAreMade then
    let um ← tableUnmade
    if um then pure .unmade
    else
      let fl? ← readLane .firstLane
      match fl? with
      | none => pure .base
      | some lid =>
        let cl ← readLane (.ended lid)
        pure (if cl then .closed else .open)
  else
    let fl? ← readLane .firstLane
    match fl? with
    | none => pure .base
    | some lid =>
      let cl ← readLane (.ended lid)
      pure (if cl then .closed else .open)

def tableStaleUnder (m : Stale) (pl : Place) (st : Start) (x : Id) :
    TQuery Bool :=
  match m with
  | .latest => do
    let lat ← readLane (.slotLatest .row pl st.slot)
    pure (lat != some x)
  | .notReplaced => readLane (.rowReplaced pl st.slot x)
  | .allLive => do
    let cs ← readLane (.cellLive pl st.slot)
    pure (cs != .single x)
  | .never => pure false

def tableNamesOk (m : Stale) (pl : Place) (st : Start) :
    TQuery Bool :=
  match st.replaces with
  | none => pure true
  | some x => do
    let it? ← readLane (.item x)
    match it? with
    | none => pure false
    | some it =>
      if !(it.kind == st.kind && it.place == pl && it.slot == st.slot && it.slot.isSome) then
        pure false
      else if st.kind == .row then
        (!·) <$> tableStaleUnder m pl st x
      else
        let lat ← readLane (.slotLatest it.kind it.place it.slot)
        pure (lat == some it.id)

def tableLiveWith (m : Stale) (a : Act) : TQuery Bool := do
  let fresh ← allQuery (fun st => Option.isNone <$> readLane (.item st.id)) a.starts
  if !fresh then pure false
  else if !distinct (a.starts.map (·.id)) then pure false
  else
    let endsOk ← allQuery (fun e => do
      let it? ← readLane (.item e)
      if it?.isNone then pure false
      else (!·) <$> readLane (.ended e)) a.ends
    if !endsOk then pure false
    else
      let standsOk ← allQuery (fun i => do
        let ok ← tableStands i
        let it? ← readLane (.item i)
        pure (ok && !it?.any (·.kind == .row))) a.standsOn
      if !standsOk then pure false
      else allQuery (tableNamesOk m a.place) a.starts

def tablePlaced (t : Table) (a : Act) : TQuery Bool := do
  let startsOk ← allQuery (fun st => do
      let lentHere ← if st.hangs then
          anyQuery (fun j => do
            let x? ← readLane (.item j)
            pure (x?.any (·.place == a.place))) st.src.toList
        else pure false
      pure <| ((t.entry st.kind).sits.admits a.place || lentHere) &&
        ((t.entry st.kind).sits != .person ||
          a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who)))
    a.starts
  if !startsOk then
    pure false
  else
    allQuery (fun e => do
      let it? ← readLane (.item e)
      pure (it?.any (fun it =>
        (t.entry it.kind).sits == .anywhere || it.place == a.place))) a.ends

def tableSigned (a : Act) (siPt : Nat) : TQuery Bool :=
  match a.sender.who, a.sender.key with
  | .person p, some k => do
    let pst ← readBase (.person siPt p)
    pure (pst.keys.contains k)
  | _, _ => pure false

def tableTimedOut (timer : Option Nat) (now : Stamp) (p : Nat) :
    TQuery Bool :=
  match timer with
  | none => pure false
  | some set => do
    let ch? ← readLane (.challenge p)
    pure (ch?.any (fun tm => decide (tm + set ≤ now.time)))

def tableBySilence (a : Act) (now : Stamp) (os : OwnerState) (voters : List Id) :
    TQuery Bool :=
  match startsState a with
  | none => pure false
  | some os' => do
    let rest := os.seats.filter (fun s => !a.ends.contains s.id)
    if !(!a.ends.isEmpty && a.starts.length == 1) then pure false
    else
      let seatsTimed ← allQuery (fun o =>
        anyQuery (fun s =>
          if s.id == o then tableTimedOut os.timer now s.person
          else pure false) os.seats) a.ends
      if !seatsTimed then pure false
      else
        pure (os' == { os with seats := rest,
                               T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) } &&
              (os.family.silence a.ends).wins voters)

def tableTBacked (t : Table) (a : Act) (now : Stamp) : TQuery Bool := do
  let os? ← tableOwnerState
  match os? with
  | none => pure false
  | some (sid, os) =>
    let onState := a.standsOn.contains sid
    let c := contentOf a
    let stoodItems ← filterMapQuery (fun i => readLane (.item i)) a.standsOn
    let vs := stoodItems.filter (fun it => it.kind == .voice)
    let voters := vs.filterMap (·.src)
    if !((onState || !(t.tActsOnState || (startsState a).isSome)) &&
         a.starts.all (fun st => (bodyOf st).isSome) &&
         vs.all (fun v =>
           (match v.payload with
            | .names c' under =>
              c' == c &&
                (if t.voiceKeepsState then !t.voiceDiesWithState || under == some sid
                 else under == (if onState then some sid else none))
            | _ => false) &&
           v.src.any (fun o => os.seats.any (fun s => s.id == o)))) then
      pure false
    else if os.family.wins voters then pure true
    else tableBySilence a now os voters

def tableSeatsAccount (a : Act) (os : OwnerState) : TQuery Bool := do
  let own ← readLane .liveOwnerships
  pure <|
    os.seats.all (fun s =>
      (own.any (fun it => it.id == s.id && it.holder == .person s.person) &&
          !a.ends.contains s.id) ||
        a.starts.any (fun st =>
          st.kind == .ownership && st.id == s.id && st.holder == .person s.person)) &&
    own.all (fun it => os.seats.any (fun s => s.id == it.id) || a.ends.contains it.id) &&
    a.starts.all (fun st => st.kind != .ownership || os.seats.any (fun s => s.id == st.id)) &&
    distinct (os.seats.map (·.id))

def tableVoiceSigned (t : Table) (c : Content) : TQuery Bool := do
  let ib ← tableIsBase
  let sigOn ← if ib then pure true else do
    let os? ← tableOwnerState
    pure (os?.any (fun x => x.2.signatures))
  if !sigOn then pure false
  else if t.tActsOnState || c.starts.any (fun st => st.kind == .ownerState) then
    pure true
  else
    anyQuery (fun e => do
      let it? ← readLane (.item e)
      pure (it?.any (fun it => it.kind == .lane))) c.ends

def tableMakes (t : Table) (a : Act) : TQuery Bool := do
  if !t.lanesAreMade then pure false
  else
    let um ← tableUnmade
    pure (um && a.starts.any (fun st => st.kind == .lane))

def tableMustSign (t : Table) (a : Act) : TQuery Bool := do
  if !(t.signFixed && a.place == .fixed && a.sender.who != .system) then
    pure false
  else
    let um ← tableUnmade
    if um then pure ((statesOf a).any (·.signatures))
    else
      let ib ← tableIsBase
      if ib then pure true
      else
        let os? ← tableOwnerState
        pure (os?.any (fun x => x.2.signatures))

def tableCaused (t : Table) (a : Act) (mine : List Item) : Bool :=
  match a.cause with
  | none => !a.sender.who.isReaction
  | some c =>
    a.sender.who.isReaction && 1 ≤ c.depth && c.depth ≤ t.code.maxCauses &&
      (match c.place with
       | none => false
       | some pl =>
         a.place == pl ||
           mine.any (fun it =>
             it.kind == .release &&
               (match it.payload, pl with
                | .body (.right r), .part p => r.part == p && r.see
                | _, _ => false)))

/-- Law 53's third default (`voiceLentBy`). -/
def tableVoiceLentBy (a : Act) (st : Start) : TQuery Bool := do
  let os? ← tableOwnerState
  let mine ← tableStood a
  pure (os?.any (·.2.voiceLent) &&
    mine.any (fun l => l.kind == .lent && l.hangs && l.src == st.src))

def tablePayloadOk (t : Table) (a : Act) (siPt : Nat) (st : Start) :
    TQuery Bool :=
  match st.kind, st.payload with
  | .row, .body (.row _ _ _) => pure true
  | .given, .body (.right _) => pure (st.holder != .system)
  | .lent, .body (.right _) => pure (st.holder != .system)
  | .lent, .body (.piece _) => pure (st.holder != .system)
  | .narrowing, .body (.right _) => do
      let it? ← match st.src with
        | none => pure none
        | some i => readLane (.item i)
      pure (it?.any (fun it =>
        (it.kind == .given || it.kind == .lent || it.kind == .release) &&
          it.holder == st.holder))
  | .release, .body (.right r) =>
      pure (r.see && a.sender.who.isPerson && st.holder.isReaction)
  | .rule, .body (.rule _) => pure true
  | .globalRule, .body (.rule r) => pure (!t.code.globalByAct || r.actOnly)
  | .limit, .body (.num _) => pure true
  | .cap, .body (.num _) => pure true
  | .lendMax, .body (.num _) => pure true
  | .lanesBy, .body (.num _) => pure true
  | .setting, .body (.num _) => pure true
  | .key, .body (.num _) => pure true
  | .signInWay, .body (.num _) => pure true
  | .hand, .body (.piece k) => pure (isPiece t k && st.holder.isPerson)
  | .agentOf, .body .none =>
      pure (match st.holder with
        | .agent _ => true
        | _ => false)
  | .keyLeave, _ => pure st.holder.isPerson
  | .ownerState, .body (.owners os) => do
      let sa ← tableSeatsAccount a os
      pure (sa && (!t.stopsBySetting || st.holder == a.sender.who))
  | .challenge, .body (.person p) => do
      if a.sender.who == .person p then pure false
      else
        let os? ← tableOwnerState
        pure (os?.any (fun x => x.2.seats.any (fun s => s.person == p)) &&
              (!(t.anyFixedActAnswers || t.stopsBySetting) || st.holder == a.sender.who))
  | .voice, .names c under => do
      let lentBy ← tableVoiceLentBy a st
      let srcIt ← match st.src with
        | none => pure none
        | some sid => readLane (.item sid)
      let underOk ← if !t.voiceKeepsState then pure true else
        match under with
        | none => pure false
        | some u => do
          let x? ← readLane (.item u)
          pure (x?.any (fun x => x.kind == .ownerState))
      let vs ← tableVoiceSigned t c
      let sg ← tableSigned a siPt
      pure ((st.holder == a.sender.who || lentBy) &&
        srcIt.any (fun it =>
          it.kind == .ownership && it.holder == st.holder &&
            (a.standsOn.contains it.id || lentBy)) &&
        underOk && (!vs || sg))
  | .hold, _ => pure true
  | .ownership, _ => pure true
  | .lane, _ => pure true
  | .here, _ => pure (st.holder == a.sender.who)
  | .vault, _ => pure true
  | .maker, _ => pure true
  | _, _ => pure false

def tableGiverByName (who : Party) (it : Item) : TQuery Bool := do
  let srcByWho ← match it.src with
    | none => pure false
    | some g => do
      let git? ← readLane (.item g)
      pure (git?.any (fun x => x.holder == who))
  if !srcByWho then pure false
  else
    match it.payload with
    | .body (.right x) =>
      let oids ← readLane (.partyOwners who)
      let hasOwn ← anyQuery (fun oid => do
        let oit? ← readLane (.item oid)
        match oit? with
        | some oit =>
          if (rightOn oit (.part x.part)).any (fun s => x.within s) then tableStands oid
          else pure false
        | none => pure false) oids
      if hasOwn then pure true
      else
        let rids ← readLane (.rightsByHolderPart who x.part)
        anyQuery (fun rid => do
          let rit? ← readLane (.item rid)
          match rit? with
          | some rit =>
            if (rightOn rit (.part x.part)).any (fun s => x.within s) then tableStands rid
            else pure false
          | none => pure false) rids
    | _ => pure false

def tableEndBacked (t : Table) (a : Act) (now : Stamp) (mine : List Item) (e : Id) :
    TQuery Bool := do
  let it? ← readLane (.item e)
  match it? with
  | none => pure false
  | some it =>
    anyQuery (fun en =>
      match en with
      | .holder => pure (it.holder == a.sender.who)
      | .giverById =>
        match it.src with
        | none => pure false
        | some g => do
          let git? ← readLane (.item g)
          if !git?.any (fun x => x.holder == a.sender.who) then pure false
          else tableStands g
      | .giverByName => tableGiverByName a.sender.who it
      | .lenderAbove => tableLenderAbove a.sender.who e
      | .recordOwner => pure (a.place.owner? == some a.sender.who && it.place == a.place)
      | .oneOwner => pure (mine.any (fun x => x.kind == .ownership))
      | .winning => tableTBacked t a now
      | .ownerAct => pure ((startsState a).any (fun os => !os.seats.any (fun s => s.id == e)))
      | .handed =>
          pure (mine.any (fun h => h.kind == .hand && h.payload == .body (.piece it.kind))))
      (t.entry it.kind).endedBy

def tableStartBacked (t : Table) (a : Act) (now : Stamp) (siPt : Nat)
    (mine : List Item) (st : Start) : TQuery Bool := do
  let e := t.entry st.kind
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightOn it a.place)
  let writeOk := srcRight.any (·.write)
  let seeOk := mine.any (fun it => (rightOn it a.place).any (·.see))
  let mk ← tableMakes t a
  let birth := mk && st.kind == .ownerState && st.slot == some (0, 0)
  let baseOk ← if !e.baseOnly then pure true else tableInBase t
  if !baseOk then pure false
  else
    let lastsOk : Bool := match e.lasts with
      | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
      | .untilReplaced => !st.hangs && st.slot.isSome
      | _ => !st.hangs && st.slot.isNone
    if !lastsOk then pure false
    else
      let namingOk ← match e.naming with
        | .never => pure st.replaces.isNone
        | .must => pure (st.replaces.isSome || birth)
        | .mustUnlessEmpty =>
          if st.replaces.isSome then pure true
          else Option.isNone <$> readLane (.slotLatest st.kind a.place st.slot)
        | .may => pure (st.replaces.isNone || seeOk)
      if !namingOk then pure false
      else
        let payOk ← tablePayloadOk t a siPt st
        if !payOk then pure false
        else
          match e.startedBy with
          | .write => pure writeOk
          | .give =>
            match st.holder, st.payload, srcItem, srcRight with
            | .person _, .body (.right r), some it, some s =>
              if !(!it.hangs && s.give && r.within s) then pure false
              else
                let og ← if it.kind != .ownership || t.ownerGive == .one then pure true
                          else tableTBacked t a now
                pure (og && !(t.noSelfGive && st.holder == a.sender.who))
            | _, _, _, _ => pure false
          | .lend =>
            match st.payload, srcItem, srcRight with
            | .body (.right r), some it, some s =>
              if !r.within s then pure false
              else
                let holderOk ← match st.holder with
                  | .person _ =>
                    if !s.give then pure false
                    else if it.kind != .ownership || t.ownerGive == .one then pure true
                    else tableTBacked t a now
                  | _ => pure true
                if !holderOk then pure false
                else
                  let psc ← readBase (.policy siPt)
                  match lendMax t.maxChain psc.maxLends with
                  | some n =>
                    let cl ← tableChainLength it.id
                    pure (decide (cl + 1 ≤ n))
                  | none => pure true
            | _, _, _ => pure false
          | .upload => do
            let expected ← if t.holdOfRoot then tableActRoot a else pure a.sender.who
            pure <| st.holder == expected &&
              st.src.any (fun r => a.starts.any (fun x =>
                x.kind == .row && x.id == r &&
                  (match x.payload with
                   | .body (.row _ (some _) _) => true
                   | _ => false)))
          | .oneOwner => pure (mine.any (fun it => it.kind == .ownership))
          | .ownerAct =>
            pure ((startsState a).any (fun os =>
              os.seats.any (fun s => s.id == st.id && st.holder == .person s.person)))
          | .winning =>
            let tb ← tableTBacked t a now
            pure (tb || birth)
          | .winningOrWrite =>
            let tb ← tableTBacked t a now
            pure (tb || writeOk)
          | .winningOrHanded =>
            let tb ← tableTBacked t a now
            pure (tb || mine.any (fun it => it.kind == .hand && it.payload == .body (.piece st.kind)))
          | .herself => pure (mine.any (fun it => it.kind == .ownership))
          | .ownRecord => pure (a.place.owner? == some a.sender.who)
          | .mayEnd => anyQuery (tableEndBacked t a now mine) st.src.toList
          | .door => pure (a.sender.who == .system)
          | .nobody => pure false
          | .making =>
            pure <| mk && (a.starts.filter (fun x => x.kind == .lane)).length == 1 &&
              (match statesOf a with
               | [os] => os.seats.length == 1
               | _ => false)
          | .ownKey =>
            match st.holder with
            | .person p =>
              if a.sender.who != .person p then pure false
              else
                let sig ← tableSigned a siPt
                if sig then pure true
                else if t.firstKeyEver then
                  (!·) <$> readLane (.everHadKey p)
                else
                  List.isEmpty <$> readLane (.liveKeys p)
            | _ => pure false

def tableBacked (t : Table) (a : Act) (now : Stamp) (siPt : Nat) :
    TQuery Bool := do
  let plOk ← tablePlaced t a
  if !plOk then pure false
  else
    let verOk ← if a.sender.who == .system || (t.causes && a.sender.who.isReaction) then
        pure true
      else do
        let psc ← readBase (.policy siPt)
        pure (psc.ways.contains a.sender.verifier)
    if !verOk then pure false
    else
      let ms ← tableMustSign t a
      let sigOk ← if !ms then pure true else tableSigned a siPt
      if !sigOk then pure false
      else
        let mine ← tableStood a
        if !(!t.causes || tableCaused t a mine) then pure false
        else
          let stoodItems ← filterMapQuery (fun i => readLane (.item i)) a.standsOn
          if !stoodItems.all (fun it =>
              !(it.kind == .ownership || it.kind == .given || it.kind == .lent) ||
                it.holder == a.sender.who) then
            pure false
          else
            let stOk ← allQuery (tableStartBacked t a now siPt mine) a.starts
            if !stOk then pure false
            else allQuery (tableEndBacked t a now mine) a.ends

def tableEndLevel (t : Table) (e : Id) : TQuery Nat := do
  let it? ← readLane (.item e)
  pure <| match it? with
    | some it => (t.entry it.kind).endLevel
    | none => 0

def tableSilentShape (c : Content) : TQuery Bool := do
  let os? ← tableOwnerState
  pure <| match os?, c.starts with
    | some (_, os), [st] =>
      let rest := os.seats.filter (fun s => !c.ends.contains s.id)
      !c.ends.isEmpty && c.ends.all (fun o => os.seats.any (fun s => s.id == o)) &&
      st.kind == .ownerState &&
      st.payload == .owners { os with seats := rest,
                                      T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) }
    | _, _ => false

/-- Law 20: an owner act that only switches the timer on (`timerOnShape`). -/
def tableTimerOnShape (c : Content) : TQuery Bool := do
  let os? ← tableOwnerState
  pure <| match os?, c.starts with
    | some (_, os), [st] =>
      os.timer.isNone && c.ends.isEmpty && st.kind == .ownerState &&
        (match st.payload with
         | .owners os' => os'.timer.isSome && os' == { os with timer := os'.timer }
         | _ => false)
    | _, _ => false

def tableContentLevel (t : Table) (c : Content) : TQuery Nat := do
  let ss ← if t.closedTakesSilence then tableSilentShape c else pure false
  let ts ← if t.closedTakesTimerOn then tableTimerOnShape c else pure false
  if ss || ts then pure 0
  else
    let eLvls ← mapQuery (tableEndLevel t) c.ends
    pure <| maxOf (c.starts.map (fun st =>
        match (t.entry st.kind).level with
        | .is n => n
        | .named => 1) ++ eLvls)

def tableActLevel (t : Table) (a : Act) : TQuery Nat := do
  let sLvls ← mapQuery (fun st =>
    match (t.entry st.kind).level, st.payload with
    | .is n, _ => pure n
    | .named, .names c _ => tableContentLevel t c
    | .named, _ => pure 1) a.starts
  let eLvls ← mapQuery (tableEndLevel t) a.ends
  pure (maxOf (sLvls ++ eLvls))

def tableLevelAt (t : Table) (now : Stamp) (a : Act) : TQuery Nat := do
  let sil ← if !t.closedTakesSilence then pure false else do
    let os? ← tableOwnerState
    match os? with
    | none => pure false
    | some (_, os) =>
      let stoodItems ← filterMapQuery (fun i => readLane (.item i)) a.standsOn
      let voters := (stoodItems.filter (fun it => it.kind == .voice)).filterMap (·.src)
      tableBySilence a now os voters
  if sil then pure 0 else tableActLevel t a

def tableJudgingPoint (t : Table) (a : Act) : TQuery Stamp := do
  if t.blindAtOwnStamp && a.place != .fixed then
    let see ← tableMaySee a.sender.who a.place
    if !see then pure a.stamp
    else
      let r ← readLane (.reached a.place)
      pure (a.stamp.later r)
  else
    let r ← readLane (.reached a.place)
    pure (a.stamp.later r)

def tableRulesOf (t : Table) (pl : Place) : TQuery (List Rule) := do
  let raw ← readLane (.rules pl)
  let rs := raw.filterMap (·.2)
  pure (if t.staleIsARule && !rs.any Rule.isStale then rs ++ [.stale t.stale] else rs)

def tableRuleObjects (bySee : Bool) (canSee : Bool) (pl : Place) (r : Rule) (st : Start) :
    TQuery Bool :=
  match st.payload with
  | .body (.row val _ _) =>
    if !canSee then
      pure (if r.actOnly then r.says st val [] else !bySee || r.reads st)
    else
      match r with
      | .valueAtMost n =>
        pure (match val with | .value x => decide (n < x) | _ => false)
      | .rowsAtMost n => do
        let cnt ← readLane (.rowCount pl)
        pure (decide (n ≤ cnt))
      | .bigRowsAtMost over n =>
        match val with
        | .value x =>
          if over < x then do
            let cnt ← readLane (.rowCount pl)
            pure (decide (n ≤ cnt))
          else pure false
        | _ => pure false
      | .stale m =>
        match st.replaces with
        | some x => tableStaleUnder m pl st x
        | none => pure false
  | _ => pure false

def tableMayMake (nowPt : Nat) (a : Act) : TQuery Bool := do
  let psc ← readBase (.policy nowPt)
  allQuery (fun os =>
    allQuery (fun s => do
      let pst ← readBase (.person nowPt s.person)
      pure <|
        (a.sender.who == .person s.person || pst.makersFor.contains a.sender.who) &&
        pst.signedIn &&
        (!psc.lanesByRight || pst.makersFor.contains (.person s.person))) os.seats)
    (statesOf a)

def tableRefuser (t : Table) (a : Act) (now : Stamp) :
    TQuery (Option Why) := do
  let c := t.code
  let o ← tableOpenFor t
  let level ← tableLevelAt t now a
  let os := if c.eachStart then statesOf a else (startsState a).toList
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then pure (some .code)
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then pure (some .code)
  else if c.eachStart && !oncePerSlot a then pure (some .code)
  else if !os.all (lawfulState c) then pure (some .code)
  else
    let ownersOk ← allQuery (fun st =>
      if st.kind != .ownership then pure true
      else
        match st.holder with
        | .person p => do
          let pst ← readBase (.person now.base p)
          pure (pst.signedIn && (!(o == .base || os.any (·.signatures)) || !pst.keys.isEmpty))
        | _ => pure false) a.starts
    if !ownersOk then pure (some .code)
    else
      let mkFail ← if o == .unmade && a.starts.any (fun st => st.kind == .lane) then
          (!·) <$> tableMayMake now.base a
        else pure false
      if mkFail then pure (some .policy)
      else if o == .closed && 1 ≤ level then pure (some .close)
      else
        let limFail ← if 2 ≤ level then do
            let lim ← readLane (.limit a.place)
            let psc ← readBase (.policy now.base)
            match limitInForce lim psc.cap with
            | some n =>
              let root ← tableActRoot a
              let cnt ← readLane (.quota root a.place)
              pure (decide (n < cnt + a.starts.length))
            | none => pure false
          else pure false
        if limFail then pure (some .limit)
        else if 3 ≤ level then
          let canSee ← tableMaySee a.sender.who a.place
          let rs ← tableRulesOf t a.place
          let psc ← readBase (.policy now.base)
          let ruleFail ← anyQuery (fun st =>
            if st.kind != .row then pure false
            else do
              let localObj ← anyQuery (tableRuleObjects c.rulesBySee canSee a.place · st) rs
              if localObj then pure true
              else
                let canSeeGlob := if c.globalByAct then false else canSee
                anyQuery (tableRuleObjects c.rulesBySee canSeeGlob a.place · st) psc.globalRules)
            a.starts
          pure (if ruleFail then some .rule else none)
        else pure none

def tableJudge (t : Table) (a : Act) : TQuery Verdict := do
  let now ← tableJudgingPoint t a
  let siPt := if t.signInAtJudging then now.base else a.stamp.base
  let lv ← tableLiveWith t.staleInLive a
  if !lv then pure (.refused .live)
  else
    let bk ← tableBacked t a now siPt
    if !bk then
      let pl ← tablePlaced t a
      pure (.refused (if pl then .backed else .code))
    else
      let rf ← tableRefuser t a now
      pure (match rf with | some w => .refused w | none => .taken)

def tableCauseOk (a : Act) : TQuery Bool :=
  match a.cause with
  | none => pure true
  | some c => do
    let held? ← readLane (.actHeld c.act)
    pure <| match held? with
      | some j =>
        j.verdict == .taken && c.place == some j.act.place && c.depth == j.act.depth + 1
      | none => c.place.isNone

def tableAnswer (t : Table) (a : Act) : TQuery Answer := do
  if !t.idsOnce then
    .judged <$> tableJudge t a
  else if !a.idOk then
    pure (.judged (.refused .code))
  else
    let held? ← readLane (.actHeld a.id)
    match held? with
    | some j => pure (if j.act.sent == a.sent then .again j.verdict else .used)
    | none =>
      if t.causes then
        let cok ← tableCauseOk a
        if !cok then pure (.judged (.refused .code))
        else .judged <$> tableJudge t a
      else .judged <$> tableJudge t a

/-! ## Row writes for one taken act -/

def startCore (ws : List TWrite) (it : Item) : TQuery (List TWrite) := do
  let ws := putLane ws (.item it.id) (some it)
  let metaVal ← if !it.hangs then pure (it.holder, 0)
    else match it.src with
      | some j => do
        let jm? ← readOverlayLane ws (.itemMeta j)
        pure (match jm? with | some (r, d) => (r, d + 1) | none => (it.holder, 0))
      | none => pure (it.holder, 0)
  let ws := putLane ws (.itemMeta it.id) (some metaVal)
  pure (putLane ws (.slotLatest it.kind it.place it.slot) (some it.id))

def startPlace (ws : List TWrite) (it : Item) : TQuery (List TWrite) := do
  let ws ← if it.kind == .row then do
      let ws := match it.replaces with
        | some y => putLane ws (.rowReplaced it.place it.slot y) true
        | none => ws
      let cs ← readOverlayLane ws (.cellLive it.place it.slot)
      let ws := putLane ws (.cellLive it.place it.slot) (cs.push it.id it.replaces.isSome)
      let rc ← readOverlayLane ws (.rowCount it.place)
      pure (putLane ws (.rowCount it.place) (rc + 1))
    else pure ws
  let ws := if it.kind == .limit then putLane ws (.limit it.place) (numOf it) else ws
  if it.kind == .rule then do
    let cur ← readOverlayLane ws (.rules it.place)
    let next := cur.filter (fun r => r.1 != it.slot) ++ [(it.slot, ruleOf it)]
    pure (putLane ws (.rules it.place) next)
  else pure ws

def startQuota (ws : List TWrite) (it : Item) : TQuery (List TWrite) :=
  if it.kind == .row || it.kind == .given || it.kind == .lent then
    match it.src with
    | some j => do
      let jm? ← readOverlayLane ws (.itemMeta j)
      match jm? with
      | some (r, _) =>
        let q ← readOverlayLane ws (.quota r it.place)
        pure (putLane ws (.quota r it.place) (q + 1))
      | none => pure ws
    | none => pure ws
  else pure ws

def startGov (ws : List TWrite) (it : Item) : TQuery (List TWrite) := do
  let ws ← if it.kind == .lane then do
      let fl? ← readOverlayLane ws .firstLane
      pure (if fl?.isNone then putLane ws .firstLane (some it.id) else ws)
    else pure ws
  let ws := if it.kind == .ownerState then putLane ws .ownerState (some it) else ws
  if it.kind == .ownership then do
    let isEnd ← readOverlayLane ws (.ended it.id)
    if isEnd then pure ws
    else
      let lo ← readOverlayLane ws .liveOwnerships
      let ws := putLane ws .liveOwnerships (lo ++ [it])
      let po ← readOverlayLane ws (.partyOwners it.holder)
      pure (putLane ws (.partyOwners it.holder) (po ++ [it.id]))
  else pure ws

def startRights (ws : List TWrite) (it : Item) : TQuery (List TWrite) :=
  if it.kind == .given || it.kind == .lent then
    match it.payload with
    | .body (.right r) => do
      let isEnd ← readOverlayLane ws (.ended it.id)
      if isEnd then pure ws
      else
        let cur ← readOverlayLane ws (.rightsByHolderPart it.holder r.part)
        pure (putLane ws (.rightsByHolderPart it.holder r.part) (cur ++ [it.id]))
    | _ => pure ws
  else pure ws

def startChallenge (t : Table) (ws : List TWrite) (it : Item) : TQuery (List TWrite) := do
  let ws := match it.holder with
    | .person p => if answers t p it then putLane ws (.challenge p) none else ws
    | _ => ws
  match it.kind, it.payload with
  | .challenge, .body (.person q) => do
    let cur? ← readOverlayLane ws (.challenge q)
    let next := match cur? with
      | none => some it.stamp.time
      | some tm => some (min tm it.stamp.time)
    pure (putLane ws (.challenge q) next)
  | _, _ => pure ws

def startBase (ws : List TWrite) (it : Item) : TQuery (List TWrite) := do
  let ws ← if it.kind == .key then
      match it.holder with
      | .person p => do
        let ws := putLane ws (.everHadKey p) true
        let isEnd ← readOverlayLane ws (.ended it.id)
        if isEnd then pure ws
        else
          let lk ← readOverlayLane ws (.liveKeys p)
          pure (putLane ws (.liveKeys p) (lk ++ [(it.id, numOf it)]))
      | _ => pure ws
    else pure ws
  let ws ← if it.kind == .signInWay then
      match numOf it with
      | some n => do
        let isEnd ← readOverlayLane ws (.ended it.id)
        if isEnd then pure ws
        else
          let bw ← readOverlayLane ws .baseWays
          pure (putLane ws .baseWays (bw ++ [(it.id, n)]))
      | none => pure ws
    else pure ws
  let ws := if it.kind == .lendMax then putLane ws .baseMaxLends (numOf it) else ws
  let ws := if it.kind == .cap then putLane ws .baseCap (numOf it) else ws
  let ws ← if it.kind == .globalRule then do
      let cur ← readOverlayLane ws .baseGlobalRules
      let next := cur.filter (fun r => r.1 != (it.place, it.slot)) ++ [((it.place, it.slot), ruleOf it)]
      pure (putLane ws .baseGlobalRules next)
    else pure ws
  let ws := if it.kind == .lanesBy then
      putLane ws .baseLanesByRight ((numOf it).any (· != 0))
    else ws
  let ws := if it.kind == .vault then
      match it.holder with
      | .person p => putLane ws (.personSignedIn p) true
      | _ => ws
    else ws
  if it.kind == .maker then
    match it.holder with
    | .person p => do
      let isEnd ← readOverlayLane ws (.ended it.id)
      if isEnd then pure ws
      else
        let cur ← readOverlayLane ws (.personMakers p)
        pure (putLane ws (.personMakers p) (cur ++ [it.id]))
    | _ => pure ws
  else pure ws

/-- Writes for starting one item `it` on top of pending writes `ws`. -/
def pushStartWrites (t : Table) (ws : List TWrite) (it : Item) :
    TQuery (List TWrite) := do
  let ws ← startCore ws it
  let ws ← startPlace ws it
  let ws ← startQuota ws it
  let ws ← startGov ws it
  let ws ← startRights ws it
  let ws ← startChallenge t ws it
  startBase ws it

/-- Writes for ending one id `e` on top of pending writes `ws`. -/
def pushEndWrites (ws : List TWrite) (e : Id) :
    TQuery (List TWrite) := do
  let ws := putLane ws (.ended e) true
  let it? ← readOverlayLane ws (.item e)
  match it? with
  | none => pure ws
  | some it =>
    let ws ← if it.kind == .ownership then do
        let lo ← readOverlayLane ws .liveOwnerships
        let ws := putLane ws .liveOwnerships (lo.filter (fun x => x.id != e))
        let po ← readOverlayLane ws (.partyOwners it.holder)
        pure (putLane ws (.partyOwners it.holder) (po.filter (· != e)))
      else pure ws
    let ws ← if it.kind == .given || it.kind == .lent then
        match it.payload with
        | .body (.right r) => do
          let cur ← readOverlayLane ws (.rightsByHolderPart it.holder r.part)
          pure (putLane ws (.rightsByHolderPart it.holder r.part) (cur.filter (· != e)))
        | _ => pure ws
      else pure ws
    let ws ← if it.kind == .key then
        match it.holder with
        | .person p => do
          let lk ← readOverlayLane ws (.liveKeys p)
          pure (putLane ws (.liveKeys p) (lk.filter (fun x => x.1 != e)))
        | _ => pure ws
      else pure ws
    let ws ← if it.kind == .signInWay then do
        let bw ← readOverlayLane ws .baseWays
        pure (putLane ws .baseWays (bw.filter (fun x => x.1 != e)))
      else pure ws
    let ws ← if it.kind == .maker then
        match it.holder with
        | .person p => do
          let pm ← readOverlayLane ws (.personMakers p)
          pure (putLane ws (.personMakers p) (pm.filter (· != e)))
        | _ => pure ws
      else pure ws
    pure ws

/-- **One step of the table store**, as a tracked `RowStep TableKey TableVal`.
Returns `(answer, newJudgedEntry?), writes`. Every write key is a `TableKey.lane` key. -/
def laneStepQuery (t : Table) (a : Act) :
    TQuery ((Answer × Option Judged) × List TWrite) := do
  let ans ← tableAnswer t a
  match ans with
  | Answer.judged v =>
    let now ← tableJudgingPoint t a
    let root ← tableActRoot a
    let j : Judged := ⟨a, v, now, root⟩
    let ws0 : List TWrite ←
      if a.idOk then do
        let held? ← readLane (.actHeld a.id)
        if held?.isNone then
          pure [⟨TableKey.lane (.actHeld a.id), (some j : Option Judged)⟩]
        else pure []
      else pure []
    if v == .taken then
      let newIts : List Item := a.starts.map (fun st => { st with place := a.place, stamp := now })
      let ws1 ← foldlQuery (pushStartWrites t) ws0 newIts
      let ws2 ← foldlQuery pushEndWrites ws1 a.ends
      let prevR ← readOverlayLane ws2 (.reached a.place)
      let ws3 := putLane ws2 (.reached a.place) (now.later prevR)
      pure ((ans, some j), ws3)
    else
      pure ((ans, some j), ws0)
  | _ =>
    pure ((ans, none), [])

/-! ## Running the table store on a line and on the base -/

/-- A line in the table store: its point-keyed tables and its append-only output
log of judged acts (`record`). Notice `laneStep` never reads `record` — only
`tables`! -/
structure TableLine where
  tables : LaneTables := {}
  record : List Judged := []
deriving DecidableEq, Repr, Inhabited

def TableLine.verdicts (tl : TableLine) : List Verdict :=
  tl.record.map (·.verdict)

def tableEnv (tb : LaneTables) (bt : BaseTables) (clamped : Bool := true) :
    (k : TableKey) → TableVal k
  | .lane lk => tb.get lk
  | .base bk => bt.get clamped bk

/-- Run one step on `TableLine` against `BaseTables`. -/
def TableLine.step (t : Table) (bt : BaseTables) (tl : TableLine) (a : Act)
    (clamped : Bool := true) : TableLine × Answer :=
  let env := tableEnv tl.tables bt clamped
  let ((ans, j?), ws) := (laneStepQuery t a).eval env
  let tb' := tl.tables.applyWrites ws
  let rec' := match j? with | some j => tl.record ++ [j] | none => tl.record
  (⟨tb', rec'⟩, ans)

/-- Fold a history of acts through the table store. -/
def tableRunFrom (t : Table) (bt : BaseTables) (tl : TableLine) (h : List Act) :
    TableLine :=
  h.foldl (fun acc a => (acc.step t bt a).1) tl

def tableRepliesFrom (t : Table) (bt : BaseTables) (tl : TableLine) (h : List Act) :
    List Answer :=
  (h.foldl (fun (acc : TableLine × List Answer) a =>
    let (tl', ans) := acc.1.step t bt a
    (tl', acc.2 ++ [ans])) (tl, [])).2

/-- Persons whose Base standing/keys/makers may have changed in `a`. -/
def touchedBasePersons (tb : LaneTables) (a : Act) : List Nat :=
  let fromStarts := a.starts.filterMap (fun st =>
    if st.kind == .key || st.kind == .vault || st.kind == .maker then
      match st.holder with | .person p => some p | _ => none
    else none)
  let fromEnds := a.ends.filterMap (fun e =>
    match tb.get (.item e) with
    | some it =>
      if it.kind == .key || it.kind == .maker then
        match it.holder with | .person p => some p | _ => none
      else none
    | none => none)
  dedupNat (fromStarts ++ fromEnds)

/-- Extract the current `PolicyScalars` from the Base line's tables (5 point
reads, independent of the number of people). -/
def extractPolicyScalars (tb : LaneTables) : PolicyScalars :=
  { ways := (tb.get .baseWays).map (·.2),
    maxLends := tb.get .baseMaxLends,
    cap := tb.get .baseCap,
    globalRules := (tb.get .baseGlobalRules).filterMap (·.2),
    lanesByRight := tb.get .baseLanesByRight }

/-- Extract one person's current `PersonStanding` from the Base line's tables
(3 point reads for person `p`). -/
def extractPersonStanding (tb : LaneTables) (p : Nat) : PersonStanding :=
  { signedIn := tb.get (.personSignedIn p),
    keys := (tb.get (.liveKeys p)).filterMap (·.2),
    makersFor := (tb.get (.personMakers p)).map (fun _ => .person p) }

/-- Append a new Base snapshot at `bt.tip` updating only `touched` persons. -/
def BaseTables.pushSnapshot (bt : BaseTables) (tb : LaneTables) (touched : List Nat) :
    BaseTables :=
  let pt := bt.tip
  let pols' := bt.policies.put pt (extractPolicyScalars tb)
  let pRevs' := touched.foldl (fun m p =>
    let prev := m.getD p []
    m.put p (prev ++ [(pt, extractPersonStanding tb p)])) bt.personRevs
  { tip := pt + 1, policies := pols', personRevs := pRevs' }

/-- One step of the Base in the table store. -/
def tableBaseStep (t : Table) (x : TableLine × BaseTables) (a : Act) :
    TableLine × BaseTables :=
  let a' := if t.baseAtOwnPosition then
      { a with stamp := { a.stamp with base := x.2.tip } }
    else a
  let touched := touchedBasePersons x.1.tables a'
  let (tl', _) := x.1.step t x.2 a' true
  let touched' := dedupNat (touched ++ touchedBasePersons tl'.tables a')
  (tl', x.2.pushSnapshot tl'.tables touched')

/-- Build initial `LaneTables` by folding a `Machine.State`'s started items,
ended ids, and reached stamps. -/
def LaneTables.ofState (t : Table) (s : State) : LaneTables :=
  let env0 : (k : TableKey) → TableVal k := fun
    | .lane lk => ({} : LaneTables).get lk
    | .base (.policy _) => {}
    | .base (.person _ _) => {}
  let ws1 := (foldlQuery (pushStartWrites t) [] s.started).eval env0
  let ws2 := (foldlQuery pushEndWrites ws1 s.ended).eval env0
  let ws3 := s.reached.reverse.foldl
    (fun ws r => putWrite ws (.lane (.reached r.1)) r.2) ws2
  ({} : LaneTables).applyWrites ws3

/-- Build initial `(TableLine × BaseTables)` for `runBase` from `s : State`. -/
def tableInitBase (t : Table) (s : State) : TableLine × BaseTables :=
  let tb := LaneTables.ofState t s
  let persons := dedupNat (s.started.filterMap (fun it =>
    if it.kind == .key || it.kind == .vault || it.kind == .maker then
      match it.holder with | .person p => some p | _ => none
    else none))
  let bt := ({} : BaseTables).pushSnapshot tb persons
  (⟨tb, []⟩, bt)

def tableRunBase (t : Table) (s : State) (h : List Act) : TableLine × BaseTables :=
  h.foldl (tableBaseStep t) (tableInitBase t s)

def tableRun (t : Table) (base : BaseRecord) (s : State) (h : List Act) : TableLine :=
  tableRunFrom t (BaseTables.ofBaseRecord base) ⟨LaneTables.ofState t s, []⟩ h

def tableReplies (t : Table) (base : BaseRecord) (s : State) (h : List Act) : List Answer :=
  tableRepliesFrom t (BaseTables.ofBaseRecord base) ⟨LaneTables.ofState t s, []⟩ h

/-! ## Explicit definition of "bounded" -/

/-- Structural size of one act: 1 plus its starts, ends, standsOn, proposed
owner seats, and voice-named entries. -/
def contentSize (c : Content) : Nat :=
  c.starts.length + c.ends.length

def actSize (a : Act) : Nat :=
  1 + a.starts.length + a.ends.length + a.standsOn.length +
    (statesOf a).foldl (fun n os => n + os.seats.length) 0 +
    a.starts.foldl (fun n st =>
      match st.payload with
      | .names c _ => n + contentSize c
      | _ => n) 0

/-- Exact dynamic point reads performed by one step of the table store. -/
def stepReads (t : Table) (tb : LaneTables) (bt : BaseTables) (a : Act)
    (clamped : Bool := true) : List TableKey :=
  (laneStepQuery t a).reads (tableEnv tb bt clamped)

/-- Exact dynamic point writes performed by one step of the table store. -/
def stepWrites (t : Table) (tb : LaneTables) (bt : BaseTables) (a : Act)
    (clamped : Bool := true) : List (RowWrite TableKey TableVal) :=
  RowStep.writes (laneStepQuery t a) (tableEnv tb bt clamped)

/-- Total row operations (point reads + point writes) performed for one act. -/
def stepWork (t : Table) (tb : LaneTables) (bt : BaseTables) (a : Act)
    (clamped : Bool := true) : Nat :=
  (stepReads t tb bt a clamped).length + (stepWrites t tb bt a clamped).length

/-- **Definition of Bounded Work.** A class of states `P : LaneTables → Prop` is
bounded under `t` if there exists a function `bound : Nat → Nat` of the act's
size `actSize a` alone (independent of history length and store size) such that
for every `tb` satisfying `P`, every `bt`, and every `a`, `stepWork ≤ bound (actSize a)`. -/
def ActBounded (t : Table) (P : LaneTables → Prop) : Prop :=
  ∃ bound : Nat → Nat, ∀ (tb : LaneTables) (bt : BaseTables) (a : Act),
    P tb → stepWork t tb bt a ≤ bound (actSize a)

end Fusion
