import Machine.Laws.B_Judging
import Machine.LawsPairs.B_Judging
import Machine.Proofs.Laws.B_Judging_Proofs
import Machine.Proofs.Grounding

/-!
# Section B (judging): second try, against the frozen core

False on the frozen core (negation proved, by evaluation in the kernel):

- `aTakenWriteIsWithinTheLimitInForce`: the core's count (`countFor`) counts
  rows, gives and lends to the root, not releases; `writesCountedTo` counts
  releases too. Under a cap of 1, A's release from part 5 is taken (count 0),
  then A's row is taken (count still 0), while the statement's count is 1.
- `theBaseJudgesAnActByItsNewestPolicy` and
  `aBasePointCountsTheActsThatChangeThePolicy`, with `BaseStart s`: the
  hypothesis places every policy item, but does not keep ids apart. A start
  with a give of A's under id 777 in part 5 and a sign-in way (9) under the same
  id in the policy meets `BaseStart`; A ends 777 from part 5 (the give is what
  `find` returns, so `placed` and `endBacked` read the give), the end is taken,
  adds no base point, and the way 9 is no longer live in `policyOf`. A row
  through way 9 is then taken by the base's record and refused by its newest
  policy. Not a sound state (its ids are not distinct).

Proved, of a sound start (`s.sound = true` added to `BaseStart s`):
`theBaseJudgesAnActByItsNewestPolicy_ofSound` and
`aBasePointCountsTheActsThatChangeThePolicy_ofSound`, through the invariant
`Inv` over `runBase`: the start stays well placed and sound, and the base's
record ends with `policyOf` of the line's state.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.BJudging2
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs Machine.Laws Machine.Proofs.BJudging

/-! ## Laws 9, 19, 43, 50: a release is not counted by the core -/

/-- A releases reaction 7 from part 5, standing on her ownership. -/
def relA := release 333 (me 1) 101 7 5
/-- A's row into part 5. -/
def rowA := rowIn 502 (me 1) 5 101 2

/-- Under a cap of 1, A's row after her release is taken, with one release of hers
standing in part 5: the statement's count is 1, and 1 + 1 > 1. -/
theorem aTakenWriteIsWithinTheLimitInForce_false :
    ¬ Machine.Laws.aTakenWriteIsWithinTheLimitInForce := by
  intro h
  have := (h bCap lane3 [relA] rowA (by decide +kernel) ⟨5, rfl⟩
    ⟨_, List.mem_singleton.2 rfl, Or.inl rfl⟩).1 1 (by decide +kernel)
  revert this
  decide +kernel

/-! ## Laws 3, 5, 7, 30: a well-placed start with one id twice -/

def placeOk : Place → Bool
  | .policy => true
  | .person _ => true
  | _ => false

theorem baseStart_of_all {s : State}
    (h : s.started.all (fun it => !isPolicyKind it.kind || placeOk it.place) = true) :
    BaseStart s := by
  intro it hit hk
  have := List.all_eq_true.1 h it hit
  simp only [hk, Bool.not_true, Bool.false_or] at this
  cases hp : it.place <;> simp_all [placeOk]

/-- A give of A's, see on part 5, under id 777. -/
def give777 : Item :=
  { id := 777, kind := .given, holder := .person 1,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
/-- Sign-in way 9, in the policy, under the same id 777. -/
def way777 : Item :=
  { id := 777, kind := .signInWay, holder := .system, payload := .body (.num 9),
    place := .policy }
/-- The base as deployed, with the two items added. -/
def sTwice : State := { aBase3 with started := aBase3.started ++ [give777, way777] }
/-- A ends 777 from part 5. -/
def endTwice := endOf 545 (me 1) (.part 5) [777] [101]
/-- A's row into part 5, through way 9. -/
def rowWay9 := rowIn 502 (me 1 9) 5 101 2

theorem sTwice_baseStart : BaseStart sTwice := baseStart_of_all (by decide +kernel)

theorem theBaseJudgesAnActByItsNewestPolicy_false :
    ¬ Machine.Laws.theBaseJudgesAnActByItsNewestPolicy := by
  intro h
  have := congrArg Line.verdicts (h sTwice [endTwice] rowWay9 sTwice_baseStart)
  revert this
  decide +kernel

theorem aBasePointCountsTheActsThatChangeThePolicy_false :
    ¬ Machine.Laws.aBasePointCountsTheActsThatChangeThePolicy := by
  intro h
  have := ((h sTwice [] endTwice sTwice_baseStart).2
    (by rintro ⟨-, -, h | ⟨p, h⟩⟩ <;> simp [endTwice, endOf] at h)).2
  revert this
  decide +kernel

/-! ## Laws 3, 5, 7, 30 of a sound start: the invariant over `runBase` -/

theorem polKind_facts {k : Kind} (hk : isPolicyKind k = true) :
    ((Table.v3.entry k).sits = .policy ∨ (Table.v3.entry k).sits = .person) ∧
    (Table.v3.entry k).lasts ≠ .whileSource := by
  cases k <;> first | (simp [isPolicyKind] at hk; done) | decide

theorem find_of_nodup {l : List Item} (hnd : (l.map (·.id)).Nodup) {x : Item} (hx : x ∈ l) :
    find l x.id = some x := by
  unfold find
  induction l with
  | nil => cases hx
  | cons y ys ih =>
    simp only [List.map_cons, List.nodup_cons] at hnd
    rcases List.mem_cons.1 hx with rfl | hx'
    · exact List.find?_cons_of_pos (by simp)
    · have hne : y.id ≠ x.id := fun e => hnd.1 (e ▸ List.mem_map.2 ⟨x, hx', rfl⟩)
      rw [List.find?_cons_of_neg (by simpa using hne)]
      exact ih hnd.2 hx'

theorem taken_start_place {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : isPolicyKind st.kind = true) : a.place = .policy ∨ ∃ p, a.place = .person p := by
  obtain ⟨-, hb, -⟩ := judge_taken hj
  obtain ⟨hpl, -, -, -, hsb, -⟩ := backed_all hb
  have hshape := (startBacked_parts (hsb st hst)).1
  obtain ⟨hsits, hlast⟩ := polKind_facts hk
  have hh : st.hangs = false := by
    revert hshape; cases hc : (Table.v3.entry st.kind).lasts <;> simp_all
  have := ((placed_parts hpl).1 st hst).1
  simp only [hh, Bool.false_and, Bool.false_eq_true, or_false] at this
  rcases hsits with e | e <;> rw [e] at this <;> cases hp : a.place <;> simp_all [Sits.admits]

theorem taken_end_not_policy {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken)
    (hnd : (s.started.map (·.id)).Nodup) (hbs : BaseStart s)
    (hpl : ¬ (a.place = .policy ∨ ∃ p, a.place = .person p))
    {x : Item} (hx : x ∈ s.started) (hk : isPolicyKind x.kind = true) : x.id ∉ a.ends := by
  intro he
  obtain ⟨-, hb, -⟩ := judge_taken hj
  obtain ⟨it, hf, hit⟩ := (placed_parts (backed_all hb).1).2 x.id he
  rw [find_of_nodup hnd hx] at hf
  cases hf
  obtain ⟨hsits, -⟩ := polKind_facts hk
  rcases hit with h | h
  · rcases hsits with e | e <;> rw [e] at h <;> cases h
  · rcases hbs x hx hk with h' | ⟨p, h'⟩
    · exact hpl (.inl (h ▸ h'))
    · exact hpl (.inr ⟨p, h ▸ h'⟩)

theorem policyOf_take_eq {s : State} {a : Act} {now : Stamp} {root : Party}
    (hnew : ∀ st ∈ a.starts, isPolicyKind st.kind = false)
    (hend : ∀ x ∈ s.started, isPolicyKind x.kind = true → x.id ∉ a.ends) :
    policyOf (s.take a now root) = policyOf s := by
  have hN : ∀ q : Item → Bool, (∀ it, q it = true → isPolicyKind it.kind = true) →
      (newItems a now root).filter q = [] := by
    intro q hq
    rw [List.filter_eq_nil_iff]
    intro it hit hqi
    obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
    have := hq _ hqi
    simp only at this
    rw [hnew st hst] at this; cases this
  have hO : ∀ k, isPolicyKind k = true →
      s.started.filter (fun it => it.kind == k && !(s.ended ++ a.ends).contains it.id) =
        s.started.filter (fun it => it.kind == k && !s.ended.contains it.id) := by
    intro k hk
    apply List.filter_congr
    intro x hx
    cases hxk : (x.kind == k)
    · simp
    · have hk' : isPolicyKind x.kind = true := by simp at hxk; rw [hxk]; exact hk
      have := hend x hx hk'
      simp [this]
  have hG : s.started.filter (fun it => it.kind == .globalRule &&
        isLatest (s.started ++ newItems a now root) it) =
      s.started.filter (fun it => it.kind == .globalRule && isLatest s.started it) := by
    apply List.filter_congr
    intro x hx
    cases hxk : (x.kind == .globalRule)
    · simp
    · simp only [Bool.true_and]
      unfold isLatest slotItems
      rw [List.filter_append, hN _ (by
        intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h
        simp at hxk; rw [h.1.1, hxk]; rfl), List.append_nil]
  have k1 := hO .signInWay rfl
  have k2 := hO .key rfl
  have k3 := hO .agentOf rfl
  have k4 := hO .maker rfl
  have n1 := hN (fun it => it.kind == .signInWay && !(s.ended ++ a.ends).contains it.id)
    (by intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h; rw [h.1]; rfl)
  have n2 := hN (fun it => it.kind == .key && !(s.ended ++ a.ends).contains it.id)
    (by intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h; rw [h.1]; rfl)
  have n3 := hN (fun it => it.kind == .agentOf && !(s.ended ++ a.ends).contains it.id)
    (by intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h; rw [h.1]; rfl)
  have n4 := hN (fun it => it.kind == .maker && !(s.ended ++ a.ends).contains it.id)
    (by intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h; rw [h.1]; rfl)
  have n5 := hN (fun it => it.kind == .lendMax) (by intro it h; simp only [beq_iff_eq] at h; rw [h]; rfl)
  have n6 := hN (fun it => it.kind == .vault) (by intro it h; simp only [beq_iff_eq] at h; rw [h]; rfl)
  have n7 := hN (fun it => it.kind == .cap) (by intro it h; simp only [beq_iff_eq] at h; rw [h]; rfl)
  have n8 := hN (fun it => it.kind == .lanesBy) (by intro it h; simp only [beq_iff_eq] at h; rw [h]; rfl)
  have n9 := hN (fun it => it.kind == .globalRule && isLatest (s.started ++ newItems a now root) it)
    (by intro it h; simp only [Bool.and_eq_true, beq_iff_eq] at h; rw [h.1]; rfl)
  simp only [policyOf, take_started, take_ended, List.filter_append, k1, k2, k3, k4, n1, n2, n3,
    n4, n5, n6, n7, n8, n9, hG, List.append_nil]


theorem lineStep_cases (b : BaseRecord) (l : Line) (a : Act) :
    (judge Table.v3 b l.state a = .taken ∧
      (l.step Table.v3 b a).state = (step Table.v3 b l.state a).1 ∧
      (l.step Table.v3 b a).record.length = l.record.length + 1 ∧
      (l.step Table.v3 b a).record.getLast?.map (·.verdict) = some .taken) ∨
    ((l.step Table.v3 b a).state = l.state ∧
      ¬ ((l.step Table.v3 b a).record.length = l.record.length + 1 ∧
        (l.step Table.v3 b a).record.getLast?.map (·.verdict) = some .taken)) := by
  unfold Line.step
  split
  · rename_i v hv
    by_cases hvt : v = .taken
    · subst hvt
      have hj := answer_taken hv
      left
      refine ⟨hj, ?_, by simp, by simp⟩
      simp [step_taken hj]
    · right
      have : (v == .taken) = false := by simpa using hvt
      simp [this, hvt]
  · right; simp

def chg (a : Act) (l0 l : Line) : Prop :=
  placeOk a.place = true ∧ l.record.length = l0.record.length + 1 ∧
    l.record.getLast?.map (·.verdict) = some .taken

instance (a : Act) (l0 l : Line) : Decidable (chg a l0 l) := by
  unfold chg; infer_instance

theorem placeOk_iff (pl : Place) : placeOk pl = true ↔ (pl = .policy ∨ ∃ p, pl = .person p) := by
  cases pl <;> simp [placeOk]

theorem chg_key (pl : Place) (n m : Nat) (o : Option Judged) :
    ((match pl with
      | .policy | .person _ => true
      | _ => false) && n == m + 1 && o.any (·.verdict == .taken)) = true ↔
    (placeOk pl = true ∧ n = m + 1 ∧ o.map (·.verdict) = some .taken) := by
  cases pl <;> cases o <;> simp [placeOk]

theorem baseStep_eq (x : Line × BaseRecord) (a : Act) :
    baseStep Table.v3 x a =
      (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length),
        if chg a x.1 (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)) then
          x.2 ++ [policyOf (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)).state]
        else x.2) := by
  unfold baseStep chg Act.atBasePoint
  simp only [show Table.v3.baseAtOwnPosition = true from rfl,
    show Table.v3.pointsOnChange = true from rfl, ite_true, Bool.not_true, Bool.false_or]
  congr 1
  exact ite_congr (propext (chg_key _ _ _ _)) (fun _ => rfl) (fun _ => rfl)

def Inv (x : Line × BaseRecord) : Prop :=
  BaseStart x.1.state ∧ x.1.state.sound = true ∧ x.2.getLast? = some (policyOf x.1.state)

theorem noPoint_policy {x : Line × BaseRecord} (hx : Inv x) (a : Act)
    (hc : ¬ chg a x.1 (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length))) :
    policyOf (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)).state = policyOf x.1.state := by
  rcases lineStep_cases x.2 x.1 (a.atBasePoint x.2.length) with ⟨hj, hs, hl, hv⟩ | ⟨hs, -⟩
  · have hpl : ¬ ((a.atBasePoint x.2.length).place = .policy ∨
        ∃ p, (a.atBasePoint x.2.length).place = .person p) := fun h => hc ⟨(placeOk_iff _).2 h, hl, hv⟩
    rw [hs, step_taken hj]
    apply policyOf_take_eq
    · intro st hst
      cases hk : isPolicyKind st.kind
      · rfl
      · exact absurd (taken_start_place hj hst hk) hpl
    · intro y hy hk
      exact taken_end_not_policy hj (sound_parts hx.2.1).1 hx.1 hpl hy hk
  · rw [hs]

theorem inv_step {x : Line × BaseRecord} (hx : Inv x) (a : Act) : Inv (baseStep Table.v3 x a) := by
  rw [baseStep_eq]
  have hst : BaseStart (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)).state ∧
      (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)).state.sound = true := by
    rcases lineStep_cases x.2 x.1 (a.atBasePoint x.2.length) with ⟨hj, hs, -, -⟩ | ⟨hs, -⟩
    · rw [hs]
      refine ⟨?_, soundIsKept Table.v3 v3_mem x.2 x.1.state _ hx.2.1⟩
      rw [step_taken hj]
      intro it hit hk
      rw [take_started] at hit
      rcases List.mem_append.1 hit with h | h
      · exact hx.1 it h hk
      · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 h
        exact taken_start_place hj hst hk
    · rw [hs]; exact ⟨hx.1, hx.2.1⟩
  refine ⟨hst.1, hst.2, ?_⟩
  dsimp only
  split
  · simp
  · rw [hx.2.2, noPoint_policy hx a (by assumption)]

theorem inv_foldl (h : List Act) : ∀ x, Inv x → Inv (h.foldl (baseStep Table.v3) x) := by
  induction h with
  | nil => intro x hx; exact hx
  | cons a h ih => intro x hx; exact ih _ (inv_step hx a)

theorem inv_runBase {s : State} (hb : BaseStart s) (hs : s.sound = true) (h : List Act) :
    Inv (runBase Table.v3 s h) :=
  inv_foldl h _ ⟨hb, hs, rfl⟩

theorem at_last {b : BaseRecord} {P : Policy} (h : b.getLast? = some P) {n : Nat}
    (hn : b.length ≤ n) : b.at n = P := by
  unfold BaseRecord.at
  rw [List.getLast?_eq_getElem?] at h
  rw [Nat.min_eq_right (by omega), List.getD_eq_getElem?_getD, h]
  rfl

/-- `theBaseJudgesAnActByItsNewestPolicy`, of a sound start. -/
theorem theBaseJudgesAnActByItsNewestPolicy_ofSound (s : State) (h : List Act) (a : Act)
    (hb : BaseStart s) (hs : s.sound = true) :
    (runBase Table.v3 s (h ++ [a])).1 =
      (runBase Table.v3 s h).1.step Table.v3 [policyOf (runBase Table.v3 s h).1.state]
        (a.atBasePoint (runBase Table.v3 s h).2.length) := by
  have hx := inv_runBase hb hs h
  have e : runBase Table.v3 s (h ++ [a]) = baseStep Table.v3 (runBase Table.v3 s h) a := by
    simp [runBase, List.foldl_append]
  rw [e, baseStep_eq]
  dsimp only
  apply lineStep_congr rfl
  rw [at_last hx.2.2]
  · simp [BaseRecord.at]
  · simp only [judgingPoint, Stamp.later, Act.atBasePoint, show Table.v3.blindAtOwnStamp = false from rfl,
      Bool.false_and, Bool.false_eq_true, ite_false]
    exact Nat.le_max_left _ _

/-- `aBasePointCountsTheActsThatChangeThePolicy`, of a sound start. -/
theorem aBasePointCountsTheActsThatChangeThePolicy_ofSound (s : State) (h : List Act) (a : Act)
    (hb : BaseStart s) (hs : s.sound = true) :
    let x := runBase Table.v3 s h
    let y := runBase Table.v3 s (h ++ [a])
    let changes := y.1.record.length = x.1.record.length + 1 ∧
      (y.1.record.getLast?.map (·.verdict)) = some .taken ∧
      (a.place = .policy ∨ ∃ p, a.place = .person p)
    (changes → y.2 = x.2 ++ [policyOf y.1.state]) ∧
    (¬ changes → y.2 = x.2 ∧ policyOf y.1.state = policyOf x.1.state) := by
  have hx := inv_runBase hb hs h
  have e : runBase Table.v3 s (h ++ [a]) = baseStep Table.v3 (runBase Table.v3 s h) a := by
    simp [runBase, List.foldl_append]
  intro x y changes
  have hy : y = _ := e
  rw [baseStep_eq] at hy
  have hcc : changes ↔ chg a x.1 (x.1.step Table.v3 x.2 (a.atBasePoint x.2.length)) := by
    simp only [changes, chg, hy, placeOk_iff]
    exact ⟨fun ⟨h1, h2, h3⟩ => ⟨h3, h1, h2⟩, fun ⟨h1, h2, h3⟩ => ⟨h2, h3, h1⟩⟩
  refine ⟨fun hc => ?_, fun hc => ?_⟩
  · rw [hy]; dsimp only; rw [ite_cond_eq_true _ _ (eq_true (hcc.1 hc))]
  · have hc' := fun h => hc (hcc.2 h)
    rw [hy]; dsimp only; rw [ite_cond_eq_false _ _ (eq_false hc')]
    exact ⟨rfl, noPoint_policy hx a hc'⟩

end Machine.Proofs.BJudging2
