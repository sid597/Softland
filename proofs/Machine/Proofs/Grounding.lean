import Machine.Proofs.Chains
import Machine.Edition2Pairs

/-!
# Item 3: grounding, the clean end apart

Eight of the nine statements of `MACHINE.md` §16 item 3. The ninth,
`theCleanEnd`, is in `Machine/Proofs/CleanEnd.lean`.
-/

namespace Machine.Proofs
open Machine

/-- Laws 25, 27. -/
theorem anEndUnseatsExactlyWhatHangsOnIt : Machine.anEndUnseatsExactlyWhatHangsOnIt := by
  intro started ended x i
  exact chainLive_end started ended x (started.length + 1) i

/-! ### What stands after a taken act -/

/-- What stood and neither was ended nor hangs on what was ended, stands. -/
theorem stands_take {s : State} {a : Act} {now : Stamp} {root : Party} {i : Id} {it : Item}
    (hf : find s.started i = some it) (hs : it.slot = none)
    (h : stands s.started s.ended i = true)
    (he : ∀ e ∈ a.ends, i ≠ e ∧ hangsUnder s.started i e = false) :
    stands (s.take a now root).started (s.take a now root).ended i = true := by
  rw [stands_eq_chainLive hf hs] at h
  rw [take_started, take_ended, stands_eq_chainLive (find_append hf) hs]
  have h1 : chainLive (s.started ++ newItems a now root) (s.ended ++ a.ends)
      (s.started.length + 1) i = true := by
    rw [chainLive_ends]
    refine ⟨chainLive_append h, fun e hm => ⟨(he e hm).1, ?_⟩⟩
    rw [ancestors_append h]
    simpa [hangsUnder] using (he e hm).2
  exact chainLive_fuel h1 (by simp)

/-- In a sound state, what stands after a taken act stood before it, was not
ended by it and does not hang on what it ended. -/
theorem stands_of_take {s : State} {a : Act} {now : Stamp} {root : Party} {i : Id} {it : Item}
    (hsound : s.sound = true) (hf : find s.started i = some it) (hs : it.slot = none)
    (h : stands (s.take a now root).started (s.take a now root).ended i = true) :
    stands s.started s.ended i = true ∧
      ∀ e ∈ a.ends, i ≠ e ∧ hangsUnder s.started i e = false := by
  obtain ⟨-, -, hsrc, -⟩ := sound_parts hsound
  rw [take_started, take_ended, stands_eq_chainLive (find_append hf) hs] at h
  have h1 := chainLive_of_append hsrc (by rw [hf]; rfl) h
  rw [chainLive_ends] at h1
  obtain ⟨h2, h3⟩ := h1
  have h4 := chainLive_bounded h2
  refine ⟨by rw [stands_eq_chainLive hf hs]; exact h4, fun e he => ⟨(h3 e he).1, ?_⟩⟩
  have := (h3 e he).2
  rw [ancestors_stable h2 h4] at this
  simpa [hangsUnder] using this

theorem find_any_spec {started : List Item} {i : Id}
    (h : (find started i).any (fun it => it.slot.isNone) = true) :
    ∃ it, find started i = some it ∧ it.slot = none := by
  cases hf : find started i with
  | none => simp [hf] at h
  | some it => exact ⟨it, rfl, by simpa [hf] using h⟩

/-- Law 26. -/
theorem endedIsEnded : Machine.endedIsEnded := by
  intro t base s a i hsound hi h
  obtain ⟨it, hf, hs⟩ := find_any_spec hi
  by_cases ht : judge t base s a = .taken
  · rw [step_taken ht, ← Bool.not_eq_true]
    intro h'
    rw [(stands_of_take hsound hf hs h').1] at h
    cases h
  · rw [step_refused ht]
    exact h

/-- Laws 25, 26, 27. -/
theorem onlyWhatHangsFalls : Machine.onlyWhatHangsFalls := by
  intro t base s a i ht hi h hn he
  obtain ⟨it, hf, hs⟩ := find_any_spec hi
  rw [step_taken ht]
  exact stands_take hf hs h fun e hm => ⟨fun h => hn (h ▸ hm), he e hm⟩

/-- Law 27. -/
theorem whatAnOwnerGaveStands : Machine.whatAnOwnerGaveStands := by
  intro t base s a g ht _ _ hf _ hh hs h hn
  rw [step_taken ht]
  refine stands_take hf hs h fun e hm => ⟨fun h => hn (h ▸ hm), ?_⟩
  simp [hangsUnder, ancestors, hf, hh]

/-! ### Starts -/

/-- A start that the table has lent (laws 22, 24): its source is one the act
stands on, whether the lend is of a right or of a piece. -/
theorem lend_src {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {sent : List Sent} {outside : List Id} {now : Stamp} {si : SignIns} {st : Start}
    (e1 : (t.entry st.kind).startedBy = .lend) (hc : codeStarter t st.kind .lend = .lend)
    (h : startBacked t a started sent ended now si st outside = true) :
    ∃ j, st.src = some j ∧ (find started j).isSome = true := by
  simp only [startBacked, e1, hc, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  have key : ∀ it, st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) = some it →
      ∃ j, st.src = some j ∧ (find started j).isSome = true := by
    intro it hsi
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨-, h2, -, -⟩ := srcItem_spec hsi
      exact ⟨i, rfl, by rw [h2]; rfl⟩
  cases hsi : st.src.bind (fun i => (stood a started).find? (fun it => it.id == i)) with
  | some it => exact key it hsi
  | none =>
    rw [hsi] at h5
    split at h5 <;> simp_all

/-- A start that hangs is a lend or a voice; its source is a started item. And
a start in a slot neither hangs nor is a right. -/
theorem start_sound {t : Table} (ht : t ∈ Two) {a : Act}
    {started : List Item} {ended : List Id} {sent : List Sent} {outside : List Id} {now : Stamp}
    {si : SignIns} {st : Start}
    (h : startBacked t a started sent ended now si st outside = true) :
    (st.hangs = true → ∃ j, st.src = some j ∧ (find started j).isSome = true) ∧
    (st.slot = none ∨ (st.hangs = false ∧ st.kind ≠ .given ∧ st.kind ≠ .lent)) := by
  have lasting : (t.entry st.kind).lasts = .whileSource →
      st.kind = .lent ∨ st.kind = .voice ∨ st.kind = .release := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> cases st.kind <;> decide
  have e1 := (entry_given ht).2
  have e2 := (entry_lent ht).2
  have h' := h
  simp only [startBacked, Bool.and_eq_true] at h'
  obtain ⟨⟨⟨⟨-, h2⟩, -⟩, h4⟩, -⟩ := h'
  constructor
  · intro hh
    have hl : (t.entry st.kind).lasts = .whileSource := by
      cases hc : (t.entry st.kind).lasts <;> simp [hc, hh] at h2 ⊢
    rcases lasting hl with hk | hk | hk
    · have e := (entry_lent ht).1
      rw [← hk] at e
      exact lend_src e (by rw [codeStarter_kind ht (.inr (.inl hk))]) h
    · obtain ⟨-, -, -, hsrc, -⟩ := voice_payload hk h4
      exact hsrc
    · rcases entry_release ht with ⟨e, -⟩ | e
      · rw [← hk] at e
        exact lend_src e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h
      · rw [← hk] at e
        exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk))]) h).elim
  · cases hs : st.slot with
    | none => exact .inl rfl
    | some _ =>
      have hl : (t.entry st.kind).lasts = .untilReplaced := by
        cases hc : (t.entry st.kind).lasts <;> simp [hc, hs] at h2 ⊢
      refine .inr ⟨by simpa [hl, hs] using h2, ?_, ?_⟩
      · intro hk; rw [hk, e1] at hl; cases hl
      · intro hk; rw [hk, e2] at hl; cases hl

/-- A sound state stays sound. -/
theorem soundIsKept : Machine.soundIsKept := by
  intro t ht base s a hsound
  by_cases hj : judge t base s a = .taken
  · obtain ⟨hl, hb, -⟩ := judge_taken hj
    obtain ⟨h1, h2, h3, h4⟩ := sound_parts hsound
    obtain ⟨l1, l2, l3, -, -⟩ := live_parts hl
    obtain ⟨-, b2, -⟩ := backed_parts hb
    have hnew : ∀ it ∈ newItems a (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents), ∃ st ∈ a.starts,
        it.id = st.id ∧ it.hangs = st.hangs ∧ it.src = st.src ∧ it.slot = st.slot ∧ it.kind = st.kind := by
      intro it hit
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      exact ⟨st, hst, rfl, rfl, rfl, rfl, rfl⟩
    rw [step_taken hj]
    refine sound_of_parts ?_ ?_ ?_ ?_
    · rw [take_started, List.map_append, newItems_ids, List.nodup_append]
      refine ⟨h1, l2, ?_⟩
      intro i hi j hj' e
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hj'
      exact l1 st hst (e ▸ hi)
    · intro e he
      rw [take_started, List.map_append]
      rw [take_ended] at he
      rcases List.mem_append.1 he with he | he
      · exact List.mem_append_left _ (h2 e he)
      · exact List.mem_append_left _ (l3 e he).1
    · intro it hit hh
      rw [take_started] at hit ⊢
      rcases List.mem_append.1 hit with hit | hit
      · obtain ⟨j, hs, hj'⟩ := h3 it hit hh
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 hj'
        exact ⟨j, hs, by rw [find_append hy]; rfl⟩
      · obtain ⟨st, hst, -, hh', hs', -, -⟩ := hnew it hit
        rw [hh'] at hh
        obtain ⟨j, hs, hj'⟩ := (start_sound ht (b2 st hst)).1 hh
        obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 hj'
        exact ⟨j, hs' ▸ hs, by rw [find_append hy]; rfl⟩
    · intro it hit
      rw [take_started] at hit
      rcases List.mem_append.1 hit with hit | hit
      · exact h4 it hit
      · obtain ⟨st, hst, -, hh', -, hsl, hk'⟩ := hnew it hit
        rw [hh', hsl, hk']
        exact (start_sound ht (b2 st hst)).2
  · rw [step_refused hj]
    exact hsound

theorem isRight_cases {k : Kind} (h : k.isRight = true) :
    k = .given ∨ k = .lent ∨ k = .release := by
  cases k <;> simp_all [Kind.isRight]

/- The history against `noStartExceedsItsSource`: the guard `f008RedBorrow`
of `Edition2Pairs` (laws 22, 24, 60). D lends her hand of the cap to her agent
9; the lend is taken on `Table.v3`, and what it starts is a lent piece, not a
right. -/
open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
def pieceLendPre : List Act :=
  [addKey 650 4 14, f014Says 671 4 9] ++
    passBase (handTo 660 (.person 4) .cap)

open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
theorem pieceLend_taken :
    (step Table.v3 (runBase .v3 aBase3 pieceLendPre).2
      (runBase .v3 aBase3 pieceLendPre).1.state f008LendHand).2 = .taken := by
  decide

open Machine.Edition2Pairs in
theorem noStartExceedsItsSource_false : ¬ Machine.noStartExceedsItsSource := by
  intro h
  obtain ⟨it, r, q, -, -, -, -, hp, -⟩ := h Table.v3 (by simp) _ _ f008LendHand
    pieceLend_taken _ (List.mem_singleton_self _) rfl
  cases hp

/-- Laws 25, 26, 45. A given right comes from a source that does not hang; a
lent right or a release is a lend, and hangs. -/
theorem noGiveUnderALend : Machine.noGiveUnderALend := by
  intro t ht base s a hj st hst hk it hsrc hf hh
  obtain ⟨-, b2, -⟩ := backed_parts (judge_taken hj).2.1
  by_cases hg : st.kind = .given
  · obtain ⟨-, -, it', r, q, h, h1⟩ := given_start ht hg (b2 st hst)
    have hid : it'.id = it.id := by simpa using h.src.symm.trans hsrc
    have := h.found
    rw [hid, hf] at this
    cases this
    rw [h1] at hh
    cases hh
  · have hl : (t.entry st.kind).lasts = .whileSource := by
      rcases isRight_cases hk with hk' | hk' | hk'
      · exact absurd hk' hg
      · rw [hk']; exact (entry_lent ht).2
      · rcases entry_release ht with ⟨-, e⟩ | e
        · rw [hk']; exact e
        · rw [← hk'] at e
          exact (nobody_start e (by rw [codeStarter_kind ht (.inr (.inr hk'))]) (b2 st hst)).elim
    have := (startBacked_parts (b2 st hst)).1
    rw [hl] at this
    simp only [Bool.and_eq_true] at this
    exact this.1.1

/-- Laws 25, 28. -/
theorem nothingLentEndsItsSource : Machine.nothingLentEndsItsSource := by
  intro t ht base s a hj e he it hf hk
  obtain ⟨-, -, b3⟩ := backed_parts (judge_taken hj).2.1
  have hb := b3 e he
  have byGiver : ∀ g, it.src = some g →
      (find s.started g).any (fun x => x.holder == a.sender.who) = true →
      ∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true := by
    intro g hs hg
    exact ⟨g, by simp [ancestors, hf, hs], hg⟩
  have byLender : (ancestors s.started true (s.started.length + 1) e).any (fun j =>
        a.standsOn.contains j && (find s.started j).any (fun x => x.holder == a.sender.who)) = true →
      ∃ j ∈ ancestors s.started false (s.started.length + 1) e,
        (find s.started j).any (fun x => x.holder == a.sender.who) = true := by
    intro h
    obtain ⟨j, hm, hj⟩ := List.any_eq_true.1 h
    simp only [Bool.and_eq_true] at hj
    exact ⟨j, ancestors_hang_sub hm, hj.2⟩
  have enders : (t.entry it.kind).endedBy = [.holder, .giverById, .oneOwner] ∨
      (t.entry it.kind).endedBy = [.holder, .giverByName, .oneOwner] ∨
      (t.entry it.kind).endedBy = [.holder, .lenderAbove, .oneOwner] ∨
      (t.entry it.kind).endedBy = [] := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl <;> rcases isRight_cases hk with hk | hk | hk <;> rw [hk] <;> decide
  have hce : codeEnders t it a.sender.who = (t.entry it.kind).endedBy := by
    have ht' := ht
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht'
    unfold codeEnders
    rcases ht' with rfl | rfl <;> rcases isRight_cases hk with hk' | hk' | hk' <;> rw [hk'] <;> rfl
  simp only [endBacked, hf, hce] at hb
  rcases enders with hen | hen | hen | hen <;>
    simp only [hen, List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq] at hb
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · cases hs : it.src with
      | none => simp [hs] at hb
      | some g =>
        simp only [hs, Option.any_some, Bool.and_eq_true] at hb
        exact .inr (.inl (byGiver g hs hb.1.2))
    · exact .inr (.inr hb)
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · cases hs : it.src with
      | none => simp [hs] at hb
      | some g =>
        simp only [hs, Option.any_some, Bool.and_eq_true] at hb
        exact .inr (.inl (byGiver g hs hb.1))
    · exact .inr (.inr hb)
  · rcases hb with hb | hb | hb
    · exact .inl (by simp only [Bool.and_eq_true, beq_iff_eq] at hb; exact hb.1)
    · exact .inr (.inl (byLender hb))
    · exact .inr (.inr hb)
  · cases hb

end Machine.Proofs
