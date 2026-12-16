import Machine.Proofs.Grounding
import Machine.Pairs

/-!
# The clean end

`theCleanEnd` (laws 26, 52), and the history that forced the one change made
to `Core.lean`: a sound state ends only ids that it started.
-/

namespace Machine.Proofs
open Machine

/-- The right an item gives, if it is a given or a lent one, or a release. -/
def rightOf (it : Item) : Option (Party × Right) :=
  if it.kind.isRight then
    (match it.payload with
     | .body (.right r) => some (it.holder, r)
     | _ => none)
  else none

theorem liveRights_eq (s : State) :
    liveRights s = s.started.filterMap (fun it =>
      if stands s.started s.ended it.id then rightOf it else none) := by
  unfold liveRights
  congr 1
  funext it
  unfold rightOf
  cases it.kind.isRight <;>
    cases stands s.started s.ended it.id <;> simp <;> rfl

theorem lentUnder_false_iff {s : State} {x : Id} :
    lentUnder s x = false ↔ ∀ it ∈ s.started, hangsUnder s.started it.id x = true →
      (if stands s.started s.ended it.id then rightOf it else none) = none := by
  unfold lentUnder
  rw [List.any_eq_false]
  refine forall_congr' fun it => forall_congr' fun _ => ?_
  unfold rightOf
  cases it.kind.isRight <;>
    cases stands s.started s.ended it.id <;> cases hangsUnder s.started it.id x <;> simp <;>
    split <;> simp_all

/-- A list of choices, split by a test. -/
theorem filterMap_split {α β : Type} (f : α → Option β) (q : α → Bool) (l : List α) :
    (l.filterMap f).Perm
      (l.filterMap (fun y => if q y then none else f y) ++
        l.filterMap (fun y => if q y then f y else none)) := by
  induction l with
  | nil => exact .nil
  | cons y l ih =>
    cases hq : q y <;> cases hf : f y <;> simp only [List.filterMap_cons, hq, hf]
    · simpa using ih
    · simpa using ih
    · simpa using ih
    · simp only [ite_true]
      exact (List.Perm.cons _ ih).trans List.perm_middle.symm

/-- Where ids differ, a choice that only one item meets gives one value. -/
theorem filterMap_single {β : Type} {f : Item → Option β} {v : β} {it : Item} :
    ∀ {l : List Item}, (l.map (·.id)).Nodup → it ∈ l → f it = some v →
      (∀ y ∈ l, y.id ≠ it.id → f y = none) → l.filterMap f = [v]
  | [], _, h, _, _ => by cases h
  | y :: l, hd, h, hv, hne => by
    simp only [List.map_cons, List.nodup_cons] at hd
    rcases List.mem_cons.1 h with rfl | h'
    · have : l.filterMap f = [] := by
        rw [List.filterMap_eq_nil_iff]
        intro y hy
        refine hne y (List.mem_cons_of_mem _ hy) fun e => hd.1 ?_
        exact List.mem_map.2 ⟨y, hy, e⟩
      simp [hv, this]
    · have hy : f y = none := by
        refine hne y (List.mem_cons_self ..) fun e => hd.1 ?_
        exact List.mem_map.2 ⟨it, h', e.symm⟩
      rw [List.filterMap_cons, hy]
      exact filterMap_single hd.2 h' hv fun z hz => hne z (List.mem_cons_of_mem _ hz)

theorem filterMap_congr' {α β : Type} {f g : α → Option β} {l : List α}
    (h : ∀ y ∈ l, f y = g y) : l.filterMap f = l.filterMap g := by
  induction l with
  | nil => rfl
  | cons y l ih =>
    rw [List.filterMap_cons, List.filterMap_cons, h y (List.mem_cons_self ..),
      ih fun z hz => h z (List.mem_cons_of_mem _ hz)]

/- taken out (run 5, tier 2): on edition 4 each of the two acts also ends what
it used (D7, `usedBy`). Neither has a write, so what each used is the voices it
stands on that agree to it: the ended list after both is
`s.ended ++ [x] ++ usedBy s e ++ usedBy s1 g`, not `s.ended ++ [x]`
(`hended`, `hended2`, and `stands_take`'s hypothesis below). The proof needs
one invariant of a sound state: no item hangs on a voice (`hangsOnEarlier`
takes only an ownership, a given or lent right, a hand or a maker as what an
item hangs on), so ending a voice unseats no right and `liveRights` is
unchanged by it. Listed in `Check.lean` with that need.
/-- Laws 26, 52. -/
theorem theCleanEnd : Machine.theCleanEnd := by
  intro t ht base s e g x it st hsound hf hk hst hes hee hgs hge hsk hsh hsp hje hjg
  simp only [step_snd] at hje hjg
  -- neither table makes the ids of an act's starts (edition 3)
  have hid0 : ∀ a : Act, t.idsOf a = a := fun a =>
    Contract.idsOf_of_not_madeIds (by simp at ht; rcases ht with rfl | rfl <;> rfl) a
  -- the state after the end
  generalize hn1 : judgingPoint t s e = n1 at *
  have h1 : (step t base s e).1 = s.take e n1 (actRoot e s.started (base.at n1.base).agents) := by
    rw [step_taken hje, hn1, hid0]
  generalize actRoot e s.started (base.at n1.base).agents = r1 at h1
  rw [h1] at hjg ⊢
  have hs1 : (s.take e n1 r1).sound = true := by
    rw [← h1]; exact soundIsKept t ht base s e hsound
  have hstarted : (s.take e n1 r1).started = s.started := by
    rw [take_started, newItems, hes]; simp
  have hended : (s.take e n1 r1).ended = s.ended ++ [x] := by rw [take_ended, hee]
  -- the give
  obtain ⟨hl, hb, -⟩ := judge_taken hjg
  have hstm : st ∈ (t.idsOf g).starts := by rw [hid0, hgs]; exact List.mem_cons_self ..
  have hnew := (live_parts hl).1 st hstm
  obtain ⟨hhang, hslot, src, r, q, hsrc, -⟩ := given_start ht hsk ((backed_parts hb).2.1 st hstm)
  generalize hn2 : judgingPoint t (s.take e n1 r1) g = n2 at *
  rw [step_taken hjg, hn2, hid0]
  generalize actRoot g (s.take e n1 r1).started (base.at n2.base).agents = r2
  -- the parts of the states
  obtain ⟨hd, hen, -, hsl⟩ := sound_parts hsound
  have hitm := find_mem hf
  have hid := find_id hf
  have hitslot : it.slot = none := by
    rcases hsl.1 it hitm with h | ⟨-, h, -⟩
    · exact h
    · exact absurd hk h
  have hright : rightOf it = some (it.holder, r) := by
    have : it.payload = .body (.right r) := by rw [← hsp]; exact hsrc.payload
    simp [rightOf, hk, this, Kind.isRight]
  -- what the new item gives
  let new : Item :=
    { st with place := g.place, stamp := n2, root := r2,
              giver := (if isPermission st.kind then some g.sender.who else none),
              givenFrom := (if isPermission st.kind && !st.hangs then st.src else none),
              lentFrom := (if isPermission st.kind && st.hangs then st.src else none) }
  have hstarted2 : ((s.take e n1 r1).take g n2 r2).started = s.started ++ [new] := by
    rw [take_started, hstarted, newItems, hgs]; rfl
  have hended2 : ((s.take e n1 r1).take g n2 r2).ended = s.ended ++ [x] := by
    rw [take_ended, hended, hge]; simp
  have hnotin : st.id ∉ s.started.map (·.id) := by rw [← hstarted]; exact hnew
  have hfnew : find (s.started ++ [new]) st.id = some new := by
    have : find s.started st.id = none := by
      cases h : find s.started st.id with
      | none => rfl
      | some _ => exact absurd (find_isSome_iff.1 (by rw [h]; rfl)) hnotin
    unfold find at *
    simp [List.find?_append, this, new]
  have hnewlive : stands (s.started ++ [new]) (s.ended ++ [x]) new.id = true := by
    show stands _ _ st.id = true
    rw [stands_eq_chainLive hfnew hslot]
    refine chainLive_succ.2 ⟨new, hfnew, ?_, .inl hhang⟩
    intro h
    rcases List.mem_append.1 h with h | h
    · exact hnotin (hen _ h)
    · rw [List.mem_singleton.1 h] at hnotin
      exact hnotin (List.mem_map.2 ⟨it, hitm, hid⟩)
  have hnewright : rightOf new = some (it.holder, r) := by
    have h1 : new.kind = .given := hsk
    have h2 : new.payload = .body (.right r) := hsrc.payload
    have h3 : new.holder = it.holder := hsh
    simp [rightOf, h1, h2, h3, Kind.isRight]
  -- what each old item gives after the two acts
  let f : Item → Option (Party × Right) := fun y =>
    if stands s.started s.ended y.id then rightOf y else none
  have hold : ∀ y ∈ s.started,
      (if stands (s.started ++ [new]) (s.ended ++ [x]) y.id then rightOf y else none) =
        (if y.id == x then none else if hangsUnder s.started y.id x then none else f y) := by
    intro y hy
    cases hr : rightOf y with
    | none => simp [f, hr]
    | some v =>
      have hfy := find_of_mem hd hy
      cases hys : y.slot with
      | some sl =>
        -- an item in a slot hangs on nothing, is not `x`, and stands as it stood
        have hyh : y.hangs = false := by
          rcases hsl.1 y hy with h | ⟨h, -, -⟩
          · rw [hys] at h; cases h
          · exact h
        have hyx : (y.id == x) = false := by
          rw [beq_eq_false_iff_ne]
          intro e
          have := find_of_mem hd hy
          rw [e, ← hid, find_of_mem hd hitm] at this
          cases this
          rw [hitslot] at hys
          cases hys
        have hyu : hangsUnder s.started y.id x = false := by
          simp [hangsUnder, ancestors, hfy, hyh]
        have hst' : stands (s.started ++ [new]) (s.ended ++ [x]) y.id =
            stands s.started s.ended y.id := by
          simp [stands, find_append hfy, hfy, hys, isLatest, slotItems, List.filter_append,
            new, hslot]
        simp [f, hyx, hyu, hst', hr]
      | none =>
        have key : stands (s.started ++ [new]) (s.ended ++ [x]) y.id = true ↔
            stands s.started s.ended y.id = true ∧ y.id ≠ x ∧
              hangsUnder s.started y.id x = false := by
          constructor
          · intro h
            have h' : stands ((s.take e n1 r1).take g n2 r2).started ((s.take e n1 r1).take g n2 r2).ended
                y.id = true := by rw [hstarted2, hended2]; exact h
            have h1 := (stands_of_take hs1 (by rw [hstarted]; exact hfy) hys h').1
            obtain ⟨h2, h3⟩ := stands_of_take hsound hfy hys h1
            exact ⟨h2, h3 x (by rw [hee]; exact List.mem_cons_self ..)⟩
          · rintro ⟨h1, h2, h3⟩
            have h4 : stands (s.take e n1 r1).started (s.take e n1 r1).ended y.id = true := by
              refine stands_take hfy hys h1 fun e' he' => ?_
              rw [hee, List.mem_singleton] at he'
              rw [he']
              exact ⟨h2, h3⟩
            have h5 : stands ((s.take e n1 r1).take g n2 r2).started ((s.take e n1 r1).take g n2 r2).ended
                y.id = true := by
              refine stands_take (by rw [hstarted]; exact hfy) hys h4 fun e' he' => ?_
              rw [hge] at he'
              cases he'
            rw [hstarted2, hended2] at h5
            exact h5
        cases hx : (y.id == x) <;> cases hu : hangsUnder s.started y.id x <;>
          cases hy' : stands s.started s.ended y.id <;>
          cases hz : stands (s.started ++ [new]) (s.ended ++ [x]) y.id <;>
          simp [f, hy', hr] <;> simp_all
  -- the two lists, side by side
  have hafter : liveRights ((s.take e n1 r1).take g n2 r2) =
      s.started.filterMap (fun y =>
        if y.id == x then none else if hangsUnder s.started y.id x then none else f y) ++
        [(it.holder, r)] := by
    rw [liveRights_eq, hstarted2, hended2, List.filterMap_append]
    congr 1
    · exact filterMap_congr' hold
    · simp [hnewlive, hnewright]
  have hbefore : (liveRights s).Perm
      (s.started.filterMap (fun y =>
        if y.id == x then none else if hangsUnder s.started y.id x then none else f y) ++
        [(it.holder, r)] ++
        s.started.filterMap (fun y => if hangsUnder s.started y.id x then f y else none)) := by
    rw [liveRights_eq]
    refine (filterMap_split f (fun y => hangsUnder s.started y.id x) s.started).trans ?_
    refine List.Perm.append_right _ ?_
    refine (filterMap_split _ (fun y => y.id == x) s.started).trans ?_
    refine List.Perm.append_left _ (List.Perm.of_eq ?_)
    refine filterMap_single hd hitm ?_ ?_
    · have h0 : hangsUnder s.started it.id x = false := by
        have h := hst
        rw [stands_eq_chainLive hf hitslot] at h
        rw [hid]
        simpa [hangsUnder] using not_above_itself h
      show (if it.id == x then
        (if hangsUnder s.started it.id x then none else f it) else none) = _
      rw [h0]
      simp [f, hid, hst, hright]
    · intro y _ hne
      rw [hid] at hne
      simp [hne]
  rw [hafter, lentUnder_false_iff]
  constructor
  · intro h
    have hlen := (h.trans hbefore).length_eq
    rw [List.length_append (as := _ ++ _)] at hlen
    have hnil : s.started.filterMap
        (fun y => if hangsUnder s.started y.id x then f y else none) = [] :=
      List.eq_nil_of_length_eq_zero (by omega)
    rw [List.filterMap_eq_nil_iff] at hnil
    intro y hy hu
    have h2 := hnil y hy
    simp only [hu, ite_true] at h2
    exact h2
  · intro h
    have hnil : s.started.filterMap
        (fun y => if hangsUnder s.started y.id x then f y else none) = [] := by
      rw [List.filterMap_eq_nil_iff]
      intro y hy
      cases hu : hangsUnder s.started y.id x with
      | false => rfl
      | true =>
        simp only [ite_true]
        exact h y hy hu
    rw [hnil, List.append_nil] at hbefore
    exact hbefore.symm
-/

/-! ### Why a sound state ends only what it started

As `Core.lean` first had it, a sound state could hold an id in `ended` that
nothing had started. A give may then take that id, since `Live` asks only that
it is not among the started ones, and the right it starts is dead at once. -/

open Machine.Pairs

/-- Soundness as `Core.lean` first had it. -/
def soundBefore (s : State) : Bool :=
  distinct (s.started.map (·.id)) &&
  s.started.all (fun it =>
    (!it.hangs || (it.src.bind (find s.started)).isSome) &&
    (it.slot.isNone || !(it.hangs || it.kind == .given || it.kind == .lent)))

/-- D holds 301 from A. Id 305 is in `ended`, and nothing ever started it. -/
def strayEnd : State := { stateOf [g1] with ended := [305] }

/-- Owner B ends 301 and A gives D the same right again, as 305. Both acts are
taken and nothing was lent under 301, yet D is left with no right. So
`theCleanEnd` was false for `soundBefore`. -/
theorem theCleanEnd_was_false :
    soundBefore strayEnd = true ∧ strayEnd.sound = false ∧
    (step .v3 b0 strayEnd endG).2 = .taken ∧
    (step .v3 b0 (step .v3 b0 strayEnd endG).1 regive).2 = .taken ∧
    lentUnder strayEnd 301 = false ∧
    liveRights strayEnd = [(.person 4, full)] ∧
    liveRights (step .v3 b0 (step .v3 b0 strayEnd endG).1 regive).1 = [] := by
  decide +kernel

end Machine.Proofs
