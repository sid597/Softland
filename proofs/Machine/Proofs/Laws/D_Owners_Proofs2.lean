import Machine.Laws.D_Owners
import Machine.LawsPairs.Fixtures
import Machine.Proofs.ThirdPass

/-!
# Section D (Owners), second half: proofs against the frozen core d7a609cc

The last 18 statements of `Laws/D_Owners.lean` (from
`onlyTheMakingOfALaneIsJudgedByThePolicy`). Proved: `whatOnlyTakesAwayIsAtLevelZero`,
`aClosedLaneStaysReadable` (both mended from run 2's `ADOwners`/`ADClock`).
Proved false: `systemOwnsNothingAndWritesNoFact_false`,
`whoMayMakeALaneIsThePolicys_false`, `whatAClosedLaneTakes_false`. No `sorry`, no
axiom, no `native_decide` (the concrete facts are by `decide +kernel`). The rest
is in `R3/sections/D_Owners-prove-2.md`. Independent of `D_Owners_Proofs.lean`.
-/

namespace Machine.Proofs.DOwners2.AD
open Machine

theorem foldl_max_le : ∀ (ns : List Nat) (m k : Nat), m ≤ k → (∀ n ∈ ns, n ≤ k) →
    ns.foldl max m ≤ k
  | [], _, _, hm, _ => hm
  | n :: ns, m, k, hm, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ k (Nat.max_le.2 ⟨hm, h n (List.mem_cons_self ..)⟩)
      (fun x hx => h x (List.mem_cons_of_mem _ hx))

theorem maxOf_le {ns : List Nat} {k : Nat} (h : ∀ n ∈ ns, n ≤ k) : maxOf ns ≤ k :=
  foldl_max_le ns 0 k (Nat.zero_le _) h

theorem levelAt_le (t : Table) (s : State) (now : Stamp) (a : Act) :
    levelAt t s now a ≤ a.level t s.started := by
  unfold levelAt
  split
  · exact Nat.zero_le _
  · exact Nat.le_refl _

theorem endsFreely_endLevel {k : Kind} (h : k.endsFreely = true) :
    (Table.v3.entry k).endLevel = 0 := by
  revert h; cases k <;> decide

theorem endLevel_free {started : List Item} {e : Id}
    (h : ∀ it, find started e = some it → it.kind.endsFreely = true) :
    endLevel Table.v3 started e = 0 := by
  unfold endLevel
  cases hf : find started e with
  | none => rfl
  | some it => exact endsFreely_endLevel (h it hf)

end Machine.Proofs.DOwners2.AD

namespace Machine.Proofs.DOwners2
open Machine Machine.Proofs.DOwners2.AD

/-- Laws 19, 20, 21. -/
theorem whatOnlyTakesAwayIsAtLevelZero : Machine.Laws.whatOnlyTakesAwayIsAtLevelZero := by
  intro s now a hs he
  have hl : a.level Table.v3 s.started = 0 := by
    refine Nat.le_zero.1 (maxOf_le fun n hn => ?_)
    rcases List.mem_append.1 hn with hn | hn
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hn
      rcases hs st hst with hk | hk | ⟨hk, c, u, hp, hc, hce⟩
      · rw [show (Table.v3.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v3.entry st.kind).level = .is 0 by rw [hk]; rfl]; exact Nat.le_refl 0
      · rw [show (Table.v3.entry st.kind).level = .named by rw [hk]; rfl, hp]
        simp only
        unfold contentLevel
        split
        · exact Nat.le_refl _
        · refine maxOf_le fun m hm => ?_
          rw [hc, List.map_nil, List.nil_append] at hm
          obtain ⟨e, he', rfl⟩ := List.mem_map.1 hm
          rw [endLevel_free (hce e he')]; exact Nat.le_refl 0
    · obtain ⟨e, he', rfl⟩ := List.mem_map.1 hn
      rw [endLevel_free (he e he')]; exact Nat.le_refl 0
  refine ⟨hl, ?_⟩
  have := levelAt_le Table.v3 s now a
  omega

end Machine.Proofs.DOwners2

namespace Machine.Proofs.DOwners2.AD
open Machine

theorem rightOn_kind {it : Item} {pl : Place} {r : Right} (h : rightOn it pl = some r) :
    it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent := by
  unfold rightOn at h
  cases pl with
  | part n =>
    simp only at h
    split at h
    · rename_i hk; exact .inl (by simpa using hk)
    · split at h
      · rename_i hk
        simp only [Bool.or_eq_true, beq_iff_eq] at hk
        exact .inr hk
      · cases h
  | _ => cases h

theorem ancestors_src {started : List Item} {j : Id} :
    ∀ {f : Nat} {i : Id}, j ∈ ancestors started true f i →
      ∃ y ∈ started, y.hangs = true ∧ y.src = some j
  | 0, _, h => by simp [ancestors] at h
  | f + 1, i, h => by
    rw [ancestors] at h
    cases hf : find started i with
    | none => rw [hf] at h; cases h
    | some it =>
      rw [hf] at h
      simp only at h
      cases hh : it.hangs with
      | false => simp [hh] at h
      | true =>
        cases hs : it.src with
        | none => simp [hh, hs] at h
        | some j' =>
          simp only [hh, hs, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
            List.mem_cons] at h
          rcases h with rfl | h
          · exact ⟨it, find_mem hf, hh, hs⟩
          · exact ancestors_src h

theorem hangsOnEarlier_spec :
    ∀ (l : List Item) (seen : List (Id × Kind)), hangsOnEarlier l seen = true →
      ∀ y ∈ l, y.hangs = true → ∃ jj, y.src = some jj ∧
        ((∃ q ∈ seen, q.1 = jj ∧ (q.2 = .ownership ∨ q.2 = .given ∨ q.2 = .lent)) ∨
          ∃ x ∈ l, x.id = jj ∧ (x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent))
  | [], _, _, y, hy, _ => by cases hy
  | it :: rest, seen, h, y, hy, hh => by
    rw [hangsOnEarlier, Bool.and_eq_true] at h
    rcases List.mem_cons.1 hy with rfl | hy
    · have h1 := h.1
      rw [hh] at h1
      simp only [Bool.not_true, Bool.false_or, Option.any_eq_true, List.any_eq_true,
        Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true] at h1
      obtain ⟨jj, hs, q, hq, hq1, hq2⟩ := h1
      exact ⟨jj, hs, .inl ⟨q, hq, hq1, by rcases hq2 with (h | h) | h <;> simp [h]⟩⟩
    · obtain ⟨jj, hs, hq⟩ := hangsOnEarlier_spec rest _ h.2 y hy hh
      refine ⟨jj, hs, ?_⟩
      rcases hq with ⟨q, hq, hq1, hq2⟩ | ⟨x, hx, hx1, hx2⟩
      · rcases List.mem_cons.1 hq with rfl | hq
        · exact .inr ⟨it, List.mem_cons_self .., hq1, hq2⟩
        · exact .inl ⟨q, hq, hq1, hq2⟩
      · exact .inr ⟨x, List.mem_cons_of_mem _ hx, hx1, hx2⟩

/-- Ending lanes changes no right's standing, in a state whose ids differ and
in which what hangs hangs on a right. -/
theorem stands_end_lanes {started : List Item} {ended es : List Id}
    (hd : (started.map (·.id)).Nodup) (hho : hangsOnEarlier started [] = true)
    (hes : ∀ e ∈ es, ∃ x ∈ started, x.id = e ∧ x.kind = .lane)
    {it : Item} (hit : it ∈ started)
    (hk : it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent) :
    stands started (ended ++ es) it.id = stands started ended it.id := by
  have hf := find_of_mem hd hit
  unfold stands
  rw [hf]
  simp only
  split
  · rfl
  · rw [Bool.eq_iff_iff, chainLive_ends]
    refine ⟨fun h => h.1, fun h => ⟨h, fun e he => ?_⟩⟩
    obtain ⟨x, hx, hxe, hxk⟩ := hes e he
    refine ⟨fun hie => ?_, fun hanc => ?_⟩
    · have := find_of_mem hd hx
      rw [hxe, ← hie, hf] at this
      cases this
      rcases hk with h' | h' | h' <;> rw [hxk] at h' <;> cases h'
    · obtain ⟨y, hy, hyh, hys⟩ := ancestors_src hanc
      obtain ⟨jj, hs, hq⟩ := hangsOnEarlier_spec started [] hho y hy hyh
      rw [hys] at hs
      cases hs
      rcases hq with ⟨q, hq, -⟩ | ⟨z, hz, hz1, hz2⟩
      · cases hq
      · have h1 := find_of_mem hd hz
        have h2 := find_of_mem hd hx
        rw [hz1] at h1
        rw [hxe, h1] at h2
        cases h2
        rcases hz2 with h' | h' | h' <;> rw [hxk] at h' <;> cases h'

end Machine.Proofs.DOwners2.AD

namespace Machine.Proofs.DOwners2
open Machine Machine.Proofs.DOwners2.AD

theorem rightNow_some {started : List Item} {it : Item} {pl : Place} {r : Right}
    (h : rightNow started it pl = some r) : ∃ r', rightOn it pl = some r' := by
  unfold rightNow at h
  cases hr : rightOn it pl with
  | none => rw [hr] at h; cases h
  | some r' => exact ⟨r', rfl⟩

/-- Law 20. -/
theorem aClosedLaneStaysReadable : Machine.Laws.aClosedLaneStaysReadable := by
  intro t base l a p hwm hstarts hends
  simp only [State.wellMade, Bool.and_eq_true] at hwm
  obtain ⟨⟨⟨⟨hsound, -⟩, hho⟩, -⟩, -⟩ := hwm
  obtain ⟨hd, -, -, -⟩ := sound_parts hsound
  simp only [Line.seenBy]
  rcases lineStep_cases t base l a with e | ⟨-, -, e⟩
  · rw [e]
  · rw [e]
    have hst : (l.state.take a (judgingPoint t l.state a) (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)).started = l.state.started := by
      rw [take_started]; simp [newItems, hstarts]
    rw [hst]
    refine List.filter_congr fun it _ => ?_
    have hms : ∀ (who : Party) (pl : Place),
        maySee (l.state.take a (judgingPoint t l.state a) (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)) who pl = maySee l.state who pl := by
      intro who pl
      unfold maySee
      rw [hst, take_ended]
      have hes : ∀ e ∈ a.ends, ∃ x ∈ l.state.started, x.id = e ∧ x.kind = .lane := by
        intro e he
        have := hends e he
        cases hf : find l.state.started e with
        | none => rw [hf] at this; cases this
        | some x =>
          rw [hf] at this
          exact ⟨x, find_mem hf, find_id hf, by simpa using this⟩
      rw [Bool.eq_iff_iff]
      simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true]
      refine exists_congr fun x => and_congr_right fun hx => ?_
      constructor
      · rintro ⟨⟨h1, r, hr, h2⟩, h3⟩
        refine ⟨⟨h1, r, hr, h2⟩, ?_⟩
        rwa [stands_end_lanes hd hho hes hx (rightOn_kind (rightNow_some hr).choose_spec)] at h3
      · rintro ⟨⟨h1, r, hr, h2⟩, h3⟩
        refine ⟨⟨h1, r, hr, h2⟩, ?_⟩
        rwa [stands_end_lanes hd hho hes hx (rightOn_kind (rightNow_some hr).choose_spec)]
    rw [hms]

end Machine.Proofs.DOwners2

namespace Machine.Proofs.DOwners2
open Machine Machine.Pairs Machine.LawsPairs

def sm : Start := { id := 641, kind := .maker, holder := .system, payload := .body .none }
def sysMaker : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1, starts := [sm], standsOn := [101] }

theorem systemOwnsNothingAndWritesNoFact_false : ¬ Laws.systemOwnsNothingAndWritesNoFact := fun h =>
  (h b0 aBase3 sysMaker (by decide +kernel)).1 sm (List.Mem.head _) (by decide) rfl

def sysS : Sender := { who := .system }
def sysMake (s : Sender) : Act :=
  { id := own s 10, sender := s, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 12, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def polSys (who : Party) : BaseRecord := [{ pol0 with makers := [(900, who, 4)] }]

theorem whoMayMakeALaneIsThePolicys_false : ¬ Laws.whoMayMakeALaneIsThePolicys := fun h => by
  have hj : judge Table.v3 (polSys .system) {} (sysMake sysS) = .taken := by decide +kernel
  obtain ⟨_, _, H⟩ := h (polSys .system) (sysMake sysS) hj
  have hs : ({ seats := [⟨11, 4, 1⟩], T := 1 } : OwnerState) ∈ statesOf (sysMake sysS) := by decide +kernel
  have := (H _ hs ⟨11, 4, 1⟩ (List.Mem.head _)).2.1
  rcases this with h1 | ⟨n, h1, _⟩ <;> simp [sysMake, sysS] at h1

def sC : State := (run .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]).state
def endState : Act := endOf 372 (me 1) .fixed [100]
def vEnd : Act := voice 371 1 101 endState (some 100)

theorem whatAClosedLaneTakes_false : ¬ Laws.whatAClosedLaneTakes := fun h => by
  have hw : sC.wellMade = true := by decide +kernel
  have ho : openOf sC = .closed := by decide +kernel
  have hj : judge Table.v3 b0 sC vEnd = .taken := by decide +kernel
  have key := (h b0 sC vEnd hw ho hj).1 _ (List.Mem.head _)
  rcases key with k | k | ⟨_, c, u, hp, hc⟩ | k | k
  · revert k; decide +kernel
  · revert k; decide +kernel
  · have e : vEnd.starts[0].payload = .names (contentOf endState) (some 100) := rfl
    have hp' : (vEnd.starts[0]).payload = .names c u := hp
    rw [e] at hp'
    cases hp'
    rcases hc with ⟨_, hf⟩ | hs | ht
    · have hm : 100 ∈ (contentOf endState).ends := by decide +kernel
      have hq : (find sC.started 100).map (·.kind.endsFreely) = some false := by decide +kernel
      cases hfi : find sC.started 100 with
      | none => rw [hfi] at hq; simp at hq
      | some it =>
        have := hf 100 hm it hfi
        rw [hfi] at hq; simp at hq; simp [hq] at this
    · revert hs; decide +kernel
    · revert ht; decide +kernel
  · obtain ⟨x, os, _, hne, _⟩ := k
    exact hne (by decide +kernel)
  · revert k; decide +kernel
end Machine.Proofs.DOwners2
