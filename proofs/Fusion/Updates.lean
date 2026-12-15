import Fusion.Invariants

/-!
# Fold preservation across single starts, single ends, and Base snapshots

Proves:
- `pushStartWrites_matches` & `foldl_pushStartWrites_matches`: starting items
  preserves `foldLaneVal`;
- `pushEndWrites_matches` & `foldl_pushEndWrites_matches`: ending ids preserves
  `foldLaneVal`;
- `ofState_matchesFold`: `LaneTables.ofState t s` satisfies `MatchesFold`;
- `ofBaseRecord_matches` & `pushSnapshot_matches`: `BaseTables` answers every
  `BaseKey` identically to `BaseRecord.at` and `policyOf`.

No `sorry`, no `axiom`, no `partial`, no `opaque`, no `native_decide`.
-/

namespace Fusion

open Machine

set_option linter.unusedSimpArgs false

/-! ## `putLane` lookup lemmas and constructor tags -/

@[simp] theorem applyEnv_putLane_self (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (k : LaneKey) (v : LaneVal k) :
    applyEnv env (putLane ws k v) (.lane k) = v := by
  unfold putLane
  rw [applyEnv_putWrite]
  simp

theorem applyEnv_putLane_ne (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) {k k' : LaneKey} (v : LaneVal k) (hne : k' ≠ k) :
    applyEnv env (putLane ws k v) (.lane k') = applyEnv env ws (.lane k') := by
  unfold putLane
  rw [applyEnv_putWrite]
  have hne' : TableKey.lane k' ≠ TableKey.lane k := fun e => hne (by cases e; rfl)
  exact writeEnv_ne (applyEnv env ws) (k := TableKey.lane k) (k' := TableKey.lane k') v hne'

/-- Numeric constructor tag (`0..26`) partitioning the 27 `LaneKey` families
into the exact write phases of `pushStartWrites`. -/
private def keyTag : LaneKey → Nat
  | .actHeld _ => 0
  | .ended _ => 1
  | .reached _ => 2
  | .item _ => 3
  | .itemMeta _ => 4
  | .slotLatest _ _ _ => 5
  | .rowReplaced _ _ _ => 6
  | .cellLive _ _ => 7
  | .rowCount _ => 8
  | .limit _ => 9
  | .rules _ => 10
  | .quota _ _ => 11
  | .firstLane => 12
  | .ownerState => 13
  | .liveOwnerships => 14
  | .partyOwners _ => 15
  | .rightsByHolderPart _ _ => 16
  | .challenge _ => 17
  | .everHadKey _ => 18
  | .liveKeys _ => 19
  | .baseWays => 20
  | .baseMaxLends => 21
  | .baseCap => 22
  | .baseGlobalRules => 23
  | .baseLanesByRight => 24
  | .personSignedIn _ => 25
  | .personMakers _ => 26

/-- Kernel-reducible `keyTag k < cutoff` (`Nat.ble (keyTag k + 1) cutoff`) so
`dsimp` and `rfl` reduce phase cutoffs on any concrete constructor of `LaneKey`
in O(1). -/
private def tagLt (k : LaneKey) (cutoff : Nat) : Bool :=
  Nat.ble (keyTag k + 1) cutoff

private theorem tagLt_27 (k : LaneKey) : tagLt k 27 = true := by
  cases k <;> rfl

private theorem putLane_diff {env : (k : TableKey) → TableVal k}
    {ws : List TWrite} {k k' : LaneKey} {v : LaneVal k}
    (h : keyTag k' ≠ keyTag k := by dsimp only [keyTag]; decide) :
    applyEnv env (putLane ws k v) (.lane k') = applyEnv env ws (.lane k') :=
  applyEnv_putLane_ne env ws v (fun e => h (congrArg keyTag e))

theorem putLane_writes_lane {ws : List TWrite} {k : LaneKey} {v : LaneVal k}
    (h : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ w ∈ putLane ws k v, ∃ lk, w.1 = TableKey.lane lk := by
  intro w hw
  have hm : w.1 ∈ (putLane ws k v).map (·.1) := List.mem_map_of_mem hw
  rcases mem_putWrite_keys ws (.lane k) v hm with heq | hmem
  · exact ⟨k, heq⟩
  · obtain ⟨w', hw', heq⟩ := List.mem_map.mp hmem
    obtain ⟨lk, hlk⟩ := h w' hw'
    exact ⟨lk, heq.symm.trans hlk⟩

/-! ## Item metadata helpers -/

private theorem itemMeta_fold_old {xs : List Item} {it : Item}
    (hxs : PrefixChain xs) (hnot : it.id ∉ xs.map (·.id)) {i : Id} (hne : i ≠ it.id) :
    foldItemMeta (xs ++ [it]) i = foldItemMeta xs i := by
  unfold foldItemMeta
  rw [find_snoc_ne hne]
  cases hfi : find xs i with
  | none => rfl
  | some _ =>
    have him : i ∈ xs.map (·.id) := by
      rw [← find_isSome_iff_mem_ids, hfi]; rfl
    rw [hxs.rootHolder_snoc_old hnot him, hxs.chainLength_snoc_old hnot him]

private def stepMetaVal (started : List Item) (it : Item) : Party × Nat :=
  if !it.hangs then (it.holder, 0)
  else match it.src with
    | some j =>
      match foldItemMeta started j with
      | some (r, d) => (r, d + 1)
      | none => (it.holder, 0)
    | none => (it.holder, 0)

private theorem itemMeta_fold_new {xs : List Item} {it : Item}
    (hxs : PrefixChain xs) (hnot : it.id ∉ xs.map (·.id))
    (hhang : it.hangs = true → ∃ j, it.src = some j ∧ j ∈ xs.map (·.id)) :
    foldItemMeta (xs ++ [it]) it.id = some (stepMetaVal xs it) := by
  unfold foldItemMeta stepMetaVal
  rw [find_snoc_self hnot]
  have hlen1 : (xs ++ [it]).length + 1 = (xs.length + 1) + 1 := by simp
  by_cases hh : it.hangs = true
  · obtain ⟨j, hsrc, hjmem⟩ := hhang hh
    obtain ⟨xj, hxj, hjeq⟩ := List.mem_map.mp hjmem
    have hfj : find xs j = some xj := hjeq ▸ find_of_mem_nodup hxs.nodup hxj
    obtain ⟨rj, hrj⟩ := hxs.rootHolder_isSome hfj
    have hrh_new : rootHolder (xs ++ [it]) ((xs ++ [it]).length + 1) it.id = some rj := by
      rw [hlen1]
      change (match find (xs ++ [it]) it.id with
        | none => none
        | some x => if x.hangs then
            match x.src with | some s => rootHolder (xs ++ [it]) (xs.length + 1) s | none => none
          else some x.holder) = some rj
      simp only [find_snoc_self hnot, hh, ↓reduceIte, hsrc]
      suffices hst : ∀ f k, k ∈ xs.map (·.id) → rootHolder (xs ++ [it]) f k = rootHolder xs f k by
        rw [hst (xs.length + 1) j hjmem, hrj]
      intro f
      induction f with
      | zero => intro _ _; rfl
      | succ f' ihf =>
        intro k hk
        have hne : k ≠ it.id := fun e => hnot (e ▸ hk)
        obtain ⟨xk, hkm, rfl⟩ := List.mem_map.mp hk
        have hfxk : find xs xk.id = some xk := find_of_mem_nodup hxs.nodup hkm
        simp only [rootHolder, find_snoc_ne hne, hfxk]
        by_cases hhk : xk.hangs = true
        · simp only [hhk, ↓reduceIte]
          obtain ⟨rk, hrk⟩ := hxs.rootHolder_isSome hfxk
          simp only [rootHolder, hfxk, hhk, ↓reduceIte] at hrk
          cases hs : xk.src with
          | none => simp [hs] at hrk
          | some s =>
            simp only [hs] at hrk ⊢
            have hsm : s ∈ xs.map (·.id) := by
              rw [← find_isSome_iff_mem_ids]
              cases hfs : find xs s with
              | some _ => rfl
              | none =>
                cases hlen : xs.length with
                | zero =>
                  have hxnil : xs = [] := List.eq_nil_of_length_eq_zero hlen
                  subst hxnil; cases hkm
                | succ m => rw [hlen] at hrk; simp [rootHolder, hfs] at hrk
            exact ihf s hsm
        · have hhf : xk.hangs = false := by cases h : xk.hangs <;> simp_all
          simp [hhf]
    have hcl_new : chainLength (xs ++ [it]) it.id = chainLength xs j + 1 := by
      unfold chainLength
      rw [hlen1]
      change (match find (xs ++ [it]) it.id with
        | none => []
        | some x => if true && !x.hangs then []
          else match x.src with
          | some s => s :: ancestors (xs ++ [it]) true (xs.length + 1) s
          | none => []).length = _
      simp only [find_snoc_self hnot, hh, Bool.not_true, Bool.and_false, hsrc]
      show (j :: ancestors (xs ++ [it]) true (xs.length + 1) j).length = _
      rw [List.length_cons]
      apply congrArg (· + 1)
      suffices hst : ∀ f k, k ∈ xs.map (·.id) →
          ancestors (xs ++ [it]) true f k = ancestors xs true f k by
        rw [hst (xs.length + 1) j hjmem]
      intro f
      induction f with
      | zero => intro _ _; rfl
      | succ f' ihf =>
        intro k hk
        have hne : k ≠ it.id := fun e => hnot (e ▸ hk)
        obtain ⟨xk, hkm, rfl⟩ := List.mem_map.mp hk
        have hfxk : find xs xk.id = some xk := find_of_mem_nodup hxs.nodup hkm
        simp only [ancestors, find_snoc_ne hne, hfxk]
        by_cases hhk : xk.hangs = true
        · simp only [hhk, Bool.not_true, Bool.and_false]
          obtain ⟨rk, hrk⟩ := hxs.rootHolder_isSome hfxk
          simp only [rootHolder, hfxk, hhk, ↓reduceIte] at hrk
          cases hs : xk.src with
          | none => simp [hs] at hrk
          | some s =>
            simp only [hs] at hrk ⊢
            have hsm : s ∈ xs.map (·.id) := by
              rw [← find_isSome_iff_mem_ids]
              cases hfs : find xs s with
              | some _ => rfl
              | none =>
                cases hlen : xs.length with
                | zero =>
                  have hxnil : xs = [] := List.eq_nil_of_length_eq_zero hlen
                  subst hxnil; cases hkm
                | succ m => rw [hlen] at hrk; simp [rootHolder, hfs] at hrk
            exact congrArg (s :: ·) (ihf s hsm)
        · have hhf : xk.hangs = false := by cases h : xk.hangs <;> simp_all
          simp [hhf]
    rw [hrh_new, hcl_new]
    simp [foldItemMeta, hh, hsrc, hfj, hrj]
  · have hhf : it.hangs = false := by cases h : it.hangs <;> simp_all
    have hrh_new : rootHolder (xs ++ [it]) ((xs ++ [it]).length + 1) it.id = some it.holder := by
      rw [hlen1]
      simp [rootHolder, find_snoc_self hnot, hhf]
    have hcl_new : chainLength (xs ++ [it]) it.id = 0 := by
      unfold chainLength
      rw [hlen1]
      simp [ancestors, find_snoc_self hnot, hhf]
    rw [hrh_new, hcl_new]
    simp [hhf]

private theorem getLast?_snoc {α : Type} (xs : List α) (x : α) :
    (xs ++ [x]).getLast? = some x := by
  induction xs with
  | nil => rfl
  | cons _ tl ih =>
    cases tl with
    | nil => rfl
    | cons _ _ => exact ih

/-! ## Phase invariant for `pushStartWrites` -/

private def startSnocLine (l : Line) (it : Item) : Line :=
  { l with state := { l.state with started := l.state.started ++ [it] } }

/-- After phases advancing up to `cutoff`, keys with `tagLt k cutoff = true`
match `startSnocLine l it` and remaining keys still match `l`. -/
private def PhaseInv (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (cutoff : Nat) (ws : List TWrite) : Prop :=
  (∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk) ∧
  (∀ k : LaneKey, applyEnv env ws (.lane k) =
    cond (tagLt k cutoff) (foldLaneVal t (startSnocLine l it) k)
      (foldLaneVal t l k))

private theorem phaseInv_startCore (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hchain : PrefixChain l.state.started)
    (hnot : it.id ∉ l.state.started.map (·.id))
    (hhang : it.hangs = true → ∃ j, it.src = some j ∧ j ∈ l.state.started.map (·.id))
    (hinv : PhaseInv t env l it 3 ws) :
    PhaseInv t env l it 6 ((startCore ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  let metaVal : Party × Nat := stepMetaVal l.state.started it
  let w1 := putLane (putLane (putLane ws (.item it.id) (some it)) (.itemMeta it.id) (some metaVal))
    (.slotLatest it.kind it.place it.slot) (some it.id)
  have heval : (startCore ws it).eval env = w1 := by
    unfold startCore
    by_cases hh : (!it.hangs) = true
    · simp [w1, metaVal, stepMetaVal, hh]
    · simp only [w1, metaVal, stepMetaVal, hh, Bool.false_eq_true, ↓reduceIte]
      cases hsrc : it.src with
      | none => simp
      | some j =>
        simp only [Query.eval_bind_monad, Query.eval_pure_monad,
          readOverlayLane_eq, eval_readOverlay]
        have hmj : applyEnv env (putLane ws (.item it.id) (some it)) (.lane (.itemMeta j)) =
            foldItemMeta l.state.started j := by
          rw [putLane_diff, hval (.itemMeta j)]; rfl
        rw [hmj]
        cases foldItemMeta l.state.started j with
        | none => rfl
        | some p => cases p; rfl
  rw [heval]
  refine ⟨putLane_writes_lane (putLane_writes_lane (putLane_writes_lane hlane)), ?_⟩
  intro k
  cases k with
  | item i =>
    dsimp only [w1, tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
    rw [putLane_diff, putLane_diff]
    by_cases hi : i = it.id
    · subst hi; rw [applyEnv_putLane_self, find_snoc_self hnot]
    · have hne : LaneKey.item i ≠ LaneKey.item it.id := fun e => hi (by cases e; rfl)
      rw [applyEnv_putLane_ne _ _ _ hne, hval (.item i), find_snoc_ne hi]; rfl
  | itemMeta i =>
    dsimp only [w1, tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
    rw [putLane_diff]
    by_cases hi : i = it.id
    · subst hi
      rw [applyEnv_putLane_self]
      exact (itemMeta_fold_new hchain hnot hhang).symm
    · have hne : LaneKey.itemMeta i ≠ LaneKey.itemMeta it.id := fun e => hi (by cases e; rfl)
      rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hval (.itemMeta i)]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
      exact (itemMeta_fold_old hchain hnot hi).symm
  | slotLatest kd pl sl =>
    dsimp only [w1, tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
    by_cases hs : kd = it.kind ∧ pl = it.place ∧ sl = it.slot
    · rcases hs with ⟨rfl, rfl, rfl⟩
      rw [applyEnv_putLane_self]
      unfold slotItems
      rw [List.filter_append]
      have hfilt1 : List.filter (fun x : Item => x.kind == it.kind && x.place == it.place && x.slot == it.slot) [it] = [it] := by simp
      rw [hfilt1, getLast?_snoc]; rfl
    · have hne : LaneKey.slotLatest kd pl sl ≠ LaneKey.slotLatest it.kind it.place it.slot := by
        intro e; cases e; exact hs ⟨rfl, rfl, rfl⟩
      rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, putLane_diff, hval (.slotLatest kd pl sl)]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
      unfold slotItems
      rw [List.filter_append]
      have hfalse : (it.kind == kd && it.place == pl && it.slot == sl) = false := by
        by_cases h1 : it.kind = kd
        · by_cases h2 : it.place = pl
          · by_cases h3 : it.slot = sl
            · exact absurd ⟨h1.symm, h2.symm, h3.symm⟩ hs
            · simp [beq_eq_false_iff_ne.mpr h3]
          · simp [beq_eq_false_iff_ne.mpr h2]
        · simp [beq_eq_false_iff_ne.mpr h1]
      simp [hfalse]
  | _ =>
    dsimp only [w1]
    rw [putLane_diff, putLane_diff, putLane_diff, hval]
    rfl

private theorem phaseInv_startPlace (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hinv : PhaseInv t env l it 6 ws) :
    PhaseInv t env l it 11 ((startPlace ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  cases hk : it.kind with
  | row =>
    have b_row : (it.kind == .row) = true := by rw [hk]; rfl
    have b_lim : (it.kind == .limit) = false := by rw [hk]; decide
    have b_rul : (it.kind == .rule) = false := by rw [hk]; decide
    have hcs : applyEnv env ws (.lane (.cellLive it.place it.slot)) =
        foldLaneVal t l (.cellLive it.place it.slot) := by rw [hval]; rfl
    have hrc : applyEnv env ws (.lane (.rowCount it.place)) =
        foldLaneVal t l (.rowCount it.place) := by rw [hval]; rfl
    have hev : (startPlace ws it).eval env =
        putLane (putLane (match it.replaces with
            | some y => putLane ws (.rowReplaced it.place it.slot y) true
            | none => ws)
          (.cellLive it.place it.slot)
          ((foldLaneVal t l (.cellLive it.place it.slot)).push it.id it.replaces.isSome))
          (.rowCount it.place) (foldLaneVal t l (.rowCount it.place) + 1) := by
      unfold startPlace
      simp only [b_row, b_lim, b_rul, ↓reduceIte, Bool.false_eq_true,
        Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq, eval_readOverlay]
      cases it.replaces with
      | none =>
        dsimp only [Option.isSome]
        rw [hcs]
        have hrc' : applyEnv env
            (putLane ws (.cellLive it.place it.slot)
              ((foldLaneVal t l (.cellLive it.place it.slot)).push it.id false))
            (.lane (.rowCount it.place)) = foldLaneVal t l (.rowCount it.place) := by
          rw [putLane_diff, hrc]
        rw [hrc']
      | some y =>
        dsimp only [Option.isSome]
        have hcs' : applyEnv env (putLane ws (.rowReplaced it.place it.slot y) true)
            (.lane (.cellLive it.place it.slot)) =
            foldLaneVal t l (.cellLive it.place it.slot) := by
          rw [putLane_diff, hcs]
        rw [hcs']
        have hrc' : applyEnv env
            (putLane (putLane ws (.rowReplaced it.place it.slot y) true)
              (.cellLive it.place it.slot)
              ((foldLaneVal t l (.cellLive it.place it.slot)).push it.id true))
            (.lane (.rowCount it.place)) = foldLaneVal t l (.rowCount it.place) := by
          rw [putLane_diff, putLane_diff, hrc]
        rw [hrc']
    rw [hev]
    refine ⟨?_, ?_⟩
    · cases it.replaces
      · exact putLane_writes_lane (putLane_writes_lane hlane)
      · exact putLane_writes_lane (putLane_writes_lane (putLane_writes_lane hlane))
    · intro k
      cases k with
      | rowReplaced pl sl y =>
        rw [putLane_diff, putLane_diff]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        unfold slotItems
        rw [List.filter_append, List.any_append]
        cases hrep : it.replaces with
        | none =>
          rw [hval (.rowReplaced pl sl y)]
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, slotItems]
          cases (it.place == pl && it.slot == sl) <;> simp [hk, hrep]
        | some z =>
          by_cases hm : pl = it.place ∧ sl = it.slot ∧ y = z
          · rcases hm with ⟨rfl, rfl, rfl⟩
            rw [applyEnv_putLane_self]; simp [hk, hrep]
          · have hne : LaneKey.rowReplaced pl sl y ≠ LaneKey.rowReplaced it.place it.slot z := by
              intro e; cases e; exact hm ⟨rfl, rfl, rfl⟩
            rw [applyEnv_putLane_ne _ _ _ hne, hval (.rowReplaced pl sl y)]
            dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, slotItems]
            by_cases hps : (it.place == pl && it.slot == sl) = true
            · simp only [Bool.and_eq_true, beq_iff_eq] at hps
              have hyz : z ≠ y := fun e => hm ⟨hps.1.symm, hps.2.symm, e.symm⟩
              have hzy : some z ≠ some y := fun e => hyz (Option.some.inj e)
              simp [hk, hps.1, hps.2, hrep, beq_eq_false_iff_ne.mpr hzy]
            · simp [hk, hps]
      | cellLive pl sl =>
        rw [putLane_diff]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        unfold slotItems
        rw [List.filter_append, List.foldl_append]
        by_cases hps : pl = it.place ∧ sl = it.slot
        · rcases hps with ⟨rfl, rfl⟩
          rw [applyEnv_putLane_self]; simp [slotItems, hk]
        · have hne : LaneKey.cellLive pl sl ≠ LaneKey.cellLive it.place it.slot := by
            intro e; cases e; exact hps ⟨rfl, rfl⟩
          rw [applyEnv_putLane_ne _ _ _ hne]
          have hwA : applyEnv env (match it.replaces with
              | some y => putLane ws (.rowReplaced it.place it.slot y) true
              | none => ws) (.lane (.cellLive pl sl)) = foldLaneVal t l (.cellLive pl sl) := by
            cases it.replaces
            · rw [hval]; rfl
            · rw [putLane_diff, hval]; rfl
          rw [hwA]
          have hfalse : (it.place == pl && it.slot == sl) = false := by
            by_cases h1 : it.place = pl
            · by_cases h2 : it.slot = sl
              · exact absurd ⟨h1.symm, h2.symm⟩ hps
              · simp [beq_eq_false_iff_ne.mpr h2]
            · simp [beq_eq_false_iff_ne.mpr h1]
          simp [foldLaneVal, slotItems, hk, hfalse]
      | rowCount pl =>
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [List.filter_append, List.length_append]
        by_cases hpl : pl = it.place
        · subst hpl; rw [applyEnv_putLane_self]; simp [hk]
        · have hne : LaneKey.rowCount pl ≠ LaneKey.rowCount it.place := fun e => hpl (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff]
          have hwA : applyEnv env (match it.replaces with
              | some y => putLane ws (.rowReplaced it.place it.slot y) true
              | none => ws) (.lane (.rowCount pl)) = foldLaneVal t l (.rowCount pl) := by
            cases it.replaces
            · rw [hval]; rfl
            · rw [putLane_diff, hval]; rfl
          rw [hwA]
          simp [foldLaneVal, hk, beq_eq_false_iff_ne.mpr (Ne.symm hpl)]
      | limit pl =>
        rw [putLane_diff, putLane_diff]
        cases it.replaces <;> try rw [putLane_diff]
        all_goals
          rw [hval (.limit pl)]
          dsimp only [tagLt, keyTag, Nat.ble, cond]
          simp [foldLaneVal, startSnocLine, List.filter_append, hk, b_lim]
      | rules pl =>
        rw [putLane_diff, putLane_diff]
        cases it.replaces <;> try rw [putLane_diff]
        all_goals
          rw [hval (.rules pl)]
          dsimp only [tagLt, keyTag, Nat.ble, cond]
          simp [foldLaneVal, startSnocLine, foldSlotRules, List.foldl_append, hk, b_rul]
      | _ =>
        rw [putLane_diff, putLane_diff]
        cases it.replaces <;> try rw [putLane_diff]
        all_goals (rw [hval]; rfl)
  | limit =>
    have b_row : (it.kind == .row) = false := by rw [hk]; decide
    have b_lim : (it.kind == .limit) = true := by rw [hk]; rfl
    have b_rul : (it.kind == .rule) = false := by rw [hk]; decide
    have hev : (startPlace ws it).eval env = putLane ws (.limit it.place) (numOf it) := by
      unfold startPlace; simp [b_row, b_lim, b_rul]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | limit pl =>
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append]
      by_cases hpl : pl = it.place
      · subst hpl
        rw [applyEnv_putLane_self]
        have hf1 : List.filter (fun r : Item => r.kind == .limit && r.place == it.place) [it] = [it] := by
          simp [hk]
        rw [hf1, getLast?_snoc]; rfl
      · have hne : LaneKey.limit pl ≠ LaneKey.limit it.place := fun e => hpl (by cases e; rfl)
        rw [applyEnv_putLane_ne _ _ _ hne, hval (.limit pl)]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        simp [foldLaneVal, hk, beq_eq_false_iff_ne.mpr (Ne.symm hpl)]
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, slotItems, foldSlotRules,
          List.filter_append, List.foldl_append, hk, b_row, b_rul]
  | rule =>
    have b_row : (it.kind == .row) = false := by rw [hk]; decide
    have b_lim : (it.kind == .limit) = false := by rw [hk]; decide
    have b_rul : (it.kind == .rule) = true := by rw [hk]; rfl
    have hcur : applyEnv env ws (.lane (.rules it.place)) = foldLaneVal t l (.rules it.place) := by
      rw [hval]; rfl
    have hev : (startPlace ws it).eval env =
        putLane ws (.rules it.place)
          ((foldLaneVal t l (.rules it.place)).filter (fun r => r.1 != it.slot) ++
            [(it.slot, ruleOf it)]) := by
      unfold startPlace; simp [b_row, b_lim, b_rul, hcur]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | rules pl =>
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      unfold foldSlotRules
      rw [List.foldl_append]
      by_cases hpl : pl = it.place
      · subst hpl
        rw [applyEnv_putLane_self]; simp [hk, Option.all, foldSlotRules]
      · have hne : LaneKey.rules pl ≠ LaneKey.rules it.place := fun e => hpl (by cases e; rfl)
        rw [applyEnv_putLane_ne _ _ _ hne, hval (.rules pl)]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
        simp [foldSlotRules, hk, hpl, Option.all]
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, slotItems,
          List.filter_append, List.foldl_append, hk, b_row, b_lim]
  | _ =>
    have b_row : (it.kind == .row) = false := by rw [hk]; decide
    have b_lim : (it.kind == .limit) = false := by rw [hk]; decide
    have b_rul : (it.kind == .rule) = false := by rw [hk]; decide
    have hev : (startPlace ws it).eval env = ws := by
      unfold startPlace; simp [b_row, b_lim, b_rul]
    rw [hev]
    refine ⟨hlane, ?_⟩
    intro k
    rw [hval k]
    cases k <;> (
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try (simp [foldLaneVal, startSnocLine, slotItems, foldSlotRules,
        List.filter_append, List.foldl_append, hk, b_row, b_lim, b_rul]))

private theorem phaseInv_startQuota (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hchain : PrefixChain l.state.started)
    (hnot : it.id ∉ l.state.started.map (·.id))
    (hcnt : (it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent) →
      ∃ j, it.src = some j ∧ j ∈ l.state.started.map (·.id))
    (hinv : PhaseInv t env l it 11 ws) :
    PhaseInv t env l it 12 ((startQuota ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  have hsrc_in : ∀ {st : List Item}, PrefixChain st → ∀ x ∈ st,
      (x.kind == .row || x.kind == .given || x.kind == .lent) = true →
      ∃ j, x.src = some j ∧ j ∈ st.map (·.id) := by
    intro st hpc
    induction hpc with
    | nil => intro _ hx; cases hx
    | @snoc xs y _ _ _ hycnt _ _ _ ih =>
      intro x hx hxk
      rcases List.mem_append.mp hx with hx1 | hx2
      · obtain ⟨j, hjs, hjm⟩ := ih x hx1 hxk
        exact ⟨j, hjs, by rw [List.map_append]; exact List.mem_append_left _ hjm⟩
      · simp only [List.mem_singleton] at hx2
        subst hx2
        have hor : x.kind = .row ∨ x.kind = .given ∨ x.kind = .lent := by
          rcases Bool.or_eq_true_iff.mp hxk with h12 | h3
          · rcases Bool.or_eq_true_iff.mp h12 with h1 | h2
            · exact Or.inl (beq_iff_eq.mp h1)
            · exact Or.inr (Or.inl (beq_iff_eq.mp h2))
          · exact Or.inr (Or.inr (beq_iff_eq.mp h3))
        obtain ⟨j, hjs, hjm⟩ := hycnt hor
        exact ⟨j, hjs, by rw [List.map_append]; exact List.mem_append_left _ hjm⟩
  have hfilt_old : ∀ who pl,
      List.filter (fun x => x.place == pl &&
        (x.kind == .row || x.kind == .given || x.kind == .lent) &&
        (x.src.bind (rootHolder (l.state.started ++ [it])
          ((l.state.started ++ [it]).length + 1)) == some who)) l.state.started =
      List.filter (fun x => x.place == pl &&
        (x.kind == .row || x.kind == .given || x.kind == .lent) &&
        (x.src.bind (rootHolder l.state.started
          (l.state.started.length + 1)) == some who)) l.state.started := by
    intro who pl
    apply List.filter_congr
    intro x hx
    by_cases hxk : (x.kind == .row || x.kind == .given || x.kind == .lent) = true
    · obtain ⟨j, hjs, hjm⟩ := hsrc_in hchain x hx hxk
      rw [hjs]; simp only [Option.bind]
      rw [hchain.rootHolder_snoc_old hnot hjm]
    · simp [hxk]
  by_cases hq : (it.kind == .row || it.kind == .given || it.kind == .lent) = true
  · have hkor : it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent := by
      rcases Bool.or_eq_true_iff.mp hq with h12 | h3
      · rcases Bool.or_eq_true_iff.mp h12 with h1 | h2
        · exact Or.inl (beq_iff_eq.mp h1)
        · exact Or.inr (Or.inl (beq_iff_eq.mp h2))
      · exact Or.inr (Or.inr (beq_iff_eq.mp h3))
    obtain ⟨j, hsrc, hjmem⟩ := hcnt hkor
    have hjne : j ≠ it.id := fun e => hnot (e ▸ hjmem)
    obtain ⟨xj, hxj, hjeq⟩ := List.mem_map.mp hjmem
    have hfj : find l.state.started j = some xj := hjeq ▸ find_of_mem_nodup hchain.nodup hxj
    obtain ⟨rj, hrj⟩ := hchain.rootHolder_isSome hfj
    have hmj : applyEnv env ws (.lane (.itemMeta j)) = some (rj, chainLength l.state.started j) := by
      rw [hval (.itemMeta j)]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [itemMeta_fold_old hchain hnot hjne]
      simp [foldItemMeta, hfj, hrj]
    have hqr : applyEnv env ws (.lane (.quota rj it.place)) = foldLaneVal t l (.quota rj it.place) := by
      rw [hval]; rfl
    have hev : (startQuota ws it).eval env =
        putLane ws (.quota rj it.place) (foldLaneVal t l (.quota rj it.place) + 1) := by
      unfold startQuota
      simp [hq, hsrc, hmj, hqr]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | quota who pl =>
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append, List.length_append, hfilt_old who pl]
      have hrh_new : rootHolder (l.state.started ++ [it])
          ((l.state.started ++ [it]).length + 1) j = some rj := by
        rw [hchain.rootHolder_snoc_old hnot hjmem, hrj]
      have hrh_new' : rootHolder (l.state.started ++ [it])
          (l.state.started.length + 1 + 1) j = some rj := by
        simpa using hrh_new
      by_cases hwp : who = rj ∧ pl = it.place
      · rcases hwp with ⟨rfl, rfl⟩
        rw [applyEnv_putLane_self]
        simp [foldLaneVal, hq, hsrc, hrh_new']
      · have hne : LaneKey.quota who pl ≠ LaneKey.quota rj it.place := by
          intro e; cases e; exact hwp ⟨rfl, rfl⟩
        rw [applyEnv_putLane_ne _ _ _ hne, hval (.quota who pl)]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
        have hnot_both : it.place = pl → rj = who → False :=
          fun h1 h2 => hwp ⟨h2.symm, h1.symm⟩
        simp [hsrc, hrh_new']
        intro h1 _ h2
        exact hnot_both h1 h2
    | _ =>
      rw [putLane_diff, hval]; rfl
  · have hev : (startQuota ws it).eval env = ws := by
      unfold startQuota; simp [hq]
    rw [hev]
    refine ⟨hlane, ?_⟩
    intro k
    cases k with
    | quota who pl =>
      rw [hval (.quota who pl)]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append, List.length_append, hfilt_old who pl]
      simp [hq]
    | _ =>
      rw [hval]; rfl

private theorem phaseInv_startGov (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hnotEnd : l.state.ended.contains it.id = false)
    (hinv : PhaseInv t env l it 12 ws) :
    PhaseInv t env l it 16 ((startGov ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  have hnotMem : decide (it.id ∈ l.state.ended) = false := by simpa using hnotEnd
  cases hk : it.kind with
  | lane =>
    have b_ln : (it.kind == .lane) = true := by rw [hk]; rfl
    have b_os : (it.kind == .ownerState) = false := by rw [hk]; decide
    have b_ow : (it.kind == .ownership) = false := by rw [hk]; decide
    have hfl : applyEnv env ws (.lane .firstLane) = foldLaneVal t l .firstLane := by
      rw [hval]; rfl
    have hev : (startGov ws it).eval env =
        (if (foldLaneVal t l .firstLane).isNone then putLane ws .firstLane (some it.id) else ws) := by
      unfold startGov; simp [b_ln, b_os, b_ow, hfl]
    rw [hev]
    refine ⟨by split; exact putLane_writes_lane hlane; exact hlane, ?_⟩
    intro k
    cases k with
    | firstLane =>
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      by_cases hnone : (foldLaneVal t l .firstLane).isNone = true
      · simp only [hnone, ↓reduceIte, applyEnv_putLane_self, foldLaneVal, startSnocLine,
          List.find?_append] at hnone ⊢
        cases hf : List.find? (fun r : Item => r.kind == .lane) l.state.started with
        | none => simp [hk]
        | some r => simp [hf] at hnone
      · simp only [hnone, Bool.false_eq_true, ↓reduceIte]
        rw [hfl]
        simp only [foldLaneVal, startSnocLine, List.find?_append] at hnone ⊢
        cases hf : List.find? (fun r : Item => r.kind == .lane) l.state.started with
        | none => simp [hf] at hnone
        | some r => rfl
    | _ =>
      split <;> try rw [putLane_diff]
      all_goals (
        rw [hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try (simp [foldLaneVal, startSnocLine, List.filter_append, hk, b_os, b_ow]))
  | ownerState =>
    have b_ln : (it.kind == .lane) = false := by rw [hk]; decide
    have b_os : (it.kind == .ownerState) = true := by rw [hk]; rfl
    have b_ow : (it.kind == .ownership) = false := by rw [hk]; decide
    have hev : (startGov ws it).eval env = putLane ws .ownerState (some it) := by
      unfold startGov; simp [b_ln, b_os, b_ow]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | ownerState =>
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [applyEnv_putLane_self, List.filter_append]
      have hf1 : List.filter (fun r : Item => r.kind == .ownerState) [it] = [it] := by simp [hk]
      rw [hf1, getLast?_snoc]
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, List.find?_append, List.filter_append, hk, b_ln, b_ow]
  | ownership =>
    have b_ln : (it.kind == .lane) = false := by rw [hk]; decide
    have b_os : (it.kind == .ownerState) = false := by rw [hk]; decide
    have b_ow : (it.kind == .ownership) = true := by rw [hk]; rfl
    have hend : applyEnv env ws (.lane (.ended it.id)) = false := by
      rw [hval]; exact hnotEnd
    have hlo : applyEnv env ws (.lane .liveOwnerships) = foldLaneVal t l .liveOwnerships := by
      rw [hval]; rfl
    have hpo : applyEnv env ws (.lane (.partyOwners it.holder)) =
        foldLaneVal t l (.partyOwners it.holder) := by
      rw [hval]; rfl
    have hev : (startGov ws it).eval env =
        putLane (putLane ws .liveOwnerships (foldLaneVal t l .liveOwnerships ++ [it]))
          (.partyOwners it.holder) (foldLaneVal t l (.partyOwners it.holder) ++ [it.id]) := by
      unfold startGov
      simp only [b_ln, b_os, b_ow, Bool.false_eq_true, ↓reduceIte, Query.eval_bind_monad,
        Query.eval_pure_monad, readOverlayLane_eq, eval_readOverlay, hend, hlo]
      have hpo' : applyEnv env
          (putLane ws .liveOwnerships (foldLaneVal t l .liveOwnerships ++ [it]))
          (.lane (.partyOwners it.holder)) = foldLaneVal t l (.partyOwners it.holder) := by
        rw [putLane_diff, hpo]
      rw [hpo']
    rw [hev]
    refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
    intro k
    cases k with
    | liveOwnerships =>
      rw [putLane_diff, applyEnv_putLane_self]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      simp [foldLaneVal, startSnocLine, List.filter_append, hk, hnotEnd, hnotMem]
    | partyOwners who =>
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append, List.map_append]
      by_cases hw : who = it.holder
      · subst hw; rw [applyEnv_putLane_self]; simp [hk, hnotEnd, hnotMem]
      · have hne : LaneKey.partyOwners who ≠ LaneKey.partyOwners it.holder :=
          fun e => hw (by cases e; rfl)
        rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hval (.partyOwners who)]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
        simp [hk, beq_eq_false_iff_ne.mpr (Ne.symm hw)]
    | _ =>
      rw [putLane_diff, putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, List.find?_append, List.filter_append, hk, b_ln, b_os]
  | _ =>
    have b_ln : (it.kind == .lane) = false := by rw [hk]; decide
    have b_os : (it.kind == .ownerState) = false := by rw [hk]; decide
    have b_ow : (it.kind == .ownership) = false := by rw [hk]; decide
    have hev : (startGov ws it).eval env = ws := by
      unfold startGov; simp [b_ln, b_os, b_ow]
    rw [hev]
    refine ⟨hlane, ?_⟩
    intro k
    rw [hval k]
    cases k <;> (
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try (simp [foldLaneVal, startSnocLine, List.find?_append, List.filter_append, hk, b_ln, b_os, b_ow]))

private theorem phaseInv_startRights (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hnotEnd : l.state.ended.contains it.id = false)
    (hinv : PhaseInv t env l it 16 ws) :
    PhaseInv t env l it 17 ((startRights ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  have hnotMem : decide (it.id ∈ l.state.ended) = false := by simpa using hnotEnd
  by_cases hgl : (it.kind == .given || it.kind == .lent) = true
  · cases hpay : it.payload with
    | names c sig =>
      have hev : (startRights ws it).eval env = ws := by
        unfold startRights; simp [hgl, hpay]
      rw [hev]
      refine ⟨hlane, ?_⟩
      intro k
      cases k with
      | rightsByHolderPart who part =>
        rw [hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        simp [foldLaneVal, startSnocLine, List.filter_append, isPartRight, hgl, hpay]
      | _ => rw [hval]; rfl
    | body b =>
      cases hb : b with
      | right r =>
        have hend : applyEnv env ws (.lane (.ended it.id)) = false := by
          rw [hval]; exact hnotEnd
        have hcur : applyEnv env ws (.lane (.rightsByHolderPart it.holder r.part)) =
            foldLaneVal t l (.rightsByHolderPart it.holder r.part) := by
          rw [hval]; rfl
        have hev : (startRights ws it).eval env =
            putLane ws (.rightsByHolderPart it.holder r.part)
              (foldLaneVal t l (.rightsByHolderPart it.holder r.part) ++ [it.id]) := by
          unfold startRights; simp [hgl, hpay, hb, hend, hcur]
        rw [hev]
        refine ⟨putLane_writes_lane hlane, ?_⟩
        intro k
        cases k with
        | rightsByHolderPart who part =>
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
          rw [List.filter_append, List.map_append]
          by_cases hwp : who = it.holder ∧ part = r.part
          · rcases hwp with ⟨rfl, rfl⟩
            rw [applyEnv_putLane_self]; simp [isPartRight, hgl, hpay, hb, hnotEnd, hnotMem]
          · have hne : LaneKey.rightsByHolderPart who part ≠
                LaneKey.rightsByHolderPart it.holder r.part := by
              intro e; cases e; exact hwp ⟨rfl, rfl⟩
            rw [applyEnv_putLane_ne _ _ _ hne, hval (.rightsByHolderPart who part)]
            dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
            have hfalse : (it.holder == who && (r.part == part)) = false := by
              by_cases h1 : it.holder = who
              · have h2 : r.part ≠ part := fun e => hwp ⟨h1.symm, e.symm⟩
                simp [beq_eq_false_iff_ne.mpr h2]
              · simp [beq_eq_false_iff_ne.mpr h1]
            have hnot_both : it.holder = who → r.part = part → False :=
              fun h1 h2 => hwp ⟨h1.symm, h2.symm⟩
            simp [isPartRight, hgl, hpay, hb]
            intro _ h1 h2; exact False.elim (hnot_both h1 h2)
        | _ =>
          rw [putLane_diff, hval]; rfl
      | _ =>
        have hev : (startRights ws it).eval env = ws := by
          unfold startRights; simp [hgl, hpay, hb]
        rw [hev]
        refine ⟨hlane, ?_⟩
        intro k
        cases k with
        | rightsByHolderPart who part =>
          rw [hval]
          dsimp only [tagLt, keyTag, Nat.ble, cond]
          simp [foldLaneVal, startSnocLine, List.filter_append, isPartRight, hgl, hpay, hb]
        | _ => rw [hval]; rfl
  · have hev : (startRights ws it).eval env = ws := by
      unfold startRights; simp [hgl]
    rw [hev]
    refine ⟨hlane, ?_⟩
    intro k
    cases k with
    | rightsByHolderPart who part =>
      rw [hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      simp [foldLaneVal, startSnocLine, List.filter_append, hgl]
    | _ => rw [hval]; rfl

private theorem minChallengeTime_snoc (t : Table) (p : Nat) (xs : List Item) (it : Item) :
    minChallengeTime t p (xs ++ [it]) =
      let c1 := match it.holder with
        | .person hp => if hp == p && answers t p it then none else minChallengeTime t p xs
        | _ => minChallengeTime t p xs
      match it.kind, it.payload with
      | .challenge, .body (.person q) =>
        if q == p then
          some (match c1 with | none => it.stamp.time | some m => min m it.stamp.time)
        else c1
      | _, _ => c1 := by
  unfold minChallengeTime
  rw [List.foldl_append]
  rfl

private theorem phaseInv_startChallenge (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hinv : PhaseInv t env l it 17 ws) :
    PhaseInv t env l it 18 ((startChallenge t ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  let c1Fn (x : Nat) : Option Nat :=
    match it.holder with
    | .person hp => if hp == x && answers t x it then none else minChallengeTime t x l.state.started
    | _ => minChallengeTime t x l.state.started
  have hstep2 : ∀ (ws1 : List TWrite),
      (∀ w ∈ ws1, ∃ lk, w.1 = TableKey.lane lk) →
      (∀ x, applyEnv env ws1 (.lane (.challenge x)) = c1Fn x) →
      (∀ k : LaneKey, keyTag k ≠ 17 → applyEnv env ws1 (.lane k) = applyEnv env ws (.lane k)) →
      PhaseInv t env l it 18
        ((match it.kind, it.payload with
          | .challenge, .body (.person q) => do
            let cur? ← readOverlayLane ws1 (.challenge q)
            let next := match cur? with
              | none => some it.stamp.time
              | some tm => some (min tm it.stamp.time)
            pure (putLane ws1 (.challenge q) next)
          | _, _ => pure ws1).eval env) := by
    intro ws1 hws1_lane hws1_val hws1_other
    cases hk : it.kind with
    | challenge =>
      cases hpay : it.payload with
      | body b =>
        cases hb : b with
        | person q =>
          simp only [Query.eval_bind_monad, Query.eval_pure_monad,
            readOverlayLane_eq, eval_readOverlay]
          refine ⟨putLane_writes_lane hws1_lane, ?_⟩
          intro k
          cases k with
          | challenge p =>
            dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
            rw [minChallengeTime_snoc]
            simp only [hk, hpay, hb]
            by_cases hqp : q = p
            · subst hqp
              rw [applyEnv_putLane_self, hws1_val]
              simp only [beq_self_eq_true, ↓reduceIte]
              have hc1_eq : (match it.holder with
                  | .person hp =>
                    if (hp == q && answers t q it) = true then none
                    else minChallengeTime t q l.state.started
                  | _ => minChallengeTime t q l.state.started) = c1Fn q := by
                cases hh : it.holder <;> simp [c1Fn, hh]
              rw [hc1_eq]
              cases c1Fn q <;> rfl
            · have hne : LaneKey.challenge p ≠ LaneKey.challenge q :=
                fun e => hqp (by cases e; rfl)
              rw [applyEnv_putLane_ne _ _ _ hne, hws1_val]
              simp only [beq_eq_false_iff_ne.mpr hqp, Bool.false_eq_true, ↓reduceIte]
              rfl
          | _ =>
            rw [putLane_diff, hws1_other _ (by dsimp only [keyTag]; decide), hval]; rfl
        | _ =>
          simp only [Query.eval_pure_monad]
          refine ⟨hws1_lane, ?_⟩
          intro k
          cases k with
          | challenge p =>
            dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
            rw [minChallengeTime_snoc]
            simp only [hk, hpay, hb]
            exact hws1_val p
          | _ =>
            rw [hws1_other _ (by dsimp only [keyTag]; decide), hval]; rfl
      | names c sig =>
        simp only [Query.eval_pure_monad]
        refine ⟨hws1_lane, ?_⟩
        intro k
        cases k with
        | challenge p =>
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
          rw [minChallengeTime_snoc]
          simp only [hk, hpay]
          exact hws1_val p
        | _ =>
          rw [hws1_other _ (by dsimp only [keyTag]; decide), hval]; rfl
    | _ =>
      simp only [Query.eval_pure_monad]
      refine ⟨hws1_lane, ?_⟩
      intro k
      cases k with
      | challenge p =>
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [minChallengeTime_snoc]
        simp only [hk]
        exact hws1_val p
      | _ =>
        rw [hws1_other _ (by dsimp only [keyTag]; decide), hval]; rfl
  unfold startChallenge
  cases hhold : it.holder with
  | person hp =>
    by_cases ha : answers t hp it = true
    · simp only [ha, ↓reduceIte]
      refine hstep2 _ (putLane_writes_lane hlane) ?_ ?_
      · intro x
        dsimp only [c1Fn]; rw [hhold]
        by_cases hhp : hp = x
        · subst hhp; simp [ha]
        · have hne : LaneKey.challenge x ≠ LaneKey.challenge hp :=
            fun e => hhp (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, hval (.challenge x)]
          simp [beq_eq_false_iff_ne.mpr hhp]; rfl
      · intro k hk17
        exact applyEnv_putLane_ne _ _ _ (fun e => hk17 (e ▸ rfl))
    · simp only [ha, Bool.false_eq_true, ↓reduceIte]
      refine hstep2 ws hlane ?_ (fun _ _ => rfl)
      intro x
      dsimp only [c1Fn]; rw [hhold]
      by_cases hhp : hp = x
      · subst hhp; rw [hval (.challenge hp)]; simp [ha]; rfl
      · rw [hval (.challenge x)]; simp [beq_eq_false_iff_ne.mpr hhp]; rfl
  | _ =>
    refine hstep2 ws hlane ?_ (fun _ _ => rfl)
    intro x
    dsimp only [c1Fn]; rw [hhold, hval (.challenge x)]; rfl

private theorem phaseInv_startBase (t : Table) (env : (k : TableKey) → TableVal k)
    (l : Line) (it : Item) (ws : List TWrite)
    (hnotEnd : l.state.ended.contains it.id = false)
    (hinv : PhaseInv t env l it 18 ws) :
    PhaseInv t env l it 27 ((startBase ws it).eval env) := by
  rcases hinv with ⟨hlane, hval⟩
  have hnotMem : decide (it.id ∈ l.state.ended) = false := by simpa using hnotEnd
  have hend : applyEnv env ws (.lane (.ended it.id)) = false := by
    rw [hval]; exact hnotEnd
  cases hk : it.kind with
  | key =>
    have b1 : (it.kind == .key) = true := by rw [hk]; rfl
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    cases hhold : it.holder with
    | person p =>
      have hlk : applyEnv env ws (.lane (.liveKeys p)) = foldLaneVal t l (.liveKeys p) := by
        rw [hval]; rfl
      have hev : (startBase ws it).eval env =
          putLane (putLane ws (.everHadKey p) true) (.liveKeys p)
            (foldLaneVal t l (.liveKeys p) ++ [(it.id, numOf it)]) := by
        unfold startBase
        simp only [b1, b2, b3, b4, b5, b6, b7, b8, hhold, Bool.false_eq_true, ↓reduceIte,
          Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq, eval_readOverlay]
        have he1 : applyEnv env (putLane ws (.everHadKey p) true) (.lane (.ended it.id)) = false := by
          rw [putLane_diff, hend]
        have hlk1 : applyEnv env (putLane ws (.everHadKey p) true) (.lane (.liveKeys p)) =
            foldLaneVal t l (.liveKeys p) := by
          rw [putLane_diff, hlk]
        simp [he1, hlk1]
      rw [hev]
      refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
      intro k
      cases k with
      | everHadKey q =>
        rw [putLane_diff]
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [List.any_append]
        by_cases hqp : q = p
        · subst hqp; rw [applyEnv_putLane_self]; simp [hk, hhold]
        · have hne : LaneKey.everHadKey q ≠ LaneKey.everHadKey p := fun e => hqp (by cases e; rfl)
          have hne' : Party.person p ≠ Party.person q := fun e => hqp (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, hval (.everHadKey q)]
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
          simp [hk, hhold, beq_eq_false_iff_ne.mpr hne']
      | liveKeys q =>
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [List.filter_append, List.map_append]
        by_cases hqp : q = p
        · subst hqp; rw [applyEnv_putLane_self]; simp [hk, hhold, hnotEnd, hnotMem]
        · have hne : LaneKey.liveKeys q ≠ LaneKey.liveKeys p := fun e => hqp (by cases e; rfl)
          have hne' : Party.person p ≠ Party.person q := fun e => hqp (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hval (.liveKeys q)]
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
          simp [hk, hhold, beq_eq_false_iff_ne.mpr hne']
      | _ =>
        rw [putLane_diff, putLane_diff, hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try rfl
        all_goals
          simp [foldLaneVal, startSnocLine, foldGlobalRules,
            List.any_append, List.filter_append, List.foldl_append,
            hk, b2, b3, b4, b5, b6, b7, b8]
    | _ =>
      have hev : (startBase ws it).eval env = ws := by
        unfold startBase
        simp [b1, b2, b3, b4, b5, b6, b7, b8, hhold]
      rw [hev]
      refine ⟨hlane, ?_⟩
      intro k; rw [hval k]
      cases k <;> (
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try (simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b3, b4, b5, b6, b7, b8, hhold]))
  | signInWay =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = true := by rw [hk]; rfl
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hbw : applyEnv env ws (.lane .baseWays) = foldLaneVal t l .baseWays := by
      rw [hval]; rfl
    cases hnum : numOf it with
    | some n =>
      have hev : (startBase ws it).eval env =
          putLane ws .baseWays (foldLaneVal t l .baseWays ++ [(it.id, n)]) := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hnum, hend, hbw]
      rw [hev]
      refine ⟨putLane_writes_lane hlane, ?_⟩
      intro k
      cases k with
      | baseWays =>
        rw [applyEnv_putLane_self]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        simp [foldLaneVal, startSnocLine, List.filter_append, List.filterMap_append,
          hk, hnotEnd, hnotMem, hnum]
      | _ =>
        rw [putLane_diff, hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try rfl
        all_goals
          simp [foldLaneVal, startSnocLine, foldGlobalRules,
            List.any_append, List.filter_append, List.foldl_append,
            hk, b1, b3, b4, b5, b6, b7, b8]
    | none =>
      have hev : (startBase ws it).eval env = ws := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hnum]
      rw [hev]
      refine ⟨hlane, ?_⟩
      intro k; rw [hval k]
      cases k <;> (
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try (simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.filterMap_append, List.foldl_append,
          hk, b1, b2, b3, b4, b5, b6, b7, b8, hnotEnd, hnotMem, hnum]))
  | lendMax =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = true := by rw [hk]; rfl
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hev : (startBase ws it).eval env = putLane ws .baseMaxLends (numOf it) := by
      unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | baseMaxLends =>
      rw [applyEnv_putLane_self]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append]
      have hf1 : List.filter (fun r : Item => r.kind == .lendMax) [it] = [it] := by simp [hk]
      rw [hf1, getLast?_snoc]; rfl
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b4, b5, b6, b7, b8]
  | cap =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = true := by rw [hk]; rfl
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hev : (startBase ws it).eval env = putLane ws .baseCap (numOf it) := by
      unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | baseCap =>
      rw [applyEnv_putLane_self]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append]
      have hf1 : List.filter (fun r : Item => r.kind == .cap) [it] = [it] := by simp [hk]
      rw [hf1, getLast?_snoc]; rfl
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b3, b5, b6, b7, b8]
  | globalRule =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = true := by rw [hk]; rfl
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hgr : applyEnv env ws (.lane .baseGlobalRules) = foldLaneVal t l .baseGlobalRules := by
      rw [hval]; rfl
    have hev : (startBase ws it).eval env =
        putLane ws .baseGlobalRules
          ((foldLaneVal t l .baseGlobalRules).filter (fun r => r.1 != (it.place, it.slot)) ++
            [((it.place, it.slot), ruleOf it)]) := by
      unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hgr]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | baseGlobalRules =>
      rw [applyEnv_putLane_self]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      simp [foldLaneVal, startSnocLine, foldGlobalRules, List.foldl_append, hk]
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine,
          List.any_append, List.filter_append,
          hk, b1, b2, b3, b4, b6, b7, b8]
  | lanesBy =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = true := by rw [hk]; rfl
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hev : (startBase ws it).eval env =
        putLane ws .baseLanesByRight ((numOf it).any (· != 0)) := by
      unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8]
    rw [hev]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    intro k
    cases k with
    | baseLanesByRight =>
      rw [applyEnv_putLane_self]
      dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
      rw [List.filter_append]
      have hf1 : List.filter (fun r : Item => r.kind == .lanesBy) [it] = [it] := by simp [hk]
      rw [hf1, getLast?_snoc]; rfl
    | _ =>
      rw [putLane_diff, hval]
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try rfl
      all_goals
        simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b3, b4, b5, b7, b8]
  | vault =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = true := by rw [hk]; rfl
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    cases hhold : it.holder with
    | person p =>
      have hev : (startBase ws it).eval env = putLane ws (.personSignedIn p) true := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hhold]
      rw [hev]
      refine ⟨putLane_writes_lane hlane, ?_⟩
      intro k
      cases k with
      | personSignedIn q =>
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [List.any_append]
        by_cases hqp : q = p
        · subst hqp; rw [applyEnv_putLane_self]; simp [hk, hhold]
        · have hne : LaneKey.personSignedIn q ≠ LaneKey.personSignedIn p :=
            fun e => hqp (by cases e; rfl)
          have hne' : Party.person p ≠ Party.person q := fun e => hqp (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, hval (.personSignedIn q)]
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
          simp [hk, hhold, beq_eq_false_iff_ne.mpr hne']
      | _ =>
        rw [putLane_diff, hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try rfl
        all_goals
          simp [foldLaneVal, startSnocLine, foldGlobalRules,
            List.any_append, List.filter_append, List.foldl_append,
            hk, b1, b2, b3, b4, b5, b6, b8]
    | _ =>
      have hev : (startBase ws it).eval env = ws := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hhold]
      rw [hev]
      refine ⟨hlane, ?_⟩
      intro k; rw [hval k]
      cases k <;> (
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try (simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b3, b4, b5, b6, b7, b8, hhold]))
  | maker =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = true := by rw [hk]; rfl
    cases hhold : it.holder with
    | person p =>
      have hpm : applyEnv env ws (.lane (.personMakers p)) = foldLaneVal t l (.personMakers p) := by
        rw [hval]; rfl
      have hev : (startBase ws it).eval env =
          putLane ws (.personMakers p) (foldLaneVal t l (.personMakers p) ++ [it.id]) := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hhold, hend, hpm]
      rw [hev]
      refine ⟨putLane_writes_lane hlane, ?_⟩
      intro k
      cases k with
      | personMakers q =>
        dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal, startSnocLine]
        rw [List.filter_append, List.map_append]
        by_cases hqp : q = p
        · subst hqp; rw [applyEnv_putLane_self]; simp [hk, hhold, hnotEnd, hnotMem]
        · have hne : LaneKey.personMakers q ≠ LaneKey.personMakers p :=
            fun e => hqp (by cases e; rfl)
          have hne' : Party.person p ≠ Party.person q := fun e => hqp (by cases e; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, hval (.personMakers q)]
          dsimp only [tagLt, keyTag, Nat.ble, cond, foldLaneVal]
          simp [hk, hhold, beq_eq_false_iff_ne.mpr hne']
      | _ =>
        rw [putLane_diff, hval]
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try rfl
        all_goals
          simp [foldLaneVal, startSnocLine, foldGlobalRules,
            List.any_append, List.filter_append, List.foldl_append,
            hk, b1, b2, b3, b4, b5, b6, b7]
    | _ =>
      have hev : (startBase ws it).eval env = ws := by
        unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8, hhold]
      rw [hev]
      refine ⟨hlane, ?_⟩
      intro k; rw [hval k]
      cases k <;> (
        dsimp only [tagLt, keyTag, Nat.ble, cond]
        try (simp [foldLaneVal, startSnocLine, foldGlobalRules,
          List.any_append, List.filter_append, List.foldl_append,
          hk, b1, b2, b3, b4, b5, b6, b7, b8, hhold]))
  | _ =>
    have b1 : (it.kind == .key) = false := by rw [hk]; decide
    have b2 : (it.kind == .signInWay) = false := by rw [hk]; decide
    have b3 : (it.kind == .lendMax) = false := by rw [hk]; decide
    have b4 : (it.kind == .cap) = false := by rw [hk]; decide
    have b5 : (it.kind == .globalRule) = false := by rw [hk]; decide
    have b6 : (it.kind == .lanesBy) = false := by rw [hk]; decide
    have b7 : (it.kind == .vault) = false := by rw [hk]; decide
    have b8 : (it.kind == .maker) = false := by rw [hk]; decide
    have hev : (startBase ws it).eval env = ws := by
      unfold startBase; simp [b1, b2, b3, b4, b5, b6, b7, b8]
    rw [hev]
    refine ⟨hlane, ?_⟩
    intro k; rw [hval k]
    cases k <;> (
      dsimp only [tagLt, keyTag, Nat.ble, cond]
      try (simp [foldLaneVal, startSnocLine, foldGlobalRules,
        List.any_append, List.filter_append, List.foldl_append,
        hk, b1, b2, b3, b4, b5, b6, b7, b8]))

/-- Starting one item `it` via `pushStartWrites` updates every `LaneKey` to match
`l.state.started ++ [it]`. -/
theorem pushStartWrites_matches (t : Table) (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (l : Line) (it : Item)
    (hmatch : ∀ k : LaneKey, applyEnv env ws (.lane k) = foldLaneVal t l k)
    (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk)
    (hchain : PrefixChain l.state.started)
    (hnot : it.id ∉ l.state.started.map (·.id))
    (hnotEnd : l.state.ended.contains it.id = false)
    (hhang : it.hangs = true → ∃ j, it.src = some j ∧ j ∈ l.state.started.map (·.id))
    (hcnt : (it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent) →
      ∃ j, it.src = some j ∧ j ∈ l.state.started.map (·.id)) :
    let ws' := (pushStartWrites t ws it).eval env
    let l' : Line := { l with state := { l.state with started := l.state.started ++ [it] } }
    (∀ w ∈ ws', ∃ lk, w.1 = TableKey.lane lk) ∧
    (∀ k : LaneKey, applyEnv env ws' (.lane k) = foldLaneVal t l' k) := by
  dsimp only
  unfold pushStartWrites
  simp only [Query.eval_bind_monad]
  have h0 : PhaseInv t env l it 3 ws := by
    refine ⟨hlane, fun k => ?_⟩
    rw [hmatch k]
    cases k <;> rfl
  have h1 := phaseInv_startCore t env l it ws hchain hnot hhang h0
  have h2 := phaseInv_startPlace t env l it _ h1
  have h3 := phaseInv_startQuota t env l it _ hchain hnot hcnt h2
  have h4 := phaseInv_startGov t env l it _ hnotEnd h3
  have h5 := phaseInv_startRights t env l it _ hnotEnd h4
  have h6 := phaseInv_startChallenge t env l it _ h5
  have h7 := phaseInv_startBase t env l it _ hnotEnd h6
  refine ⟨h7.1, fun k => ?_⟩
  have hk := h7.2 k
  rw [tagLt_27 k] at hk
  exact hk

/-! ## Single-item end preservation (`pushEndWrites`) -/

private theorem contains_snoc_eq (ended : List Id) (e r : Id) :
    (ended ++ [e]).contains r = (ended.contains r || (r == e)) := by
  simp only [List.contains_append, List.contains_cons, List.contains_nil, Bool.or_false]

private theorem filter_ended_snoc (xs : List Item) (ended : List Id) (e : Id)
    (P : Item → Bool) :
    xs.filter (fun r => P r && !(ended ++ [e]).contains r.id) =
    (xs.filter (fun r => P r && !ended.contains r.id)).filter (fun r => r.id != e) := by
  rw [List.filter_filter]
  apply List.filter_congr
  intro r _
  rw [contains_snoc_eq]
  by_cases hre : r.id = e
  · simp [hre]
  · simp [bne_iff_ne.mpr hre, beq_eq_false_iff_ne.mpr hre]

private theorem filter_id_ne_noop {xs : List Item} {e : Id}
    (hnone : ∀ r ∈ xs, r.id ≠ e) :
    xs.filter (fun r => r.id != e) = xs := by
  induction xs with
  | nil => rfl
  | cons r rs ih =>
    have hr : (r.id != e) = true := bne_iff_ne.mpr (hnone r (List.Mem.head _))
    simp [hr, ih (fun x hx => hnone x (List.Mem.tail _ hx))]

private theorem filter_map_id_ne (xs : List Item) (e : Id) :
    (xs.map (·.id)).filter (· != e) = (xs.filter (fun r => r.id != e)).map (·.id) := by
  induction xs with
  | nil => rfl
  | cons r rs ih =>
    by_cases h : (r.id != e) = true <;> simp [h, ih]

private theorem filter_map_pair_ne {β : Type} (xs : List Item) (f : Item → β) (e : Id) :
    (xs.map (fun r => (r.id, f r))).filter (fun x => x.1 != e) =
    (xs.filter (fun r => r.id != e)).map (fun r => (r.id, f r)) := by
  induction xs with
  | nil => rfl
  | cons r rs ih =>
    by_cases h : (r.id != e) = true <;> simp [h, ih]

private theorem filter_filterMap_way_ne (xs : List Item) (e : Id) :
    (xs.filterMap (fun r => (numOf r).map (r.id, ·))).filter (fun x => x.1 != e) =
    (xs.filter (fun r => r.id != e)).filterMap (fun r => (numOf r).map (r.id, ·)) := by
  induction xs with
  | nil => rfl
  | cons r rs ih =>
    by_cases h : (r.id != e) = true
    · simp only [h, List.filter_cons_of_pos, List.filterMap_cons]
      cases numOf r with
      | none => exact ih
      | some n => simp [h, ih]
    · simp only [h, Bool.false_eq_true, not_false_eq_true, List.filter_cons_of_neg,
        List.filterMap_cons]
      cases numOf r with
      | none => exact ih
      | some n => simp [h, ih]

/-- Ending one id `e` via `pushEndWrites` updates every `LaneKey` to match
`l.state.ended ++ [e]`. -/
theorem pushEndWrites_matches (t : Table) (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (l : Line) (e : Id)
    (hmatch : ∀ k : LaneKey, applyEnv env ws (.lane k) = foldLaneVal t l k)
    (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk)
    (hnodup : (l.state.started.map (·.id)).Nodup) :
    let ws' := (pushEndWrites ws e).eval env
    let l' : Line := { l with state := { l.state with ended := l.state.ended ++ [e] } }
    (∀ w ∈ ws', ∃ lk, w.1 = TableKey.lane lk) ∧
    (∀ k : LaneKey, applyEnv env ws' (.lane k) = foldLaneVal t l' k) := by
  dsimp only
  let l' : Line := { l with state := { l.state with ended := l.state.ended ++ [e] } }
  unfold pushEndWrites
  simp only [Query.eval_bind_monad, readOverlayLane_eq, eval_readOverlay]
  have hitem : applyEnv env (putLane ws (.ended e) true) (.lane (.item e)) =
      find l.state.started e := by
    rw [putLane_diff, hmatch (.item e)]; rfl
  rw [hitem]
  cases hf : find l.state.started e with
  | none =>
    simp only [Query.eval_pure_monad]
    refine ⟨putLane_writes_lane hlane, ?_⟩
    have hno_mem : ∀ r ∈ l.state.started, r.id ≠ e := by
      intro r hr heq
      have hmem : e ∈ l.state.started.map (·.id) := heq ▸ List.mem_map_of_mem hr
      have his := (find_isSome_iff_mem_ids).mpr hmem
      rw [hf] at his; cases his
    intro k
    cases k with
    | ended i =>
      dsimp only [foldLaneVal]
      rw [contains_snoc_eq]
      by_cases hi : i = e
      · subst hi; simp
      · have hne : LaneKey.ended i ≠ LaneKey.ended e := fun eq => hi (by cases eq; rfl)
        rw [applyEnv_putLane_ne _ _ _ hne, hmatch (.ended i)]
        simp [foldLaneVal, beq_eq_false_iff_ne.mpr hi]
    | liveOwnerships =>
      rw [putLane_diff, hmatch .liveOwnerships]
      dsimp only [foldLaneVal]
      rw [filter_ended_snoc, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | liveKeys p =>
      rw [putLane_diff, hmatch (.liveKeys p)]
      dsimp only [foldLaneVal]
      have h1 := filter_ended_snoc l.state.started l.state.ended e
        (fun r => r.kind == .key && r.holder == .person p)
      simp only [Bool.and_assoc] at h1 ⊢
      rw [h1, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | partyOwners who =>
      rw [putLane_diff, hmatch (.partyOwners who)]
      dsimp only [foldLaneVal]
      have h1 := filter_ended_snoc l.state.started l.state.ended e
        (fun r => r.kind == .ownership && r.holder == who)
      simp only [Bool.and_assoc] at h1 ⊢
      rw [h1, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | rightsByHolderPart who part =>
      rw [putLane_diff, hmatch (.rightsByHolderPart who part)]
      dsimp only [foldLaneVal]
      have h1 := filter_ended_snoc l.state.started l.state.ended e
        (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who && isPartRight r part)
      simp only [Bool.and_assoc] at h1 ⊢
      rw [h1, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | baseWays =>
      rw [putLane_diff, hmatch .baseWays]
      dsimp only [foldLaneVal]
      rw [filter_ended_snoc, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | personMakers p =>
      rw [putLane_diff, hmatch (.personMakers p)]
      dsimp only [foldLaneVal]
      have h1 := filter_ended_snoc l.state.started l.state.ended e
        (fun r => r.kind == .maker && r.holder == .person p)
      simp only [Bool.and_assoc] at h1 ⊢
      rw [h1, filter_id_ne_noop (fun r hr => hno_mem r (List.mem_filter.mp hr).1)]
    | _ =>
      rw [putLane_diff, hmatch]; rfl
  | some it =>
    have hit_uniq : ∀ r ∈ l.state.started, r.id = e → r = it := by
      intro r hr heq
      have hfr : find l.state.started e = some r := heq ▸ find_of_mem_nodup hnodup hr
      rw [hf] at hfr; exact (Option.some.inj hfr).symm
    let wsE := putLane ws (.ended e) true
    have hend_key : ∀ (wsX : List TWrite),
        (∀ i, applyEnv env wsX (.lane (.ended i)) = applyEnv env wsE (.lane (.ended i))) →
        ∀ i, applyEnv env wsX (.lane (.ended i)) = foldLaneVal t l' (.ended i) := by
      intro wsX hsame i
      rw [hsame i]
      dsimp only [wsE, foldLaneVal]
      rw [contains_snoc_eq]
      by_cases hi : i = e
      · subst hi; simp
      · have hne : LaneKey.ended i ≠ LaneKey.ended e := fun eq => hi (by cases eq; rfl)
        rw [applyEnv_putLane_ne _ _ _ hne, hmatch (.ended i)]
        simp [foldLaneVal, beq_eq_false_iff_ne.mpr hi]
    have hnoop_pred : ∀ (P : Item → Bool), P it = false →
        l.state.started.filter (fun r => P r && !(l.state.ended ++ [e]).contains r.id) =
        l.state.started.filter (fun r => P r && !l.state.ended.contains r.id) := by
      intro P hP
      rw [filter_ended_snoc]
      apply filter_id_ne_noop
      intro r hr heq
      have hrit := hit_uniq r (List.mem_filter.mp hr).1 heq
      have hPr : P r = true := (Bool.and_eq_true_iff.mp (List.mem_filter.mp hr).2).1
      rw [hrit, hP] at hPr; cases hPr
    -- Helper when no live-list table is modified beyond `wsE`
    have hwsE_only :
        (it.kind == .ownership) = false →
        (∀ who part, ((it.kind == .given || it.kind == .lent) && it.holder == who &&
          isPartRight it part) = false) →
        (∀ p, (it.kind == .key && it.holder == .person p) = false) →
        (it.kind == .signInWay) = false →
        (∀ p, (it.kind == .maker && it.holder == .person p) = false) →
        (∀ w ∈ wsE, ∃ lk, w.1 = TableKey.lane lk) ∧
        (∀ k : LaneKey, applyEnv env wsE (.lane k) = foldLaneVal t l' k) := by
      intro b_ow b_rt b_ky b_sw b_mk
      refine ⟨putLane_writes_lane hlane, ?_⟩
      intro k
      cases k with
      | ended i => exact hend_key wsE (fun _ => rfl) i
      | liveOwnerships =>
        dsimp only [wsE]; rw [putLane_diff, hmatch .liveOwnerships]; dsimp only [foldLaneVal]
        rw [hnoop_pred (fun r => r.kind == .ownership) b_ow]
      | partyOwners who =>
        dsimp only [wsE]; rw [putLane_diff, hmatch (.partyOwners who)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who) (by simp [b_ow])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | rightsByHolderPart who part =>
        dsimp only [wsE]; rw [putLane_diff, hmatch (.rightsByHolderPart who part)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred
          (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who && isPartRight r part)
          (b_rt who part)
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | liveKeys q =>
        dsimp only [wsE]; rw [putLane_diff, hmatch (.liveKeys q)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person q) (b_ky q)
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | baseWays =>
        dsimp only [wsE]; rw [putLane_diff, hmatch .baseWays]; dsimp only [foldLaneVal]
        rw [hnoop_pred (fun r => r.kind == .signInWay) b_sw]
      | personMakers q =>
        dsimp only [wsE]; rw [putLane_diff, hmatch (.personMakers q)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person q) (b_mk q)
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | _ => dsimp only [wsE]; rw [putLane_diff, hmatch]; rfl
    cases hk : it.kind with
    | ownership =>
      have b1 : (it.kind == .ownership) = true := by rw [hk]; rfl
      have b2 : (it.kind == .given || it.kind == .lent) = false := by rw [hk]; decide
      have b3 : (it.kind == .key) = false := by rw [hk]; decide
      have b4 : (it.kind == .signInWay) = false := by rw [hk]; decide
      have b5 : (it.kind == .maker) = false := by rw [hk]; decide
      have hlo : applyEnv env (putLane ws (.ended e) true) (.lane .liveOwnerships) =
          foldLaneVal t l .liveOwnerships := by
        rw [putLane_diff, hmatch]
      have hpo : applyEnv env (putLane ws (.ended e) true) (.lane (.partyOwners it.holder)) =
          foldLaneVal t l (.partyOwners it.holder) := by
        rw [putLane_diff, hmatch]
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq, eval_readOverlay, hlo]
      have hpo' : applyEnv env
          (putLane (putLane ws (.ended e) true) .liveOwnerships
            ((foldLaneVal t l .liveOwnerships).filter (fun x => x.id != e)))
          (.lane (.partyOwners it.holder)) = foldLaneVal t l (.partyOwners it.holder) := by
        rw [putLane_diff, hpo]
      rw [hpo']
      refine ⟨putLane_writes_lane (putLane_writes_lane (putLane_writes_lane hlane)), ?_⟩
      intro k
      cases k with
      | ended i => exact hend_key _ (fun _ => by rw [putLane_diff, putLane_diff]) i
      | liveOwnerships =>
        rw [putLane_diff, applyEnv_putLane_self]; dsimp only [foldLaneVal]
        rw [filter_ended_snoc]
      | partyOwners who =>
        by_cases hw : who = it.holder
        · subst hw
          rw [applyEnv_putLane_self]; dsimp only [foldLaneVal]
          have h1 := filter_ended_snoc l.state.started l.state.ended e
            (fun r => r.kind == .ownership && r.holder == it.holder)
          simp only [Bool.and_assoc] at h1 ⊢
          rw [h1, filter_map_id_ne]
        · have hne : LaneKey.partyOwners who ≠ LaneKey.partyOwners it.holder :=
            fun eq => hw (by cases eq; rfl)
          rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, putLane_diff, hmatch (.partyOwners who)]
          dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who)
            (by simp [hk, beq_eq_false_iff_ne.mpr (Ne.symm hw)])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | liveKeys p =>
        rw [putLane_diff, putLane_diff, putLane_diff, hmatch (.liveKeys p)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person p) (by simp [b3])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | rightsByHolderPart who part =>
        rw [putLane_diff, putLane_diff, putLane_diff, hmatch (.rightsByHolderPart who part)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who &&
          isPartRight r part) (by simp [b2])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | baseWays =>
        rw [putLane_diff, putLane_diff, putLane_diff, hmatch .baseWays]; dsimp only [foldLaneVal]
        rw [hnoop_pred (fun r => r.kind == .signInWay) b4]
      | personMakers p =>
        rw [putLane_diff, putLane_diff, putLane_diff, hmatch (.personMakers p)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person p) (by simp [b5])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | _ =>
        rw [putLane_diff, putLane_diff, putLane_diff, hmatch]; rfl
    | given | lent =>
      have b1 : (it.kind == .ownership) = false := by rw [hk]; decide
      have b2 : (it.kind == .given || it.kind == .lent) = true := by rw [hk]; decide
      have b3 : (it.kind == .key) = false := by rw [hk]; decide
      have b4 : (it.kind == .signInWay) = false := by rw [hk]; decide
      have b5 : (it.kind == .maker) = false := by rw [hk]; decide
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad]
      cases hpay : it.payload with
      | names c sig =>
        exact hwsE_only b1 (fun _ _ => by simp [isPartRight, hpay]) (fun _ => by simp [b3]) b4 (fun _ => by simp [b5])
      | body b =>
        cases hb : b with
        | right rt =>
          have hcur : applyEnv env (putLane ws (.ended e) true) (.lane (.rightsByHolderPart it.holder rt.part)) =
              foldLaneVal t l (.rightsByHolderPart it.holder rt.part) := by
            rw [putLane_diff, hmatch]
          simp only [Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq,
            eval_readOverlay, hcur]
          refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
          intro k
          cases k with
          | ended i => exact hend_key _ (fun _ => by rw [putLane_diff]) i
          | rightsByHolderPart who part =>
            by_cases hwp : who = it.holder ∧ part = rt.part
            · rcases hwp with ⟨rfl, rfl⟩
              rw [applyEnv_putLane_self]; dsimp only [foldLaneVal]
              have h1 := filter_ended_snoc l.state.started l.state.ended e
                (fun r => (r.kind == .given || r.kind == .lent) && r.holder == it.holder && isPartRight r rt.part)
              simp only [Bool.and_assoc] at h1 ⊢
              rw [h1, filter_map_id_ne]
            · have hne : LaneKey.rightsByHolderPart who part ≠
                  LaneKey.rightsByHolderPart it.holder rt.part := by
                intro eq; cases eq; exact hwp ⟨rfl, rfl⟩
              rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hmatch (.rightsByHolderPart who part)]
              dsimp only [foldLaneVal]
              have hP : ((it.kind == .given || it.kind == .lent) && it.holder == who &&
                  isPartRight it part) = false := by
                simp only [isPartRight, hpay, hb]
                by_cases h1 : it.holder = who
                · have h2 : rt.part ≠ part := fun eq => hwp ⟨h1.symm, eq.symm⟩
                  simp [beq_eq_false_iff_ne.mpr h2]
                · simp [beq_eq_false_iff_ne.mpr h1]
              have h1 := hnoop_pred
                (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who && isPartRight r part) hP
              simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
          | liveOwnerships =>
            rw [putLane_diff, putLane_diff, hmatch .liveOwnerships]; dsimp only [foldLaneVal]
            rw [hnoop_pred (fun r => r.kind == .ownership) b1]
          | partyOwners who =>
            rw [putLane_diff, putLane_diff, hmatch (.partyOwners who)]; dsimp only [foldLaneVal]
            have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who) (by simp [b1])
            simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
          | liveKeys p =>
            rw [putLane_diff, putLane_diff, hmatch (.liveKeys p)]; dsimp only [foldLaneVal]
            have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person p) (by simp [b3])
            simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
          | baseWays =>
            rw [putLane_diff, putLane_diff, hmatch .baseWays]; dsimp only [foldLaneVal]
            rw [hnoop_pred (fun r => r.kind == .signInWay) b4]
          | personMakers p =>
            rw [putLane_diff, putLane_diff, hmatch (.personMakers p)]; dsimp only [foldLaneVal]
            have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person p) (by simp [b5])
            simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
          | _ => rw [putLane_diff, putLane_diff, hmatch]; rfl
        | _ =>
          exact hwsE_only b1 (fun _ _ => by simp [isPartRight, hpay, hb]) (fun _ => by simp [b3]) b4 (fun _ => by simp [b5])
    | key =>
      have b1 : (it.kind == .ownership) = false := by rw [hk]; decide
      have b2 : (it.kind == .given || it.kind == .lent) = false := by rw [hk]; decide
      have b3 : (it.kind == .key) = true := by rw [hk]; rfl
      have b4 : (it.kind == .signInWay) = false := by rw [hk]; decide
      have b5 : (it.kind == .maker) = false := by rw [hk]; decide
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad]
      cases hhold : it.holder with
      | person p =>
        have hlk : applyEnv env (putLane ws (.ended e) true) (.lane (.liveKeys p)) =
            foldLaneVal t l (.liveKeys p) := by
          rw [putLane_diff, hmatch]
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq,
          eval_readOverlay, hlk]
        refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
        intro k
        cases k with
        | ended i => exact hend_key _ (fun _ => by rw [putLane_diff]) i
        | liveKeys q =>
          by_cases hqp : q = p
          · subst hqp
            rw [applyEnv_putLane_self]; dsimp only [foldLaneVal]
            have h1 := filter_ended_snoc l.state.started l.state.ended e
              (fun r => r.kind == .key && r.holder == .person q)
            simp only [Bool.and_assoc] at h1 ⊢
            rw [h1, filter_map_pair_ne]
          · have hne : LaneKey.liveKeys q ≠ LaneKey.liveKeys p := fun eq => hqp (by cases eq; rfl)
            have hne' : Party.person p ≠ Party.person q := fun eq => hqp (by cases eq; rfl)
            rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hmatch (.liveKeys q)]
            dsimp only [foldLaneVal]
            have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person q)
              (by simp [hk, hhold, beq_eq_false_iff_ne.mpr hne'])
            simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | liveOwnerships =>
          rw [putLane_diff, putLane_diff, hmatch .liveOwnerships]; dsimp only [foldLaneVal]
          rw [hnoop_pred (fun r => r.kind == .ownership) b1]
        | partyOwners who =>
          rw [putLane_diff, putLane_diff, hmatch (.partyOwners who)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who) (by simp [b1])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | rightsByHolderPart who part =>
          rw [putLane_diff, putLane_diff, hmatch (.rightsByHolderPart who part)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who &&
            isPartRight r part) (by simp [b2])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | baseWays =>
          rw [putLane_diff, putLane_diff, hmatch .baseWays]; dsimp only [foldLaneVal]
          rw [hnoop_pred (fun r => r.kind == .signInWay) b4]
        | personMakers q =>
          rw [putLane_diff, putLane_diff, hmatch (.personMakers q)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person q) (by simp [b5])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | _ => rw [putLane_diff, putLane_diff, hmatch]; rfl
      | _ =>
        exact hwsE_only b1 (fun _ _ => by simp [b2]) (fun _ => by simp [hhold]) b4 (fun _ => by simp [b5])
    | signInWay =>
      have b1 : (it.kind == .ownership) = false := by rw [hk]; decide
      have b2 : (it.kind == .given || it.kind == .lent) = false := by rw [hk]; decide
      have b3 : (it.kind == .key) = false := by rw [hk]; decide
      have b4 : (it.kind == .signInWay) = true := by rw [hk]; rfl
      have b5 : (it.kind == .maker) = false := by rw [hk]; decide
      have hbw : applyEnv env (putLane ws (.ended e) true) (.lane .baseWays) =
          foldLaneVal t l .baseWays := by
        rw [putLane_diff, hmatch]
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq, eval_readOverlay, hbw]
      refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
      intro k
      cases k with
      | ended i => exact hend_key _ (fun _ => by rw [putLane_diff]) i
      | baseWays =>
        rw [applyEnv_putLane_self]; dsimp only [foldLaneVal]
        rw [filter_ended_snoc, filter_filterMap_way_ne]
      | liveOwnerships =>
        rw [putLane_diff, putLane_diff, hmatch .liveOwnerships]; dsimp only [foldLaneVal]
        rw [hnoop_pred (fun r => r.kind == .ownership) b1]
      | partyOwners who =>
        rw [putLane_diff, putLane_diff, hmatch (.partyOwners who)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who) (by simp [b1])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | rightsByHolderPart who part =>
        rw [putLane_diff, putLane_diff, hmatch (.rightsByHolderPart who part)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who &&
          isPartRight r part) (by simp [b2])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | liveKeys q =>
        rw [putLane_diff, putLane_diff, hmatch (.liveKeys q)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person q) (by simp [b3])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | personMakers q =>
        rw [putLane_diff, putLane_diff, hmatch (.personMakers q)]; dsimp only [foldLaneVal]
        have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person q) (by simp [b5])
        simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
      | _ => rw [putLane_diff, putLane_diff, hmatch]; rfl
    | maker =>
      have b1 : (it.kind == .ownership) = false := by rw [hk]; decide
      have b2 : (it.kind == .given || it.kind == .lent) = false := by rw [hk]; decide
      have b3 : (it.kind == .key) = false := by rw [hk]; decide
      have b4 : (it.kind == .signInWay) = false := by rw [hk]; decide
      have b5 : (it.kind == .maker) = true := by rw [hk]; rfl
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad]
      cases hhold : it.holder with
      | person p =>
        have hpm : applyEnv env (putLane ws (.ended e) true) (.lane (.personMakers p)) =
            foldLaneVal t l (.personMakers p) := by
          rw [putLane_diff, hmatch]
        simp only [Query.eval_bind_monad, Query.eval_pure_monad, readOverlayLane_eq,
          eval_readOverlay, hpm]
        refine ⟨putLane_writes_lane (putLane_writes_lane hlane), ?_⟩
        intro k
        cases k with
        | ended i => exact hend_key _ (fun _ => by rw [putLane_diff]) i
        | personMakers q =>
          by_cases hqp : q = p
          · subst hqp
            rw [applyEnv_putLane_self]; dsimp only [foldLaneVal]
            have h1 := filter_ended_snoc l.state.started l.state.ended e
              (fun r => r.kind == .maker && r.holder == .person q)
            simp only [Bool.and_assoc] at h1 ⊢
            rw [h1, filter_map_id_ne]
          · have hne : LaneKey.personMakers q ≠ LaneKey.personMakers p := fun eq => hqp (by cases eq; rfl)
            have hne' : Party.person p ≠ Party.person q := fun eq => hqp (by cases eq; rfl)
            rw [applyEnv_putLane_ne _ _ _ hne, putLane_diff, hmatch (.personMakers q)]
            dsimp only [foldLaneVal]
            have h1 := hnoop_pred (fun r => r.kind == .maker && r.holder == .person q)
              (by simp [hk, hhold, beq_eq_false_iff_ne.mpr hne'])
            simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | liveOwnerships =>
          rw [putLane_diff, putLane_diff, hmatch .liveOwnerships]; dsimp only [foldLaneVal]
          rw [hnoop_pred (fun r => r.kind == .ownership) b1]
        | partyOwners who =>
          rw [putLane_diff, putLane_diff, hmatch (.partyOwners who)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => r.kind == .ownership && r.holder == who) (by simp [b1])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | rightsByHolderPart who part =>
          rw [putLane_diff, putLane_diff, hmatch (.rightsByHolderPart who part)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => (r.kind == .given || r.kind == .lent) && r.holder == who &&
            isPartRight r part) (by simp [b2])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | liveKeys q =>
          rw [putLane_diff, putLane_diff, hmatch (.liveKeys q)]; dsimp only [foldLaneVal]
          have h1 := hnoop_pred (fun r => r.kind == .key && r.holder == .person q) (by simp [b3])
          simp only [Bool.and_assoc] at h1 ⊢; rw [h1]
        | baseWays =>
          rw [putLane_diff, putLane_diff, hmatch .baseWays]; dsimp only [foldLaneVal]
          rw [hnoop_pred (fun r => r.kind == .signInWay) b4]
        | _ => rw [putLane_diff, putLane_diff, hmatch]; rfl
      | _ =>
        exact hwsE_only b1 (fun _ _ => by simp [b2]) (fun _ => by simp [b3]) b4 (fun _ => by simp [hhold])
    | _ =>
      have b1 : (it.kind == .ownership) = false := by rw [hk]; decide
      have b2 : (it.kind == .given || it.kind == .lent) = false := by rw [hk]; decide
      have b3 : (it.kind == .key) = false := by rw [hk]; decide
      have b4 : (it.kind == .signInWay) = false := by rw [hk]; decide
      have b5 : (it.kind == .maker) = false := by rw [hk]; decide
      simp only [b1, b2, b3, b4, b5, Bool.false_eq_true, ↓reduceIte,
        Query.eval_bind_monad, Query.eval_pure_monad]
      exact hwsE_only b1 (fun _ _ => by simp [b2]) (fun _ => by simp [b3]) b4 (fun _ => by simp [b5])

/-! ## Multi-item starts, multi-id ends, and `LaneTables.ofState` -/

theorem snoc_inj {α : Type} {xs ys : List α} {x y : α}
    (h : xs ++ [x] = ys ++ [y]) : xs = ys ∧ x = y := by
  have hr : x :: xs.reverse = y :: ys.reverse := by
    simpa [List.reverse_append] using congrArg List.reverse h
  injection hr with hxy hrev
  exact ⟨by simpa using congrArg List.reverse hrev, hxy⟩

theorem PrefixChain.unsnoc {xs : List Item} {it : Item}
    (h : PrefixChain (xs ++ [it])) :
    PrefixChain xs ∧
    it.id ∉ xs.map (·.id) ∧
    (it.hangs = true → ∃ j, it.src = some j ∧ j ∈ xs.map (·.id)) ∧
    ((it.kind = .row ∨ it.kind = .given ∨ it.kind = .lent) →
      ∃ j, it.src = some j ∧ j ∈ xs.map (·.id)) := by
  generalize heq : xs ++ [it] = zs at h
  cases h with
  | nil =>
    have := congrArg List.length heq
    simp at this
  | snoc hxs hnot hhang hcnt _ _ _ =>
    rcases snoc_inj heq.symm with ⟨rfl, rfl⟩
    exact ⟨hxs, hnot, hhang, hcnt⟩

theorem foldl_pushStartWrites_matches (t : Table) (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (l : Line) (newIts : List Item)
    (hmatch : ∀ k : LaneKey, applyEnv env ws (.lane k) = foldLaneVal t l k)
    (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk)
    (hchain : PrefixChain (l.state.started ++ newIts))
    (hnotEnd : ∀ it ∈ newIts, l.state.ended.contains it.id = false) :
    let ws' := (foldlQuery (pushStartWrites t) ws newIts).eval env
    let l' : Line := { l with state := { l.state with started := l.state.started ++ newIts } }
    (∀ w ∈ ws', ∃ lk, w.1 = TableKey.lane lk) ∧
    (∀ k : LaneKey, applyEnv env ws' (.lane k) = foldLaneVal t l' k) := by
  induction newIts using listSnocInd with
  | nil =>
    simp only [eval_foldlQuery, List.foldl_nil, List.append_nil]
    exact ⟨hlane, hmatch⟩
  | snoc xs it ih =>
    have heq_app : l.state.started ++ (xs ++ [it]) = (l.state.started ++ xs) ++ [it] := by
      simp [List.append_assoc]
    rw [heq_app] at hchain
    rcases PrefixChain.unsnoc hchain with ⟨hchain_xs, hnot, hhang, hcnt⟩
    have hnotEnd_xs : ∀ x ∈ xs, l.state.ended.contains x.id = false :=
      fun x hx => hnotEnd x (List.mem_append_left _ hx)
    have hnotEnd_it : l.state.ended.contains it.id = false :=
      hnotEnd it (List.mem_append_right _ (List.Mem.head _))
    rcases ih hchain_xs hnotEnd_xs with ⟨hlane1, hmatch1⟩
    have hstep := pushStartWrites_matches t env
      ((foldlQuery (pushStartWrites t) ws xs).eval env)
      { l with state := { l.state with started := l.state.started ++ xs } }
      it hmatch1 hlane1 hchain_xs hnot hnotEnd_it hhang hcnt
    simpa [eval_foldlQuery, List.foldl_append, List.append_assoc] using hstep

theorem foldl_pushEndWrites_matches (t : Table) (env : (k : TableKey) → TableVal k)
    (ws : List TWrite) (l : Line) (ends : List Id)
    (hmatch : ∀ k : LaneKey, applyEnv env ws (.lane k) = foldLaneVal t l k)
    (hlane : ∀ w ∈ ws, ∃ lk, w.1 = TableKey.lane lk)
    (hnodup : (l.state.started.map (·.id)).Nodup) :
    let ws' := (foldlQuery pushEndWrites ws ends).eval env
    let l' : Line := { l with state := { l.state with ended := l.state.ended ++ ends } }
    (∀ w ∈ ws', ∃ lk, w.1 = TableKey.lane lk) ∧
    (∀ k : LaneKey, applyEnv env ws' (.lane k) = foldLaneVal t l' k) := by
  induction ends using listSnocInd with
  | nil =>
    simp only [eval_foldlQuery, List.foldl_nil, List.append_nil]
    exact ⟨hlane, hmatch⟩
  | snoc xs e ih =>
    rcases ih with ⟨hlane1, hmatch1⟩
    have hstep := pushEndWrites_matches t env
      ((foldlQuery pushEndWrites ws xs).eval env)
      { l with state := { l.state with ended := l.state.ended ++ xs } }
      e hmatch1 hlane1 hnodup
    simpa [eval_foldlQuery, List.foldl_append, List.append_assoc] using hstep

theorem reachedOf_take (s : State) (a : Act) (now : Stamp) (pl : Place) :
    reachedOf (s.take a now) pl =
      if pl == a.place then now.later (reachedOf s a.place)
      else reachedOf s pl := by
  unfold State.take reachedOf
  dsimp only
  by_cases h : pl = a.place
  · subst h
    simp
  · have h1 : (a.place == pl) = false := beq_eq_false_iff_ne.mpr (Ne.symm h)
    have h2 : (pl == a.place) = false := beq_eq_false_iff_ne.mpr h
    simp only [List.find?_cons, h1, h2, Bool.false_eq_true, ↓reduceIte, List.find?_filter]
    congr 3
    funext x
    by_cases hx : x.1 = pl
    · subst hx; simp [bne_iff_ne.mpr h]
    · simp [beq_eq_false_iff_ne.mpr hx]

theorem empty_matchesFold (t : Table) : MatchesFold t ⟨{}, []⟩ {} := by
  intro k
  cases k <;> rfl

private theorem foldl_reached_matches (t : Table) (env : (k : TableKey) → TableVal k)
    (started : List Item) (ended : List Id) (ws0 : List TWrite)
    (hmatch0 : ∀ k : LaneKey, applyEnv env ws0 (.lane k) =
      foldLaneVal t ⟨{ started := started, ended := ended, reached := [] }, []⟩ k)
    (hlane0 : ∀ w ∈ ws0, ∃ lk, w.1 = TableKey.lane lk) :
    ∀ (rs : List (Place × Stamp)),
      let ws' := rs.reverse.foldl (fun ws r => putWrite ws (.lane (.reached r.1)) r.2) ws0
      (∀ w ∈ ws', ∃ lk, w.1 = TableKey.lane lk) ∧
      (∀ k : LaneKey, applyEnv env ws' (.lane k) =
        foldLaneVal t ⟨{ started := started, ended := ended, reached := rs }, []⟩ k)
  | [] => ⟨hlane0, hmatch0⟩
  | r :: rest => by
    rcases foldl_reached_matches t env started ended ws0 hmatch0 hlane0 rest with ⟨hl1, hm1⟩
    simp only [List.reverse_cons, List.foldl_append, List.foldl]
    refine ⟨putLane_writes_lane hl1, ?_⟩
    intro k
    cases k with
    | reached pl =>
      by_cases h : pl = r.1
      · subst h
        change applyEnv env (putLane _ (.reached r.1) r.2) (.lane (.reached r.1)) = _
        rw [applyEnv_putLane_self]
        simp [foldLaneVal, reachedOf]
      · have hne : LaneKey.reached pl ≠ LaneKey.reached r.1 := fun e => h (by cases e; rfl)
        change applyEnv env (putLane _ (.reached r.1) r.2) (.lane (.reached pl)) = _
        rw [applyEnv_putLane_ne _ _ _ hne, hm1 (.reached pl)]
        simp [foldLaneVal, reachedOf, beq_eq_false_iff_ne.mpr (Ne.symm h)]
    | _ =>
      change applyEnv env (putLane _ (.reached r.1) r.2) (.lane _) = _
      rw [putLane_diff, hm1]
      rfl

theorem ofState_matchesFold (t : Table) (s : State) (hchain : PrefixChain s.started) :
    MatchesFold t ⟨s, []⟩ (LaneTables.ofState t s) := by
  let baseEnv0 : (k : BaseKey) → BaseVal k := fun
    | .policy _ => {}
    | .person _ _ => {}
  let env0 : (k : TableKey) → TableVal k := fun
    | .lane lk => ({} : LaneTables).get lk
    | .base (.policy _) => {}
    | .base (.person _ _) => {}
  have h0_match : ∀ k : LaneKey, applyEnv env0 [] (.lane k) = foldLaneVal t ⟨{}, []⟩ k :=
    fun k => empty_matchesFold t k
  have h0_lane : ∀ w ∈ ([] : List TWrite), ∃ lk, w.1 = TableKey.lane lk :=
    fun _ h => by cases h
  have hchain0 : PrefixChain (([] : List Item) ++ s.started) := by simpa using hchain
  rcases foldl_pushStartWrites_matches t env0 [] ⟨{}, []⟩ s.started
      h0_match h0_lane hchain0 (fun _ _ => rfl) with ⟨hl1, hm1⟩
  have hm1' : ∀ k : LaneKey,
      applyEnv env0 ((foldlQuery (pushStartWrites t) [] s.started).eval env0) (.lane k) =
        foldLaneVal t ⟨{ started := s.started, ended := [], reached := [] }, []⟩ k := by
    simpa using hm1
  rcases foldl_pushEndWrites_matches t env0
      ((foldlQuery (pushStartWrites t) [] s.started).eval env0)
      ⟨{ started := s.started, ended := [], reached := [] }, []⟩ s.ended
      hm1' hl1 hchain.nodup with ⟨hl2, hm2⟩
  have hm2' : ∀ k : LaneKey,
      applyEnv env0 ((foldlQuery pushEndWrites
        ((foldlQuery (pushStartWrites t) [] s.started).eval env0) s.ended).eval env0) (.lane k) =
        foldLaneVal t ⟨{ started := s.started, ended := s.ended, reached := [] }, []⟩ k := by
    simpa using hm2
  let ws3 := s.reached.reverse.foldl
    (fun ws r => putWrite ws (.lane (.reached r.1)) r.2)
    ((foldlQuery pushEndWrites
      ((foldlQuery (pushStartWrites t) [] s.started).eval env0) s.ended).eval env0)
  rcases foldl_reached_matches t env0 s.started s.ended _ hm2' hl2 s.reached with ⟨hl3, hm3⟩
  intro k
  have hdef : (LaneTables.ofState t s).get k = (({} : LaneTables).applyWrites ws3).get k := rfl
  rw [hdef, LaneTables.get_applyWrites {} baseEnv0 ws3 hl3 k]
  exact Eq.trans
    (congrFun (congrFun (congrArg applyEnv
      (by funext tk; cases tk with | lane _ => rfl | base bk => cases bk <;> rfl)) ws3) (.lane k))
    (hm3 k)

private theorem nodup_snoc_split {α : Type} :
    ∀ {xs : List α} {a : α}, (xs ++ [a]).Nodup → xs.Nodup ∧ a ∉ xs
  | [], _, _ => by simp
  | x :: tl, a, h => by
    simp only [List.cons_append, List.nodup_cons, List.mem_append, List.mem_singleton,
      List.mem_cons, List.not_mem_nil, or_false] at h ⊢
    have hx_tl : x ∉ tl := fun hm => h.1 (Or.inl hm)
    have hxa : a ≠ x := fun e => h.1 (Or.inr e.symm)
    rcases nodup_snoc_split h.2 with ⟨htl, ha_tl⟩
    exact ⟨⟨hx_tl, htl⟩, fun | Or.inl e => hxa e | Or.inr hm => ha_tl hm⟩

theorem StateWf.of_bootstrap (s : State)
    (hnd : (s.started.map (·.id)).Nodup)
    (hend : s.ended = [])
    (hnohang : ∀ it ∈ s.started, it.hangs = false)
    (hnocnt : ∀ it ∈ s.started, it.kind ≠ .row ∧ it.kind ≠ .given ∧ it.kind ≠ .lent)
    (hown : ∀ it ∈ s.started, it.kind = .ownership → it.slot = none) :
    StateWf s := by
  refine ⟨?_, ?_⟩
  · have haux : ∀ (xs : List Item),
        (xs.map (·.id)).Nodup →
        (∀ it ∈ xs, it.hangs = false) →
        (∀ it ∈ xs, it.kind ≠ .row ∧ it.kind ≠ .given ∧ it.kind ≠ .lent) →
        (∀ it ∈ xs, it.kind = .ownership → it.slot = none) →
        PrefixChain xs := by
      intro xs
      induction xs using listSnocInd with
      | nil => intros; exact .nil
      | snoc pre it ih =>
        intro hnd' hnh' hnc' hown'
        rw [List.map_append, List.map_singleton] at hnd'
        rcases nodup_snoc_split hnd' with ⟨hnd_pre, hnot⟩
        have hit_mem : it ∈ pre ++ [it] := List.mem_append_right _ (List.Mem.head _)
        refine PrefixChain.snoc
          (ih hnd_pre
            (fun x hx => hnh' x (List.mem_append_left _ hx))
            (fun x hx => hnc' x (List.mem_append_left _ hx))
            (fun x hx => hown' x (List.mem_append_left _ hx)))
          hnot
          (fun hh => by rw [hnh' it hit_mem] at hh; cases hh)
          (fun hc => by
            rcases hnc' it hit_mem with ⟨h1, h2, h3⟩
            rcases hc with h | h | h
            · exact absurd h h1
            · exact absurd h h2
            · exact absurd h h3)
          (fun h => by
            rcases hnc' it hit_mem with ⟨_, h2, h3⟩
            rcases h with h1 | h2' | h3'
            · exact hown' it hit_mem h1
            · exact absurd h2' h2
            · exact absurd h3' h3)
          (fun _ => hnh' it hit_mem)
          (fun h => by
            rcases hnc' it hit_mem with ⟨_, h2, h3⟩
            rcases h with h2' | h3'
            · exact absurd h2' h2
            · exact absurd h3' h3)
    exact haux s.started hnd hnohang hnocnt hown
  · intro e he; rw [hend] at he; cases he

/-! ## Agreement between Base projection rows and `policyOf` / `BaseRecord.at` -/

private theorem map_snd_filterMap_way :
    ∀ (xs : List Item),
      (xs.filterMap (fun r => (numOf r).map (r.id, ·))).map (·.2) = xs.filterMap numOf
  | [] => rfl
  | r :: rs => by
    cases h : numOf r with
    | none => simp [h, map_snd_filterMap_way rs]
    | some n => simp [h, map_snd_filterMap_way rs]

theorem extractPolicyScalars_eq (t : Table) (l : Line) (tb : LaneTables)
    (hmatch : MatchesFold t l tb)
    (hnodup : (l.state.started.map (·.id)).Nodup) :
    extractPolicyScalars tb = PolicyScalars.ofPolicy (policyOf l.state) := by
  unfold extractPolicyScalars PolicyScalars.ofPolicy policyOf
  rw [hmatch .baseWays, hmatch .baseMaxLends, hmatch .baseCap,
      hmatch .baseGlobalRules, hmatch .baseLanesByRight]
  dsimp only [foldLaneVal]
  rw [map_snd_filterMap_way, foldGlobalRules_filterMap l.state.started hnodup]

private theorem signedIn_contains_eq (p : Nat) :
    ∀ (xs : List Item),
      xs.any (fun r => r.kind == .vault && r.holder == .person p) =
      ((xs.filter (fun it => it.kind == .vault)).filterMap (fun it =>
        match it.holder with
        | .person q => some q
        | _ => none)).contains p
  | [] => rfl
  | r :: rs => by
    simp only [List.any_cons, List.filter_cons]
    cases hk : (r.kind == .vault)
    · simp only [Bool.false_and, Bool.false_or, ↓reduceIte, Bool.false_eq_true]
      exact signedIn_contains_eq p rs
    · simp only [Bool.true_and, ↓reduceIte, List.filterMap_cons]
      cases hh : r.holder with
      | person q =>
        by_cases hqp : q = p
        · subst hqp; simp
        · have hne1 : (Party.person q == Party.person p) = false :=
            beq_eq_false_iff_ne.mpr (fun e => hqp (by cases e; rfl))
          have hne2 : (p == q) = false := beq_eq_false_iff_ne.mpr (Ne.symm hqp)
          have hne3 : (q == p) = false := beq_eq_false_iff_ne.mpr hqp
          simp only [List.contains_cons, hne1, hne2, hne3, Bool.false_or]
          exact signedIn_contains_eq p rs
      | _ =>
        simp only [Bool.false_or]
        exact signedIn_contains_eq p rs

private theorem liveKeys_filterMap_eq (ended : List Id) (p : Nat) :
    ∀ (xs : List Item),
      ((xs.filter (fun r =>
        r.kind == .key && r.holder == .person p && !ended.contains r.id)).map
        (fun r => (r.id, numOf r))).filterMap (·.2) =
      (((xs.filter (fun it => it.kind == .key && !ended.contains it.id)).filterMap (fun it =>
        match it.holder, numOf it with
        | .person q, some k => some (q, k)
        | _, _ => none)).filter (fun k => k.1 == p)).map (·.2)
  | [] => rfl
  | r :: rs => by
    simp only [List.filter_cons]
    cases hk : (r.kind == .key)
    · simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte]
      exact liveKeys_filterMap_eq ended p rs
    · cases he : (!ended.contains r.id)
      · simp only [Bool.and_false, Bool.false_eq_true, ↓reduceIte]
        exact liveKeys_filterMap_eq ended p rs
      · simp only [Bool.true_and, Bool.and_true, ↓reduceIte, List.filterMap_cons]
        cases hh : r.holder with
        | person q =>
          cases hn : numOf r with
          | some val =>
            by_cases hqp : q = p
            · subst hqp
              simp only [beq_self_eq_true, ↓reduceIte, List.map_cons, List.filterMap_cons,
                List.filter_cons, hn]
              exact congrArg (val :: ·) (liveKeys_filterMap_eq ended q rs)
            · have hne1 : (Party.person q == Party.person p) = false :=
                beq_eq_false_iff_ne.mpr (fun e => hqp (by cases e; rfl))
              have hne2 : (q == p) = false := beq_eq_false_iff_ne.mpr hqp
              simp only [hne1, hne2, Bool.false_eq_true, ↓reduceIte, List.filter_cons]
              exact liveKeys_filterMap_eq ended p rs
          | none =>
            cases (Party.person q == Party.person p) <;>
              (simp only [Bool.false_eq_true, ↓reduceIte, List.map_cons, List.filterMap_cons, hn];
               exact liveKeys_filterMap_eq ended p rs)
        | _ =>
          simp only [Bool.false_eq_true, ↓reduceIte]
          exact liveKeys_filterMap_eq ended p rs

private theorem personMakers_map_eq (ended : List Id) (p : Nat) :
    ∀ (xs : List Item),
      ((xs.filter (fun r =>
        r.kind == .maker && r.holder == .person p && !ended.contains r.id)).map (·.id)).map
        (fun _ => Party.person p) =
      (((xs.filter (fun it => it.kind == .maker && !ended.contains it.id)).filterMap (fun it =>
        match it.holder with
        | .person q => some (it.id, Party.person q, q)
        | _ => none)).filter (fun m => m.2.2 == p)).map (·.2.1)
  | [] => rfl
  | r :: rs => by
    simp only [List.filter_cons]
    cases hk : (r.kind == .maker)
    · simp only [Bool.false_and, Bool.false_eq_true, ↓reduceIte]
      exact personMakers_map_eq ended p rs
    · cases he : (!ended.contains r.id)
      · simp only [Bool.and_false, Bool.false_eq_true, ↓reduceIte]
        exact personMakers_map_eq ended p rs
      · simp only [Bool.true_and, Bool.and_true, ↓reduceIte, List.filterMap_cons]
        cases hh : r.holder with
        | person q =>
          by_cases hqp : q = p
          · subst hqp
            simp only [beq_self_eq_true, ↓reduceIte, List.map_cons, List.filter_cons]
            exact congrArg (Party.person q :: ·) (personMakers_map_eq ended q rs)
          · have hne1 : (Party.person q == Party.person p) = false :=
              beq_eq_false_iff_ne.mpr (fun e => hqp (by cases e; rfl))
            have hne2 : (q == p) = false := beq_eq_false_iff_ne.mpr hqp
            simp only [hne1, hne2, Bool.false_eq_true, ↓reduceIte, List.filter_cons]
            exact personMakers_map_eq ended p rs
        | _ =>
          simp only [Bool.false_eq_true, ↓reduceIte]
          exact personMakers_map_eq ended p rs

theorem extractPersonStanding_eq (t : Table) (l : Line) (tb : LaneTables) (p : Nat)
    (hmatch : MatchesFold t l tb) :
    extractPersonStanding tb p = PersonStanding.ofPolicy (policyOf l.state) p := by
  unfold extractPersonStanding PersonStanding.ofPolicy policyOf
  rw [hmatch (.personSignedIn p), hmatch (.liveKeys p), hmatch (.personMakers p)]
  dsimp only [foldLaneVal]
  rw [signedIn_contains_eq, liveKeys_filterMap_eq, personMakers_map_eq]
  congr 1

theorem nodup_dedupNat : ∀ (xs : List Nat), (dedupNat xs).Nodup
  | [] => by simp [dedupNat]
  | x :: xs => by
    simp only [dedupNat]
    by_cases h : xs.contains x = true
    · simp only [h, ↓reduceIte]
      exact nodup_dedupNat xs
    · simp only [h, Bool.false_eq_true, ↓reduceIte, List.nodup_cons, mem_dedupNat]
      refine ⟨?_, nodup_dedupNat xs⟩
      intro hm
      exact h (List.contains_iff_mem.mpr hm)

private theorem getD_snoc_lt {α : Type} :
    ∀ (xs : List α) (y d : α) (q : Nat), q < xs.length →
      (xs ++ [y]).getD q d = xs.getD q d
  | [], _, _, _, h => by simp at h
  | x :: xs, y, d, 0, _ => by simp [List.getD]
  | x :: xs, y, d, q + 1, h => by
    have hq : q < xs.length := by simp at h; omega
    simpa [List.getD] using getD_snoc_lt xs y d q hq

private theorem getD_snoc_self {α : Type} :
    ∀ (xs : List α) (y d : α),
      (xs ++ [y]).getD xs.length d = y
  | [], y, d => by simp [List.getD]
  | x :: xs, y, d => by
    simp [List.getD, getD_snoc_self xs y d]

private theorem foldl_put_rev (persons : List Nat) (pt : Nat)
    (valFn : Nat → PersonStanding)
    (m0 : AssocMap Nat (List (Nat × PersonStanding)))
    (hnd : persons.Nodup) :
    ∀ q, (persons.foldl (fun m p =>
      let prev := m.getD p []
      m.put p (prev ++ [(pt, valFn p)])) m0).getD q [] =
      if q ∈ persons then m0.getD q [] ++ [(pt, valFn q)]
      else m0.getD q [] := by
  induction persons generalizing m0 with
  | nil =>
    intro q; simp
  | cons p ps ih =>
    simp only [List.nodup_cons] at hnd
    intro q
    simp only [List.foldl, ih _ hnd.2, List.mem_cons]
    by_cases hqp : q = p
    · subst hqp
      simp [hnd.1, AssocMap.getD_put_self]
    · by_cases hqps : q ∈ ps
      · simp [hqp, hqps, AssocMap.getD_put_ne m0 _ [] hqp]
      · simp [hqp, hqps, AssocMap.getD_put_ne m0 _ [] hqp]

private theorem foldl_put_rev_filter_lt (persons : List Nat) (pt q : Nat)
    (valFn : Nat → PersonStanding)
    (m0 : AssocMap Nat (List (Nat × PersonStanding)))
    (hq : q < pt) :
    ∀ p, ((persons.foldl (fun m p =>
      let prev := m.getD p []
      m.put p (prev ++ [(pt, valFn p)])) m0).getD p []).filter (fun r => decide (r.1 ≤ q)) =
      (m0.getD p []).filter (fun r => decide (r.1 ≤ q)) := by
  induction persons generalizing m0 with
  | nil => intro _; rfl
  | cons p0 ps ih =>
    intro p
    simp only [List.foldl, ih]
    by_cases hp : p = p0
    · subst hp
      rw [AssocMap.getD_put_self, List.filter_append]
      have hfalse : decide (pt ≤ q) = false := decide_eq_false (by omega)
      simp [hfalse]
    · rw [AssocMap.getD_put_ne m0 _ [] hp]

private theorem latestAtOrBefore_snoc_lt {α : Type} (d : α) (pt tip : Nat) (v : α)
    (revs : List (Nat × α)) (h : pt < tip) :
    latestAtOrBefore d pt (revs ++ [(tip, v)]) = latestAtOrBefore d pt revs := by
  unfold latestAtOrBefore
  rw [List.filter_append]
  have hf : decide (tip ≤ pt) = false := decide_eq_false (by omega)
  simp [hf]

private theorem latestAtOrBefore_snoc_self {α : Type} (d : α) (tip : Nat) (v : α)
    (revs : List (Nat × α)) :
    latestAtOrBefore d tip (revs ++ [(tip, v)]) = v := by
  unfold latestAtOrBefore
  rw [List.filter_append]
  have ht : decide (tip ≤ tip) = true := decide_eq_true (Nat.le_refl tip)
  simp [ht, getLast?_snoc]

private theorem filter_all_true_eq {α : Type} {p : α → Bool} :
    ∀ {xs : List α}, (∀ x ∈ xs, p x = true) → xs.filter p = xs
  | [], _ => rfl
  | x :: xs, h => by
    rw [List.filter_cons, h x (List.Mem.head _)]
    simp [filter_all_true_eq (fun y hy => h y (List.Mem.tail _ hy))]

private theorem latestAtOrBefore_tip_eq_pred {α : Type} (d : α) (tip : Nat)
    (revs : List (Nat × α)) (htip : 1 ≤ tip) (hlt : ∀ e ∈ revs, e.1 < tip) :
    latestAtOrBefore d tip revs = latestAtOrBefore d (tip - 1) revs := by
  unfold latestAtOrBefore
  have h1 : revs.filter (fun r => decide (r.1 ≤ tip)) = revs :=
    filter_all_true_eq (fun e he => decide_eq_true (Nat.le_of_lt (hlt e he)))
  have h2 : revs.filter (fun r => decide (r.1 ≤ tip - 1)) = revs :=
    filter_all_true_eq (fun e he => decide_eq_true (by have := hlt e he; omega))
  rw [h1, h2]

/-- `BaseTables` agrees with `BaseRecord` at every historical base point `< base.length`. -/
structure BaseMatches (base : BaseRecord) (bt : BaseTables) : Prop where
  tip_eq : bt.tip = base.length
  revs_lt : ∀ p e, e ∈ bt.personRevs.getD p [] → e.1 < bt.tip
  pol_at : ∀ q, q < base.length →
    bt.policies.getD q {} = PolicyScalars.ofPolicy (base.getD q {})
  person_at : ∀ q p, q < base.length →
    latestAtOrBefore {} q (bt.personRevs.getD p []) =
      PersonStanding.ofPolicy (base.getD q {}) p

theorem BaseMatches.get_policy {base : BaseRecord} {bt : BaseTables}
    (h : BaseMatches base bt) (clamped : Bool) (pt : Nat)
    (hpt : clamped = true ∨ pt < base.length) :
    bt.get clamped (.policy pt) = PolicyScalars.ofPolicy (base.at pt) := by
  unfold BaseTables.get BaseRecord.at
  rw [h.tip_eq]
  cases base with
  | nil =>
    rcases hpt with rfl | hlt
    · simp [PolicyScalars.ofPolicy, List.getD]
    · simp at hlt
  | cons pol0 rest =>
    have hlen : 0 < (pol0 :: rest).length := by simp
    have hne0 : ((pol0 :: rest).length == 0) = false :=
      beq_eq_false_iff_ne.mpr (Nat.ne_of_gt hlen)
    rcases hpt with rfl | hlt
    · simp only [hne0, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
      have hmin : min pt ((pol0 :: rest).length - 1) < (pol0 :: rest).length := by omega
      exact h.pol_at _ hmin
    · have hmin_eq : min pt rest.length = pt := Nat.min_eq_left (by simp at hlt; omega)
      cases clamped <;> simp [hne0, hmin_eq, h.pol_at pt hlt]

theorem BaseMatches.get_person {base : BaseRecord} {bt : BaseTables}
    (h : BaseMatches base bt) (clamped : Bool) (pt p : Nat)
    (hpt : clamped = true ∨ pt < base.length) :
    bt.get clamped (.person pt p) = PersonStanding.ofPolicy (base.at pt) p := by
  unfold BaseTables.get BaseRecord.at
  rw [h.tip_eq]
  cases base with
  | nil =>
    rcases hpt with rfl | hlt
    · simp [PersonStanding.ofPolicy, List.getD]
    · simp at hlt
  | cons pol0 rest =>
    have hlen : 0 < (pol0 :: rest).length := by simp
    have hne0 : ((pol0 :: rest).length == 0) = false :=
      beq_eq_false_iff_ne.mpr (Nat.ne_of_gt hlen)
    rcases hpt with rfl | hlt
    · simp only [hne0, Bool.and_false, Bool.false_eq_true, ↓reduceIte]
      have hmin : min pt ((pol0 :: rest).length - 1) < (pol0 :: rest).length := by omega
      exact h.person_at _ p hmin
    · have hmin_eq : min pt rest.length = pt := Nat.min_eq_left (by simp at hlt; omega)
      cases clamped <;> simp [hne0, hmin_eq, h.person_at pt p hlt]

theorem BaseMatches.nil : BaseMatches [] {} where
  tip_eq := rfl
  revs_lt := fun _ _ h => by cases h
  pol_at := fun _ h => by simp at h
  person_at := fun _ _ h => by simp at h

/-- Appending a snapshot at `bt.tip` never alters unclamped (`clamped = false`)
reads at any already-existing base point `pt < bt.tip`. -/
theorem pushSnapshot_preserves_lt (bt : BaseTables) (tb : LaneTables) (touched : List Nat)
    (bk : BaseKey)
    (hlt : match bk with | .policy pt => pt < bt.tip | .person pt _ => pt < bt.tip) :
    (bt.pushSnapshot tb touched).get false bk = bt.get false bk := by
  cases bk with
  | policy pt =>
    unfold BaseTables.pushSnapshot BaseTables.get
    dsimp only
    have hne : pt ≠ bt.tip := Nat.ne_of_lt hlt
    simp [AssocMap.getD_put_ne bt.policies _ {} hne]
  | person pt p =>
    unfold BaseTables.pushSnapshot BaseTables.get
    dsimp only
    unfold latestAtOrBefore
    simp [foldl_put_rev_filter_lt touched bt.tip pt (extractPersonStanding tb) bt.personRevs hlt p]

private theorem personStanding_empty_of_not_mentioned (pol : Policy) (p : Nat)
    (hno_si : p ∉ pol.signedIn)
    (hno_k : p ∉ pol.keys.map (·.1))
    (hno_m : p ∉ pol.makers.map (·.2.2)) :
    PersonStanding.ofPolicy pol p = {} := by
  unfold PersonStanding.ofPolicy
  have hsi : pol.signedIn.contains p = false := by
    cases hc : pol.signedIn.contains p with
    | false => rfl
    | true => exact absurd (List.contains_iff_mem.mp hc) hno_si
  have hk : (pol.keys.filter (fun k => k.1 == p)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro k hkm hkp
    simp only [beq_iff_eq] at hkp
    exact hno_k (List.mem_map.mpr ⟨k, hkm, hkp⟩)
  have hm : (pol.makers.filter (fun m => m.2.2 == p)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro m hmm hmp
    simp only [beq_iff_eq] at hmp
    exact hno_m (List.mem_map.mpr ⟨m, hmm, hmp⟩)
  simp [hk, hm, hno_si]

private def pushAllPersonsStep (allPersons : List Nat) (bt : BaseTables) (pol : Policy) :
    BaseTables :=
  let pt := bt.tip
  let pols' := bt.policies.put pt (PolicyScalars.ofPolicy pol)
  let pRevs' := allPersons.foldl (fun m p =>
    let prev := m.getD p []
    m.put p (prev ++ [(pt, PersonStanding.ofPolicy pol p)])) bt.personRevs
  { tip := pt + 1, policies := pols', personRevs := pRevs' }

theorem ofBaseRecord_matches (base : BaseRecord) :
    BaseMatches base (BaseTables.ofBaseRecord base) := by
  let allPersons := dedupNat (base.flatMap (fun pol =>
    pol.signedIn ++ pol.keys.map (·.1) ++ pol.makers.map (·.2.2)))
  have hnd : allPersons.Nodup := nodup_dedupNat _
  change BaseMatches base (base.foldl (pushAllPersonsStep allPersons) {})
  suffices hsub : ∀ (pre : BaseRecord),
      (∀ pol ∈ pre, pol ∈ base) →
      BaseMatches pre (pre.foldl (pushAllPersonsStep allPersons) {}) ∧
      (∀ p ∉ allPersons, (pre.foldl (pushAllPersonsStep allPersons) {}).personRevs.getD p [] = []) by
    exact (hsub base (fun _ h => h)).1
  intro pre
  induction pre using listSnocInd with
  | nil =>
    intro _
    exact ⟨BaseMatches.nil, fun _ _ => rfl⟩
  | snoc xs pol ih =>
    intro hmem
    rcases ih (fun x hx => hmem x (List.mem_append_left _ hx)) with ⟨hbm, hnot_empty⟩
    have hpol_mem : pol ∈ base := hmem pol (List.mem_append_right _ (List.Mem.head _))
    rw [List.foldl_append]
    simp only [List.foldl]
    have htip : (xs.foldl (pushAllPersonsStep allPersons) {}).tip = xs.length := hbm.tip_eq
    have hrev_eq : ∀ q,
        (pushAllPersonsStep allPersons (xs.foldl (pushAllPersonsStep allPersons) {}) pol).personRevs.getD q [] =
        if q ∈ allPersons then
          (xs.foldl (pushAllPersonsStep allPersons) {}).personRevs.getD q [] ++
            [((xs.foldl (pushAllPersonsStep allPersons) {}).tip, PersonStanding.ofPolicy pol q)]
        else (xs.foldl (pushAllPersonsStep allPersons) {}).personRevs.getD q [] :=
      foldl_put_rev allPersons _ (PersonStanding.ofPolicy pol) _ hnd
    refine ⟨?_, ?_⟩
    · refine ⟨by simp [pushAllPersonsStep, htip], ?_, ?_, ?_⟩
      · intro p e he
        rw [hrev_eq p] at he
        dsimp only [pushAllPersonsStep]
        by_cases hp : p ∈ allPersons
        · simp only [hp, ↓reduceIte, List.mem_append, List.mem_singleton] at he
          rcases he with h1 | rfl
          · have := hbm.revs_lt p e h1; omega
          · omega
        · simp only [hp, Bool.false_eq_true, ↓reduceIte] at he
          have := hbm.revs_lt p e he; omega
      · intro q hq
        simp only [List.length_append, List.length_singleton] at hq
        dsimp only [pushAllPersonsStep]
        by_cases hlt : q < xs.length
        · have hne : q ≠ (xs.foldl (pushAllPersonsStep allPersons) {}).tip := by omega
          have hpol_ne := AssocMap.getD_put_ne
            ((xs.foldl (pushAllPersonsStep allPersons) {}).policies)
            (PolicyScalars.ofPolicy pol) {} hne
          rw [hpol_ne, getD_snoc_lt xs pol {} q hlt]
          exact hbm.pol_at q hlt
        · have heq : q = xs.length := by omega
          subst heq
          rw [← htip, AssocMap.getD_put_self, htip, getD_snoc_self]
      · intro q p hq
        simp only [List.length_append, List.length_singleton] at hq
        rw [hrev_eq p]
        by_cases hlt : q < xs.length
        · rw [getD_snoc_lt xs pol {} q hlt]
          by_cases hp : p ∈ allPersons
          · simp only [hp, ↓reduceIte]
            rw [latestAtOrBefore_snoc_lt _ q _ _ _ (by omega)]
            exact hbm.person_at q p hlt
          · simp only [hp, Bool.false_eq_true, ↓reduceIte]
            exact hbm.person_at q p hlt
        · have heq : q = xs.length := by omega
          subst heq
          rw [getD_snoc_self]
          by_cases hp : p ∈ allPersons
          · simp only [hp, ↓reduceIte, htip, latestAtOrBefore_snoc_self]
          · simp only [hp, Bool.false_eq_true, ↓reduceIte, hnot_empty p hp]
            have hnot_flat : p ∉ base.flatMap (fun pol' =>
                pol'.signedIn ++ pol'.keys.map (·.1) ++ pol'.makers.map (·.2.2)) :=
              fun hm => hp (mem_dedupNat.mpr hm)
            have hnot_pol : p ∉ pol.signedIn ++ pol.keys.map (·.1) ++ pol.makers.map (·.2.2) :=
              fun hm => hnot_flat (List.mem_flatMap.mpr ⟨pol, hpol_mem, hm⟩)
            have h1 : p ∉ pol.signedIn := fun h => hnot_pol (List.mem_append_left _ (List.mem_append_left _ h))
            have h2 : p ∉ pol.keys.map (·.1) := fun h => hnot_pol (List.mem_append_left _ (List.mem_append_right _ h))
            have h3 : p ∉ pol.makers.map (·.2.2) := fun h => hnot_pol (List.mem_append_right _ h)
            rw [personStanding_empty_of_not_mentioned pol p h1 h2 h3]
            rfl
    · intro p hp
      rw [hrev_eq p]
      simp [hp, hnot_empty p hp]

/-- Pushing a snapshot at `bt.tip` from a table line `tb'` matching `l'`
preserves `BaseMatches`, provided every person whose `PersonStanding` differs
from the previous snapshot (or from `{}` when `base = []`) is in `touched`. -/
theorem pushSnapshot_matches (t : Table) (base : BaseRecord) (bt : BaseTables)
    (l' : Line) (tb' : LaneTables) (touched : List Nat)
    (hbt : BaseMatches base bt)
    (hmatch' : MatchesFold t l' tb')
    (hnodup' : (l'.state.started.map (·.id)).Nodup)
    (hnd_touched : touched.Nodup)
    (hunchanged : ∀ p, p ∉ touched →
      PersonStanding.ofPolicy (policyOf l'.state) p =
        if base.length = 0 then {}
        else PersonStanding.ofPolicy (base.getD (base.length - 1) {}) p) :
    BaseMatches (base ++ [policyOf l'.state]) (bt.pushSnapshot tb' touched) := by
  have htip : bt.tip = base.length := hbt.tip_eq
  have hrev_eq : ∀ q, (bt.pushSnapshot tb' touched).personRevs.getD q [] =
      if q ∈ touched then bt.personRevs.getD q [] ++ [(bt.tip, extractPersonStanding tb' q)]
      else bt.personRevs.getD q [] :=
    foldl_put_rev touched bt.tip (extractPersonStanding tb') bt.personRevs hnd_touched
  refine ⟨by simp [BaseTables.pushSnapshot, htip], ?_, ?_, ?_⟩
  · intro p e he
    rw [hrev_eq p] at he
    dsimp only [BaseTables.pushSnapshot]
    by_cases hp : p ∈ touched
    · simp only [hp, ↓reduceIte, List.mem_append, List.mem_singleton] at he
      rcases he with h1 | rfl
      · have := hbt.revs_lt p e h1; omega
      · omega
    · simp only [hp, Bool.false_eq_true, ↓reduceIte] at he
      have := hbt.revs_lt p e he; omega
  · intro q hq
    simp only [List.length_append, List.length_singleton] at hq
    dsimp only [BaseTables.pushSnapshot]
    by_cases hlt : q < base.length
    · have hne : q ≠ bt.tip := by omega
      rw [AssocMap.getD_put_ne bt.policies _ {} hne, getD_snoc_lt base _ {} q hlt]
      exact hbt.pol_at q hlt
    · have heq : q = base.length := by omega
      subst heq
      rw [← htip, AssocMap.getD_put_self, htip, getD_snoc_self,
          extractPolicyScalars_eq t l' tb' hmatch' hnodup']
  · intro q p hq
    simp only [List.length_append, List.length_singleton] at hq
    rw [hrev_eq p]
    by_cases hlt : q < base.length
    · rw [getD_snoc_lt base _ {} q hlt]
      by_cases hp : p ∈ touched
      · simp only [hp, ↓reduceIte]
        rw [latestAtOrBefore_snoc_lt _ q bt.tip _ _ (by omega)]
        exact hbt.person_at q p hlt
      · simp only [hp, Bool.false_eq_true, ↓reduceIte]
        exact hbt.person_at q p hlt
    · have heq : q = base.length := by omega
      subst heq
      rw [getD_snoc_self]
      by_cases hp : p ∈ touched
      · simp only [hp, ↓reduceIte, htip, latestAtOrBefore_snoc_self,
          extractPersonStanding_eq t l' tb' p hmatch']
      · simp only [hp, Bool.false_eq_true, ↓reduceIte]
        rw [hunchanged p hp]
        by_cases hlen0 : base.length = 0
        · simp only [hlen0, ↓reduceIte]
          have hnil : bt.personRevs.getD p [] = [] := by
            cases hlist : bt.personRevs.getD p [] with
            | nil => rfl
            | cons e es =>
              have hlt0 := hbt.revs_lt p e (by rw [hlist]; exact List.Mem.head _)
              omega
          rw [hnil]; rfl
        · simp only [hlen0, ↓reduceIte]
          have hge1 : 1 ≤ bt.tip := by omega
          rw [← htip, latestAtOrBefore_tip_eq_pred {} bt.tip _ hge1 (hbt.revs_lt p), htip]
          exact hbt.person_at (base.length - 1) p (by omega)

theorem tableInitBase_matches (t : Table) (s : State) (hchain : PrefixChain s.started) :
    MatchesFold t ⟨s, []⟩ (tableInitBase t s).1.tables ∧
    (tableInitBase t s).1.record = [] ∧
    BaseMatches [policyOf s] (tableInitBase t s).2 := by
  have hm : MatchesFold t ⟨s, []⟩ (LaneTables.ofState t s) := ofState_matchesFold t s hchain
  refine ⟨hm, rfl, ?_⟩
  unfold tableInitBase
  dsimp only
  refine pushSnapshot_matches t [] {} ⟨s, []⟩ (LaneTables.ofState t s) _
    BaseMatches.nil hm hchain.nodup (nodup_dedupNat _) ?_
  intro p hp
  simp only [List.length_nil, ↓reduceIte]
  have hnot_fm : p ∉ s.started.filterMap (fun it =>
      if it.kind == .key || it.kind == .vault || it.kind == .maker then
        match it.holder with | .person q => some q | _ => none
      else none) := fun hm' => hp (mem_dedupNat.mpr hm')
  apply personStanding_empty_of_not_mentioned (policyOf s) p
  · intro hsi
    unfold policyOf at hsi
    rcases List.mem_filterMap.mp hsi with ⟨it, hit_f, hhold⟩
    rcases List.mem_filter.mp hit_f with ⟨hit_mem, hkind⟩
    cases hh : it.holder with
    | person q =>
      rw [hh] at hhold; injection hhold with hqp; subst hqp
      exact hnot_fm (List.mem_filterMap.mpr ⟨it, hit_mem, by simp [hkind, hh]⟩)
    | _ => rw [hh] at hhold; cases hhold
  · intro hk
    unfold policyOf at hk
    rcases List.mem_map.mp hk with ⟨⟨q, kval⟩, hqk, hqp⟩
    dsimp only at hqp; subst hqp
    rcases List.mem_filterMap.mp hqk with ⟨it, hit_f, hkn⟩
    rcases List.mem_filter.mp hit_f with ⟨hit_mem, hkind_end⟩
    simp only [Bool.and_eq_true] at hkind_end
    cases hh : it.holder with
    | person q' =>
      cases hn : numOf it with
      | some v' =>
        rw [hh, hn] at hkn; injection hkn with hpair
        rcases Prod.mk.inj hpair with ⟨rfl, _⟩
        exact hnot_fm (List.mem_filterMap.mpr ⟨it, hit_mem, by simp [hkind_end.1, hh]⟩)
      | none => rw [hh, hn] at hkn; cases hkn
    | _ => rw [hh] at hkn; cases hkn
  · intro hm'
    unfold policyOf at hm'
    rcases List.mem_map.mp hm' with ⟨⟨who, q⟩, hwq, hqp⟩
    dsimp only at hqp; subst hqp
    rcases List.mem_filterMap.mp hwq with ⟨it, hit_f, hhold⟩
    rcases List.mem_filter.mp hit_f with ⟨hit_mem, hkind_end⟩
    simp only [Bool.and_eq_true] at hkind_end
    cases hh : it.holder with
    | person q' =>
      rw [hh] at hhold; injection hhold with hpair
      rcases Prod.mk.inj hpair with ⟨_, rfl⟩
      exact hnot_fm (List.mem_filterMap.mpr ⟨it, hit_mem, by simp [hkind_end.1, hh]⟩)
    | _ => rw [hh] at hhold; cases hhold

end Fusion
