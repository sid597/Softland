import Machine.Proofs.Laws.EZBasic

/-!
# Section E of `Machine/Laws.lean`: permissions (laws 24 to 29, 50)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- Law 24. -/
theorem passingARightToAPersonNeedsTheRightToGive :
    Machine.Laws.passingARightToAPersonNeedsTheRightToGive := by
  intro base s a hj st hst hk hp
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  rcases hk with hk | hk
  · obtain ⟨it, q, h1, h2, -, h4, h5, h6, -⟩ := give_src (by rw [hk]; rfl) hb
    exact ⟨it, q, find_mem h2, h1, h4, h5, h6⟩
  · obtain ⟨it, r, q, h1, h2, -, h4, -, h5, -, h6, -⟩ := lend_src (by rw [hk]; rfl) hb
    exact ⟨it, q, find_mem h2, h1, h4, h5, h6 hp⟩

/-- Laws 16, 25. -/
theorem agentsRunsAndReactionsOnlyBorrow : Machine.Laws.agentsRunsAndReactionsOnlyBorrow := by
  intro base s a hj st hst
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  refine ⟨fun hk => ?_, fun hk => ?_⟩
  · rcases hk with hk | hk
    · exact (give_src (by rw [hk]; rfl) hb).choose_spec.choose_spec.2.2.2.2.2.2
    · obtain ⟨os, seat, -, -, -, h⟩ := ownerAct_start (by rw [hk]; rfl) hb
      rw [h]; rfl
  · have e1 : (Table.v3.entry st.kind).startedBy = .lend := by
      rcases hk with hk | hk <;> rw [hk] <;> rfl
    have e2 : (Table.v3.entry st.kind).lasts = .whileSource := by
      rcases hk with hk | hk <;> rw [hk] <;> rfl
    obtain ⟨h1, -, it, r, q, h⟩ := lend_start e1 e2 hb
    exact ⟨h1, by rw [h.src]; rfl⟩

/-- Law 28. -/
theorem anOwnerHoldsEveryPartOfHerLane : Machine.Laws.anOwnerHoldsEveryPartOfHerLane := by
  intro l o p n hw ho hk hh hs
  have hne := ownership_not_ended hw ho hk hs
  refine ⟨by simp [rightOn, hk], ?_, ?_⟩
  · exact List.any_eq_true.2 ⟨o, ho, by simp [hh, rightOn, hk, hs]⟩
  · intro it hit hik
    unfold Line.rightsSeenBy
    refine List.mem_filter.2 ⟨hit, ?_⟩
    have hown : l.state.started.any (fun it => it.kind == .ownership && it.holder == .person p &&
        !l.state.ended.contains it.id) = true :=
      List.any_eq_true.2 ⟨o, ho, by simp [hk, hh, hne]⟩
    simp only [hown, Bool.true_or, Bool.and_true]
    rcases hik with h | h | h <;> simp [h]

/-- Law 28. -/
theorem aPermissionIsEndedByOneOfFour : Machine.Laws.aPermissionIsEndedByOneOfFour := by
  intro base s a e it hj he hf hk
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  have hstd := (live_parts hl).2.2.2.1
  have heb := (backed_parts hb).2.2 e he
  unfold endBacked at heb
  rw [hf] at heb
  simp only at heb
  rcases isRight_cases hk with hk | hk | hk
  · have hen : (Table.v3.entry it.kind).endedBy = [.holder, .giverById, .oneOwner] := by
      rw [hk]; rfl
    rw [hen] at heb
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq, or_assoc] at heb
    rcases heb with h | h | h
    · exact .inl h
    · right; left
      obtain ⟨g, hg, h2⟩ := (Option.any_eq_true _ _).1 h
      simp only [Bool.and_eq_true] at h2
      obtain ⟨x, hx, h3⟩ := (Option.any_eq_true _ _).1 h2.1
      exact ⟨hk, g, x, hg, hx, by simpa using h3, h2.2⟩
    · exact .inr (.inr (.inr (ownsLive_of_ownsNow hstd h)))
  all_goals
    have hen : (Table.v3.entry it.kind).endedBy = [.holder, .lenderAbove, .oneOwner] := by
      rw [hk]; rfl
    rw [hen] at heb
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true, beq_iff_eq, or_assoc] at heb
    rcases heb with h | h | h
    · exact .inl h
    · right; right; left
      obtain ⟨j, hj, h2⟩ := List.any_eq_true.1 h
      obtain ⟨x, hx, h3⟩ := (Option.any_eq_true _ _).1 h2
      exact ⟨j, hj, x, hx, by simpa using h3⟩
    · exact .inr (.inr (.inr (ownsLive_of_ownsNow hstd h)))

/-- Law 28. -/
theorem whoMayEndAPermissionMaySeeIt : Machine.Laws.whoMayEndAPermissionMaySeeIt := by
  intro base l a e it hw hj he hf hk
  have hid := find_id hf
  subst hid
  have hit := find_mem hf
  obtain ⟨hd, -, hsh⟩ := wellMade_parts hw
  have hkk : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    rcases isRight_cases hk with h | h | h <;> simp [h]
  unfold Line.rightsSeenBy
  refine List.mem_filter.2 ⟨hit, ?_⟩
  rw [hkk, Bool.true_and]
  rcases aPermissionIsEndedByOneOfFour base l.state a it.id it hj he hf hk with
    h | ⟨hg, g, x, h1, h2, h3, h4⟩ | ⟨j, hj', x, h1, h2⟩ | ⟨o, ho, hok, hoh, -, hos⟩
  · simp only [h, beq_self_eq_true, Bool.or_true, Bool.true_or]
  · have hh : it.hangs = false := by
      have e : (Table.v3.entry it.kind).lasts = .once := by rw [hg]; rfl
      exact (shaped_once (hsh it hit) e).2
    have : (!it.hangs && it.src.any (fun g =>
        (find l.state.started g).any (fun x => x.holder == a.sender.who) &&
          stands l.state.started l.state.ended g)) = true := by
      simp [hh, h1, h2, h3, h4]
    simp only [this, Bool.or_true, Bool.true_or]
  · have : (ancestors l.state.started true (l.state.started.length + 1) it.id).any (fun j =>
        (find l.state.started j).any (fun x => x.holder == a.sender.who)) = true :=
      List.any_eq_true.2 ⟨j, hj', by simp [h1, h2]⟩
    simp only [this, Bool.or_true, Bool.true_or]
  · have hne := ownership_not_ended hw ho hok hos
    have : l.state.started.any (fun it => it.kind == .ownership && it.holder == a.sender.who &&
        !l.state.ended.contains it.id) = true :=
      List.any_eq_true.2 ⟨o, ho, by simp [hok, hoh, hne]⟩
    simp only [this, Bool.or_true, Bool.true_or]

/-- Law 28. -/
theorem aPermissionIsSeenByTheSameFour : Machine.Laws.aPermissionIsSeenByTheSameFour := by
  intro l who it
  unfold Line.rightsSeenBy
  simp only [List.mem_filter, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, List.any_eq_true,
    Bool.not_eq_true', Option.any_eq_true, List.contains_iff_mem, decide_eq_true_eq]
  constructor
  · rintro ⟨hit, hk, h⟩
    refine ⟨hit, by simpa [or_assoc] using hk, ?_⟩
    rcases h with ((⟨o, ho, ⟨hok, hoh⟩, hon⟩ | h) | ⟨hh, g, hg, ⟨x, hx, hxh⟩, hgs⟩) | ⟨j, hj, x, hx, hxh⟩
    · exact .inr (.inr (.inr ⟨o, ho, hok, hoh, by simpa using hon⟩))
    · exact .inl h
    · exact .inr (.inl ⟨hh, g, x, hg, hx, by simpa using hxh, hgs⟩)
    · exact .inr (.inr (.inl ⟨j, hj, x, hx, by simpa using hxh⟩))
  · rintro ⟨hit, hk, h⟩
    refine ⟨hit, by simpa [or_assoc] using hk, ?_⟩
    rcases h with h | ⟨hh, g, x, hg, hx, hxh, hgs⟩ | ⟨j, hj, x, hx, hxh⟩ | ⟨o, ho, hok, hoh, hon⟩
    · exact .inl (.inl (.inr h))
    · exact .inl (.inr ⟨hh, g, hg, ⟨x, hx, by simpa using hxh⟩, hgs⟩)
    · exact .inr ⟨j, hj, x, hx, by simpa using hxh⟩
    · exact .inl (.inl (.inl ⟨o, ho, ⟨hok, hoh⟩, by simpa using hon⟩))

/-- Law 28. -/
theorem anOwnershipIsEndedOnlyByAnOwnerAct : Machine.Laws.anOwnershipIsEndedOnlyByAnOwnerAct := by
  intro base s a e it hj he hf hk
  have heb := (backed_parts (judge_taken hj).2.1).2.2 e he
  unfold endBacked at heb
  rw [hf] at heb
  simp only at heb
  have hen : (Table.v3.entry it.kind).endedBy = [.ownerAct] := by rw [hk]; rfl
  rw [hen] at heb
  simp only [List.any_cons, List.any_nil, Bool.or_false] at heb
  obtain ⟨os, hos, h⟩ := (Option.any_eq_true _ _).1 heb
  refine ⟨os, hos, fun seat hseat hid => ?_⟩
  simp only [Bool.not_eq_true', List.any_eq_false, beq_iff_eq] at h
  exact h seat hseat hid

/-- Law 29. -/
theorem aPermissionIsOnOnePartAndGivesWhatItSays :
    Machine.Laws.aPermissionIsOnOnePartAndGivesWhatItSays := by
  intro it pl q hk
  cases pl with
  | part p =>
    have hk' : (it.kind == .ownership) = false := by simpa using hk
    unfold rightOn
    simp only [hk', Bool.false_eq_true, ite_false]
    by_cases hg : it.kind = .given ∨ it.kind = .lent
    · have hg' : (it.kind == .given || it.kind == .lent) = true := by
        rcases hg with h | h <;> simp [h]
      simp only [hg', ite_true, hg, true_and]
      cases hp : it.payload with
      | names c u => simp
      | body b =>
        cases b with
        | right r =>
          by_cases hr : r.part = p
          · simp only [hr, beq_self_eq_true, ite_true, Option.some.injEq, Payload.body.injEq,
              Body.right.injEq]
            constructor
            · rintro rfl; exact ⟨rfl, by rw [hr]⟩
            · rintro ⟨rfl, -⟩; rfl
          · have : (r.part == p) = false := by simpa using hr
            simp only [this, Bool.false_eq_true, ite_false, reduceCtorEq, false_iff, not_and,
              Payload.body.injEq, Body.right.injEq]
            rintro rfl h
            exact hr (Place.part.inj h).symm
        | _ => simp
    · have hg' : (it.kind == .given || it.kind == .lent) = false := by
        simp only [not_or] at hg; simp [hg.1, hg.2]
      simp only [hg', Bool.false_eq_true, ite_false, reduceCtorEq, false_iff, not_and]
      intro h; exact absurd h hg
  | _ => simp [rightOn]

/-- Laws 25, 29, 35. -/
theorem whoMaySee : Machine.Laws.whoMaySee := by
  intro s who pl
  unfold maySee
  simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Option.any_eq_true]
  constructor
  · rintro ⟨it, hit, ⟨hh, q, hq, hs⟩, hst⟩
    exact ⟨it, hit, hh, hst, q, hq, hs⟩
  · rintro ⟨it, hit, hh, hst, q, hq, hs⟩
    exact ⟨it, hit, ⟨hh, q, hq, hs⟩, hst⟩

/-- Law 29. -/
theorem aWriteNeedsTheRightToWrite : Machine.Laws.aWriteNeedsTheRightToWrite := by
  intro base s a hj st hst hk
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  have hstd := (live_parts hl).2.2.2.1
  obtain ⟨it, q, h1, h2, h3, h4, h5, h6⟩ :=
    write_src (by rw [hk]; rfl) ((backed_parts hb).2.1 st hst)
  exact ⟨it, q, find_mem h2, h1, h3, h4, hstd _ h3, h5, h6⟩

/-- Laws 50, 52. -/
theorem onlyAnOwnerSetsARuleALimitOrASetting :
    Machine.Laws.onlyAnOwnerSetsARuleALimitOrASetting := by
  intro base s a hj st hst hk
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  have hstd := (live_parts hl).2.2.2.1
  have e1 : (Table.v3.entry st.kind).startedBy = .oneOwner := by
    rcases hk with hk | hk | hk <;> rw [hk] <;> rfl
  exact ownsLive_of_ownsNow hstd (oneOwner_start e1 ((backed_parts hb).2.1 st hst))

end Machine.Proofs.Laws
