import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.E_Permissions
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# E_Permissions, run 4, stage 3, tier 1 (sonnet)

Proofs of the statements of `Machine/Laws/E_Permissions.lean` of the frozen
core. Through the contract (`Machine/Contract.lean`): `judge_taken_live`,
`judge_taken_backed`, `Backed_starts`, `Backed_ends`, `startBacked_iff`,
`endBacked_iff`, `Line.answer_taken`, `Line.step_state`, `mem_take_started`;
the invariants of a reached state through `Reached.reached_of_step`.

Proved (11 of 14): passingARightToAPersonNeedsTheRightToGive,
agentsRunsAndReactionsOnlyBorrow, anOwnerHoldsEveryPartOfHerLane,
aPermissionIsEndedByOneOfFour, eachOfTheFourCanEndAPermission,
whoMayEndAPermissionMaySeeIt, aPermissionIsSeenByTheSameFour,
anOwnershipIsEndedOnlyByAnOwnerAct, aPermissionKeepsWhoGaveItAndWhatFrom,
aWriteNeedsTheRightToWrite, onlyAnOwnerSetsARuleALimitOrASetting.
Not closed (left out, no `sorry`): aPermissionIsOnOnePartAndGivesWhatItSays,
aNarrowingKeepsTheIdAndCapsWhatWasLent, whoMaySee.

Mended in place after neon (stage 4), for the three statements whose text
changed: aWriteNeedsTheRightToWrite (the draft's id is one the lane has not
started: `draftNamed`'s `isNone`), aPermissionKeepsWhoGaveItAndWhatFrom (a
release and a hand as well: `hangs_of_taken_lasts`), and
eachOfTheFourCanEndAPermission (each of the four sees it: `four_see`, one line
of `seesItem` each; an ownership that stands is not ended,
`ownership_not_ended`).
-/

namespace Machine.Proofs.Ed3.E_Permissions

open Machine Machine.Contract Machine.Laws

theorem find_mem {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it ∈ l :=
  List.mem_of_find?_eq_some h

theorem find_id {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it.id = e := by
  have := List.find?_some h
  simpa using this

theorem stood_idsOf (t : Table) (a : Act) (started : List Item) :
    stood (t.idsOf a) started = stood a started := by
  simp [stood, idsOf_standsOn, idsOf_sender]

theorem mem_stood {a : Act} {started : List Item} {it : Item} (h : it ∈ stood a started) :
    it ∈ started ∧ find started it.id = some it ∧ it.id ∈ a.standsOn ∧
      it.holder = a.sender.who := by
  unfold stood at h
  rw [List.mem_filter, List.mem_filterMap] at h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := h
  have := find_id hf
  subst this
  exact ⟨find_mem hf, hf, hi, by simpa using hh⟩

theorem madeStarts_mem (x : ActId) : ∀ (l : List Start) (i : Nat) (st : Start), st ∈ l →
    ∃ j, ({ st with id := ⟨x, j⟩ } : Start) ∈ madeStarts x i l := by
  intro l
  induction l with
  | nil => intro i st h; cases h
  | cons s rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨i, by simp [madeStarts]⟩
    · obtain ⟨j, hj⟩ := ih (i + 1) st h
      exact ⟨j, by simp [madeStarts, hj]⟩

theorem v5_starts (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem taken_start {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {st : Start} (hst : st ∈ a.starts) :
    ∃ j, startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) { st with id := ⟨a.id, j⟩ } (outsideOf Table.v5 b s a)
      (rootsOf Table.v5 b s a) = true := by
  obtain ⟨j, hj⟩ := madeStarts_mem a.id a.starts 0 st hst
  exact ⟨j, Backed_starts (judge_taken_backed h) _ (by rw [v5_starts]; exact hj)⟩

theorem stands_of_taken {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {i : Id} (hi : i ∈ a.standsOn) {it : Item}
    (hf : find s.started i = some it) : stands s.started s.ended i = true := by
  have := (liveWith_iff.mp (judge_taken_live h)).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi)
  rcases this with h1 | h1
  · simp [hf] at h1
  · simp only [Bool.and_eq_true] at h1; exact h1.1.1

theorem cs_given : codeStarter Table.v5 .given (Table.v5.entry .given).startedBy = .give := by decide
theorem cs_lent : codeStarter Table.v5 .lent (Table.v5.entry .lent).startedBy = .lend := by decide

theorem src_find {src : Option Id} {L : List Item} {it : Item}
    (h : (src.bind fun i => List.find? (fun it => it.id == i) L) = some it) :
    src = some it.id ∧ it ∈ L := by
  cases src with
  | none => simp at h
  | some i =>
    simp only [Option.bind_some] at h
    have h1 := List.find?_some h
    have h2 := List.mem_of_find?_eq_some h
    simp only [beq_iff_eq] at h1
    subst h1
    exact ⟨rfl, h2⟩

theorem give_extract {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (hk : st.kind = .given ∨ st.kind = .lent) (hp : st.holder.isPerson = true)
    (h : starterOk Table.v5 a started sent ended now si st outside roots = true) :
    ∃ it q, it ∈ stood a started ∧ st.src = some it.id ∧
      rightNow started it a.place = some q ∧ q.give = true := by
  obtain ⟨p, hp'⟩ : ∃ p, st.holder = .person p := by
    cases hh : st.holder <;> simp_all [Party.isPerson]
  unfold starterOk at h
  rcases hk with hk | hk <;> rw [hk] at h
  · simp only [cs_given, hp'] at h
    split at h
    · rename_i r it s _ hpl hit hs
      obtain ⟨h1, h2⟩ := src_find hit
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      refine ⟨it, s, h2, h1, hs, ?_⟩
      simp only [Bool.and_eq_true] at h
      exact h.1.1.1.2
    · simp at h
  · simp only [cs_lent, hp'] at h
    split at h
    · rename_i r it s hpl hit hs
      obtain ⟨h1, h2⟩ := src_find hit
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      refine ⟨it, s, h2, h1, hs, ?_⟩
      simp only [Bool.and_eq_true] at h
      have h3 := h.1.2
      exact h3.1
    all_goals (simp at h)


/-! ## Statement 1 -/

theorem passingARightToAPersonNeedsTheRightToGive :
    Machine.Laws.passingARightToAPersonNeedsTheRightToGive := by
  intro b l a _ hj st hst hk hp
  obtain ⟨j, hsb⟩ := taken_start hj hst
  obtain ⟨it, q, hmem, hsrc, hrn, hq⟩ :=
    give_extract (st := { st with id := ⟨a.id, j⟩ }) hk hp (startBacked_starterOk hsb)
  rw [stood_idsOf] at hmem
  obtain ⟨him, hfind, hon, hh⟩ := mem_stood hmem
  rw [idsOf_place] at hrn
  exact ⟨it, q, him, hsrc, hon, hh, stands_of_taken hj hon hfind, hrn, hq⟩

/-! ## Tools for the rest -/

theorem cs_ownership : codeStarter Table.v5 .ownership (Table.v5.entry .ownership).startedBy = .ownerAct := by decide
theorem cs_rule : codeStarter Table.v5 .rule (Table.v5.entry .rule).startedBy = .oneOwner := by decide
theorem cs_limit : codeStarter Table.v5 .limit (Table.v5.entry .limit).startedBy = .oneOwner := by decide
theorem cs_setting : codeStarter Table.v5 .setting (Table.v5.entry .setting).startedBy = .oneOwner := by decide
theorem cs_row : codeStarter Table.v5 .row (Table.v5.entry .row).startedBy = .write := by decide

theorem given_person {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (hk : st.kind = .given)
    (h : starterOk Table.v5 a started sent ended now si st outside roots = true) :
    st.holder.isPerson = true := by
  unfold starterOk at h
  rw [hk] at h
  simp only [cs_given] at h
  split at h
  · obtain ⟨n, hn⟩ : ∃ n, st.holder = .person n := ⟨_, ‹st.holder = _›⟩
    rw [hn]; rfl
  · simp at h

theorem ownership_person {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    (hk : st.kind = .ownership)
    (h : starterOk Table.v5 a started sent ended now si st outside roots = true) :
    st.holder.isPerson = true := by
  unfold starterOk at h
  rw [hk] at h
  simp only [cs_ownership] at h
  simp only [Option.any_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨os, -, seat, -, -, hh⟩ := h
  rw [hh]; rfl

theorem ownsNow_live {b : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 b s a = .taken) (h : ownsNow (Table.v5.idsOf a) s.started = true) :
    ownsLive s a := by
  unfold ownsNow at h
  rw [stood_idsOf, List.any_eq_true] at h
  obtain ⟨o, ho, hk⟩ := h
  obtain ⟨him, hfind, hon, hh⟩ := mem_stood ho
  exact ⟨o, him, by simpa using hk, hh, hon, stands_of_taken hj hon hfind⟩

theorem findSome_made (x : ActId) (f : Start → Option OwnerState)
    (hf : ∀ st i, f { st with id := i } = f st) :
    ∀ (l : List Start) (i : Nat), (madeStarts x i l).findSome? f = l.findSome? f := by
  intro l
  induction l with
  | nil => intro i; rfl
  | cons st rest ih =>
    intro i
    simp only [madeStarts, List.findSome?_cons, hf, ih]

theorem startsState_v5 (a : Act) : startsState (Table.v5.idsOf a) = startsState a := by
  unfold startsState
  rw [v5_starts]
  exact findSome_made a.id _ (fun st i => rfl) a.starts 0

theorem hangs_of_taken {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {st : Start} (hst : st ∈ a.starts) :
    (st.kind = .given → st.hangs = false) ∧ (st.kind = .lent → st.hangs = true) := by
  obtain ⟨j, hsb⟩ := taken_start h hst
  have hs := shapeOk_iff.mp (startBacked_shapeOk hsb)
  constructor
  · intro hk
    have hl : (Table.v5.entry st.kind).lasts = .once := by rw [hk]; decide
    rcases hs with h1 | h1 | h1
    · simp [hl] at h1
    · simp [hl] at h1
    · exact h1.2.2.1
  · intro hk
    have hl : (Table.v5.entry st.kind).lasts = .whileSource := by rw [hk]; decide
    rcases hs with h1 | h1 | h1
    · exact h1.2.1
    · simp [hl] at h1
    · simp [hl] at h1

/-- `hangs_of_taken` by what the kind lasts, for every kind (run 4, after
neon: a release and a hand as well as a give and a lend). -/
theorem hangs_of_taken_lasts {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {st : Start} (hst : st ∈ a.starts) :
    ((Table.v5.entry st.kind).lasts = .once → st.hangs = false) ∧
      ((Table.v5.entry st.kind).lasts = .whileSource → st.hangs = true) := by
  obtain ⟨j, hsb⟩ := taken_start h hst
  have hs := shapeOk_iff.mp (startBacked_shapeOk hsb)
  constructor
  · intro hl
    rcases hs with h1 | h1 | h1
    · simp [hl] at h1
    · simp [hl] at h1
    · exact h1.2.2.1
  · intro hl
    rcases hs with h1 | h1 | h1
    · exact h1.2.1
    · simp [hl] at h1
    · simp [hl] at h1

/-! ## Statement 2 -/

theorem agentsRunsAndReactionsOnlyBorrow : Machine.Laws.agentsRunsAndReactionsOnlyBorrow := by
  intro b l a _ hj st hst
  obtain ⟨j, hsb⟩ := taken_start hj hst
  constructor
  · intro hk
    rcases hk with hk | hk | hk | hk
    · exact given_person (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
    · exact ownership_person (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
    · have h := startBacked_payloadOk hsb
      unfold payloadOk at h
      simp only [hk] at h
      first | exact h | (split at h <;> simp_all [Party.isPerson])
    · have h := startBacked_payloadOk hsb
      unfold payloadOk at h
      simp only [hk] at h
      first | exact h | (split at h <;> simp_all [Party.isPerson])
  · intro hk
    have hs := shapeOk_iff.mp (startBacked_shapeOk hsb)
    have hl : (Table.v5.entry st.kind).lasts = .whileSource := by
      rcases hk with hk | hk <;> rw [hk] <;> decide
    rcases hs with h1 | h1 | h1
    · exact ⟨h1.2.1, h1.2.2.1⟩
    · simp [hl] at h1
    · simp [hl] at h1

/-! ## Ends -/

theorem codeEnders_ownership {it : Item} {who : Party} (hk : it.kind = .ownership) :
    codeEnders Table.v5 it who = [.ownerAct] := by
  unfold codeEnders
  rw [hk]
  have h : Table.v5.tInCode = true := by decide
  have hp : isPiece Table.v5 .ownership = false := by decide
  simp [h, hp]
  try decide

theorem codeEnders_given {it : Item} {who : Party} (hk : it.kind = .given) :
    codeEnders Table.v5 it who = [.holder, .giverById, .oneOwner] := by
  unfold codeEnders
  rw [hk]
  have h : Table.v5.tInCode = true := by decide
  have hp : isPiece Table.v5 .given = false := by decide
  simp [h, hp]
  try decide

theorem codeEnders_lent {it : Item} {who : Party} (hk : it.kind = .lent ∨ it.kind = .release) :
    codeEnders Table.v5 it who = [.holder, .lenderAbove, .oneOwner] := by
  unfold codeEnders
  have h : Table.v5.tInCode = true := by decide
  have hp1 : isPiece Table.v5 .lent = false := by decide
  have hp2 : isPiece Table.v5 .release = false := by decide
  rcases hk with hk | hk <;> rw [hk] <;> simp [h, hp1, hp2] <;> try decide

theorem end_of_taken {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {e : Id} (he : e ∈ a.ends) {it : Item}
    (hf : find s.started e = some it) :
    ∃ en ∈ codeEnders Table.v5 it a.sender.who,
      enderOk Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a) e it en
        = true := by
  have hb := Backed_ends (judge_taken_backed h) e (by rw [idsOf_ends]; exact he)
  obtain ⟨it', hf', en, hen, hok⟩ := endBacked_iff.mp hb
  rw [hf] at hf'
  cases hf'
  exact ⟨en, by rw [idsOf_sender] at hen; exact hen, hok⟩

/-! ## Statement 3 -/

theorem anOwnershipIsEndedOnlyByAnOwnerAct : Machine.Laws.anOwnershipIsEndedOnlyByAnOwnerAct := by
  intro b l a e it _ hj he hf hk
  obtain ⟨en, hen, hok⟩ := end_of_taken hj he hf
  rw [codeEnders_ownership hk] at hen
  simp only [List.mem_singleton] at hen
  subst hen
  simp only [enderOk, startsState_v5, Option.any_eq_true, Bool.not_eq_true', List.any_eq_false,
    Bool.not_eq_true] at hok
  obtain ⟨os, hos, hall⟩ := hok
  refine ⟨os, hos, fun seat hseat => ?_⟩
  have := hall seat hseat
  intro heq
  simp [heq] at this

/-! ## Statement 6 -/

theorem onlyAnOwnerSetsARuleALimitOrASetting :
    Machine.Laws.onlyAnOwnerSetsARuleALimitOrASetting := by
  refine ⟨⟨by decide, by decide, by decide⟩, ?_⟩
  intro b l a _ hj st hst hk
  obtain ⟨j, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .oneOwner := by
    rcases hk with hk | hk | hk <;> rw [hk]
    · exact cs_rule
    · exact cs_limit
    · exact cs_setting
  have hc' : codeStarter Table.v5 ({ st with id := ⟨a.id, j⟩ } : Start).kind
      (Table.v5.entry ({ st with id := ⟨a.id, j⟩ } : Start).kind).startedBy = .oneOwner := hc
  rw [starterOk_oneOwner hc'] at hso
  exact ownsNow_live hj hso

/-! ## Statement 4 -/

theorem aPermissionIsEndedByOneOfFour : Machine.Laws.aPermissionIsEndedByOneOfFour := by
  intro b l a e it _ hj he hf hr
  obtain ⟨en, hen, hok⟩ := end_of_taken hj he hf
  have hit := find_mem hf
  have hkr : it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release := by
    cases h : it.kind <;> simp_all [Kind.isRight]
  rcases hkr with hk | hk | hk
  · rw [codeEnders_given hk] at hen
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hen
    rcases hen with rfl | rfl | rfl
    · left; simpa [enderOk, idsOf_sender, hk] using hok
    · right; left
      refine ⟨hk, ?_⟩
      simp only [enderOk, Option.any_eq_true, Bool.and_eq_true, List.contains_iff_mem,
        beq_iff_eq, decide_eq_true_eq] at hok
      obtain ⟨g, hsrc, ⟨hgs, x, hfx, hxh⟩, hst⟩ := hok
      rw [idsOf_standsOn] at hgs
      exact ⟨g, x, hsrc, hgs, hfx, hxh, hst⟩
    · right; right; right
      exact ownsNow_live hj (by simpa [enderOk] using hok)
  · rw [codeEnders_lent (Or.inl hk)] at hen
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hen
    rcases hen with rfl | rfl | rfl
    · left; simpa [enderOk, idsOf_sender, hk] using hok
    · right; right; left
      simp only [enderOk, List.any_eq_true, Bool.and_eq_true, List.contains_iff_mem,
        Option.any_eq_true, beq_iff_eq] at hok
      obtain ⟨jj, hjj, hjs, x, hfx, hxh⟩ := hok
      rw [idsOf_standsOn] at hjs
      exact ⟨jj, hjj, hjs, stands_of_taken hj hjs hfx, x, hfx, hxh⟩
    · right; right; right
      exact ownsNow_live hj (by simpa [enderOk] using hok)
  · rw [codeEnders_lent (Or.inr hk)] at hen
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hen
    rcases hen with rfl | rfl | rfl
    · left; simpa [enderOk, idsOf_sender, hk] using hok
    · right; right; left
      simp only [enderOk, List.any_eq_true, Bool.and_eq_true, List.contains_iff_mem,
        Option.any_eq_true, beq_iff_eq] at hok
      obtain ⟨jj, hjj, hjs, x, hfx, hxh⟩ := hok
      rw [idsOf_standsOn] at hjs
      exact ⟨jj, hjj, hjs, stands_of_taken hj hjs hfx, x, hfx, hxh⟩
    · right; right; right
      exact ownsNow_live hj (by simpa [enderOk] using hok)

/-! ## Statement 5 -/

theorem whoMayEndAPermissionMaySeeIt : Machine.Laws.whoMayEndAPermissionMaySeeIt := by
  intro b l a e it _ hj he hf hr
  have hhid : Table.v5.hiddenIsMissing = true := by decide
  have hall := (refusedLive_eq_false_iff.mp (judge_taken_iff.mp hj).1).2.2.2 hhid e he
  rw [hf] at hall
  simp only [Option.all_some] at hall
  have hk : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    cases h : it.kind <;> simp_all [Kind.isRight]
  unfold Line.rightsSeenBy
  rw [List.mem_filter]
  refine ⟨find_mem hf, ?_⟩
  simp only [seesItem, ite_eq_left hk] at hall
  simp only [hk, Bool.true_and]
  simp only [Bool.or_eq_true] at hall ⊢
  rcases hall with (h | h) | h | h
  · exact Or.inl (Or.inl (Or.inl h))
  · exact Or.inl (Or.inl (Or.inr h))
  · exact Or.inl (Or.inr h)
  · exact Or.inr h

/-! ## Statement 9 -/

theorem aPermissionIsSeenByTheSameFour : Machine.Laws.aPermissionIsSeenByTheSameFour := by
  intro b l who it _
  simp only [Line.rightsSeenBy, List.mem_filter, Bool.and_eq_true, Bool.or_eq_true,
    List.any_eq_true, Option.any_eq_true, beq_iff_eq, Bool.not_eq_true', bne_iff_ne,
    ne_eq, List.contains_iff_mem, decide_eq_true_eq]
  constructor
  · rintro ⟨hm, hk, hh⟩
    refine ⟨hm, ?_, ?_⟩
    · rcases hk with (h | h) | h
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
      · exact Or.inr (Or.inr h)
    · rcases hh with (((⟨x, hx, ⟨h1, h2⟩, h3⟩ | h) | ⟨h1, g, hg, ⟨x, hfx, hxh⟩, hst⟩) |
        ⟨j, hj, ⟨x, hfx, hxh⟩, hst⟩)
      · exact Or.inr (Or.inr (Or.inr ⟨x, hx, h1, h2, by simpa using h3⟩))
      · exact Or.inl h
      · exact Or.inr (Or.inl ⟨h1, g, x, hg, hfx, hxh, hst⟩)
      · exact Or.inr (Or.inr (Or.inl ⟨j, hj, hst, x, hfx, hxh⟩))
  · rintro ⟨hm, hk, hh⟩
    refine ⟨hm, ?_, ?_⟩
    · rcases hk with h | h | h
      · exact Or.inl (Or.inl h)
      · exact Or.inl (Or.inr h)
      · exact Or.inr h
    · rcases hh with h | ⟨h1, g, x, hg, hfx, hxh, hst⟩ | ⟨j, hj, hst, x, hfx, hxh⟩ |
        ⟨o, ho, h1, h2, h3⟩
      · exact Or.inl (Or.inl (Or.inr h))
      · exact Or.inl (Or.inr ⟨h1, g, hg, ⟨x, hfx, hxh⟩, hst⟩)
      · exact Or.inr ⟨j, hj, ⟨x, hfx, hxh⟩, hst⟩
      · exact Or.inl (Or.inl (Or.inl ⟨o, ho, ⟨h1, h2⟩, by simpa using h3⟩))

/-! ## Statement 7 -/

theorem outside_sub (b : BaseRecord) (s : State) (a : Act) {i : Id}
    (h : i ∈ outsideOf Table.v5 b s a) :
    i ∈ draftStanding (b.at (judgingPoint Table.v5 s a).base) s a := by
  unfold outsideOf rootsOf at h
  split at h
  · unfold polOf nowOf at h
    rw [judgingPoint_idsOf] at h
    have : draftPairs (b.at (judgingPoint Table.v5 s a).base) s (Table.v5.idsOf a) =
        draftPairs (b.at (judgingPoint Table.v5 s a).base) s a := by
      simp [draftPairs, idsOf_sender]
    rw [this] at h
    exact h
  · simp at h

theorem aWriteNeedsTheRightToWrite : Machine.Laws.aWriteNeedsTheRightToWrite := by
  intro b l a _ hj st hst hk
  obtain ⟨j, hsb⟩ := taken_start hj hst
  have hc : codeStarter Table.v5 ({ st with id := ⟨a.id, j⟩ } : Start).kind
      (Table.v5.entry ({ st with id := ⟨a.id, j⟩ } : Start).kind).startedBy = .write := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .write
    rw [hk]; exact cs_row
  obtain ⟨hw, -⟩ := (starterOk_write hc).mp (startBacked_starterOk hsb)
  simp only [Bool.or_eq_true, Option.any_eq_true, Bool.and_eq_true] at hw
  rcases hw with ⟨q, hq, hwq, hreach⟩ | ⟨i, hsrc, hcont⟩
  · left
    obtain ⟨it, hit, hrn⟩ := Option.bind_eq_some_iff.mp hq
    obtain ⟨h1, h2⟩ := src_find hit
    rw [stood_idsOf] at h2
    obtain ⟨him, hfind, hon, hh⟩ := mem_stood h2
    rw [idsOf_place] at hrn
    exact ⟨it, q, him, h1, hon, hh, stands_of_taken hj hon hfind, hrn, hwq, hreach⟩
  · right
    simp only [draftNamed, List.contains_iff_mem, List.mem_filter, Bool.and_eq_true] at hcont
    refine ⟨i, hsrc, ?_, Option.isNone_iff_eq_none.mp hcont.2.2, outside_sub b l.state a hcont.1⟩
    have := hcont.2.1
    rw [idsOf_standsOn] at this
    exact this

/-! ## Statement 12 -/

theorem madeStarts_getElem (x : ActId) : ∀ (l : List Start) (i k : Nat),
    (madeStarts x i l)[k]? = (l[k]?).map (fun st => { st with id := ⟨x, i + k⟩ }) := by
  intro l
  induction l with
  | nil => intro i k; simp [madeStarts]
  | cons st rest ih =>
    intro i k
    cases k with
    | zero => simp [madeStarts]
    | succ k =>
      have h : i + 1 + k = i + (k + 1) := by omega
      simp [madeStarts, ih, h]

theorem aPermissionKeepsWhoGaveItAndWhatFrom :
    Machine.Laws.aPermissionKeepsWhoGaveItAndWhatFrom := by
  intro b l a _ hans k st hk hkind
  have hj := Line.answer_taken hans
  have hlive := judge_taken_live hj
  have hst : st ∈ a.starts := List.mem_of_getElem? hk
  have hk' : (Table.v5.idsOf a).starts[k]? = some { st with id := itemId a.id k } := by
    rw [v5_starts, madeStarts_getElem]
    simp [hk, itemId]
  have hmem' : ({ st with id := itemId a.id k } : Start) ∈ (Table.v5.idsOf a).starts :=
    List.mem_of_getElem? hk'
  have hnew := liveWith_starts_new hlive _ hmem'
  have hhang := hangs_of_taken_lasts hj hst
  have hstep : (l.step Table.v5 b a).state = l.state.take (Table.v5.idsOf a)
      (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) := by
    unfold Line.step
    rw [hans]
    simp
  refine ⟨?_, ?_⟩
  · intro x hx heq
    have hc : (l.state.started.map (·.id)).contains (itemId a.id k) = true :=
      List.contains_iff_mem.2 (List.mem_map.2 ⟨x, hx, heq⟩)
    have : (l.state.started.map (·.id)).contains
        (({ st with id := itemId a.id k } : Start).id) = true := hc
    rw [this] at hnew
    cases hnew
  · rw [hstep, take_started]
    have hperm : isPermission st.kind = true := by
      rcases hkind with h | h | h | h <;> rw [h] <;> decide
    refine ⟨_, List.mem_append_right _ (List.mem_map_of_mem hmem'), rfl, rfl, ?_, ?_, ?_⟩
    · simp [hperm, idsOf_sender]
    · intro hg
      have hh := hhang.1 (by rcases hg with h | h <;> rw [h] <;> decide)
      simp [hperm, hh]
    · intro hl
      have hh := hhang.2 (by rcases hl with h | h <;> rw [h] <;> decide)
      simp [hperm, hh]

/-! ## Statement 8: the ids of a reached state differ -/

theorem distinct_iff : ∀ (l : List Id), distinct l = true ↔ l.Nodup := by
  intro l
  induction l with
  | nil => simp [distinct]
  | cons x xs ih => simp [distinct, List.nodup_cons, ih]

theorem find_of_distinct : ∀ (l : List Item), distinct (l.map (·.id)) = true →
    ∀ it ∈ l, find l it.id = some it := by
  intro l
  induction l with
  | nil => intro _ it h; cases h
  | cons x xs ih =>
    intro hd it hit
    have hnd := (distinct_iff _).1 hd
    rw [List.map_cons, List.nodup_cons] at hnd
    unfold find
    rw [List.find?_cons]
    cases hb : (x.id == it.id) with
    | true =>
      simp only [beq_iff_eq] at hb
      rcases List.mem_cons.1 hit with rfl | hit'
      · rfl
      · exact absurd (hb ▸ List.mem_map_of_mem hit') hnd.1
    | false =>
      rcases List.mem_cons.1 hit with rfl | hit'
      · simp at hb
      · exact ih ((distinct_iff _).2 hnd.2) it hit'

theorem wellMade_distinct {s : State} (h : s.wellMade = true) :
    distinct (s.started.map (·.id)) = true := by
  unfold State.wellMade State.sound at h
  simp only [Bool.and_eq_true] at h
  exact h.1.1.1.1.1.1.1.1

theorem distinct_step (b : BaseRecord) (l : Line) (a : Act)
    (h : distinct (l.state.started.map (·.id)) = true) :
    distinct ((l.step Table.v5 b a).state.started.map (·.id)) = true := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he, take_started]
    have hl := judge_taken_live hj
    have h1 := liveWith_starts_new hl
    have h2 := liveWith_distinct hl
    rw [List.map_append, distinct_iff, List.nodup_append]
    have hm : ∀ (L : List Start) (F : Start → Item), (∀ st, (F st).id = st.id) →
        (L.map F).map (·.id) = L.map (·.id) := by
      intro L F hF; simp [List.map_map, Function.comp_def, hF]
    simp only [List.map_map, Function.comp_def]
    refine ⟨(distinct_iff _).1 h, (distinct_iff _).1 h2, fun x hx y hy heq => ?_⟩
    obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hy
    have h3 := h1 st hst
    have hc : (List.map (fun x => x.id) l.state.started).contains st.id = true :=
      List.contains_iff_mem.2 (heq ▸ hx)
    rw [hc] at h3
    cases h3

theorem distinct_reached : ∀ s, Reached Table.v5 s → distinct (s.started.map (·.id)) = true :=
  Reached.reached_of_step (t := Table.v5) (P := fun s => distinct (s.started.map (·.id)) = true)
    (fun _ hd => wellMade_distinct (Reached.Deploy.ok_wellMade hd))
    (by simp [distinct])
    (fun b l a h => distinct_step b l a h)

/-! ## Statement 8 -/

theorem ownsNow_of_ownsLive {s : State} {a : Act} (hd : distinct (s.started.map (·.id)) = true)
    (h : ownsLive s a) : ownsNow a s.started = true := by
  obtain ⟨o, ho, hok, hoh, hon, -⟩ := h
  unfold ownsNow stood
  rw [List.any_eq_true]
  exact ⟨o, List.mem_filter.2 ⟨List.mem_filterMap.2 ⟨o.id, hon, find_of_distinct _ hd o ho⟩,
    by simp [hoh]⟩, by simp [hok]⟩

theorem given_hangs_false' {s : State} (hr : Reached Table.v5 s) {it : Item}
    (hit : it ∈ s.started) (hk : it.kind = .given) : it.hangs = false := by
  have := Reached.everyItemHasItsShape_v5 s hr it hit
  unfold Item.shaped at this
  rw [hk] at this
  have e : (Table.v3.entry .given).lasts = .once := by decide
  rw [e] at this
  simp at this
  exact this.1

/-- An ownership that stands in a reached state is not ended: it has no slot
(`Item.shaped`), so `stands` reads `chainLive`, whose first test is that. -/
theorem ownership_not_ended {s : State} (hr : Reached Table.v5 s) {o : Item}
    (ho : o ∈ s.started) (hk : o.kind = .ownership)
    (hst : stands s.started s.ended o.id = true) : s.ended.contains o.id = false := by
  have hd := distinct_reached s hr
  have hfo := find_of_distinct _ hd o ho
  have hsh := Reached.everyItemHasItsShape_v5 s hr o ho
  unfold Item.shaped at hsh
  have e : (Table.v3.entry .ownership).lasts = .once := by decide
  rw [hk, e] at hsh
  simp at hsh
  unfold stands at hst
  rw [hfo] at hst
  simp only [hsh.2, Option.isSome_none, Bool.false_eq_true, if_false] at hst
  unfold chainLive at hst
  rw [hfo] at hst
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at hst
  exact hst.1

/-- The second half of statement 8 (run 4, after neon): each of the four sees
the permission, each by one line of `seesItem`. -/
theorem four_see {s : State} {a : Act} {e : Id} {it : Item}
    (hr : Reached Table.v5 s) (hf : find s.started e = some it)
    (hk : it.kind = .given ∨ it.kind = .lent)
    (hcase : it.holder = a.sender.who ∨
      (it.kind = .given ∧ ∃ g x, it.src = some g ∧ g ∈ a.standsOn ∧
        find s.started g = some x ∧ x.holder = a.sender.who ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) :
    seesItem s a.sender.who it = true := by
  have hid : it.id = e := find_id hf
  have hperm : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    rcases hk with h | h <;> simp [h]
  unfold seesItem
  rw [if_pos hperm]
  simp only [Bool.or_eq_true]
  rcases hcase with h1 | ⟨hkg, g, x, hsrc, -, hfx, hxh, hst⟩ | ⟨j, hj, -, hjs, x, hfx, hxh⟩ |
      ⟨o, ho, hok, hoh, -, hos⟩
  · exact Or.inl (Or.inr (by simp [h1]))
  · have hh := given_hangs_false' hr (find_mem hf) hkg
    exact Or.inr (Or.inl (by simp [hh, hsrc, hfx, hxh, hst]))
  · refine Or.inr (Or.inr ?_)
    rw [hid]
    simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true, beq_iff_eq]
    exact ⟨j, hj, ⟨x, hfx, hxh⟩, hjs⟩
  · refine Or.inl (Or.inl ?_)
    have hne := ownership_not_ended hr ho hok hos
    simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true']
    exact ⟨o, ho, ⟨hok, hoh⟩, hne⟩

theorem eachOfTheFourCanEndAPermission : Machine.Laws.eachOfTheFourCanEndAPermission := by
  intro s a sent now e it hr hf hk hcase
  have hd := distinct_reached s hr
  refine ⟨?_, four_see hr hf hk hcase⟩
  rw [endBacked_iff]
  refine ⟨it, hf, ?_⟩
  have hv : (it.kind != .voice) = true := by rcases hk with hk | hk <;> simp [hk]
  rcases hk with hk | hk
  · rw [codeEnders_given hk]
    rcases hcase with h1 | ⟨-, g, x, hsrc, hgs, hfx, hxh, hst⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ | hown
    · exact ⟨.holder, by simp, by simp [enderOk, h1, hv]⟩
    · exact ⟨.giverById, by simp, by simp [enderOk, hsrc, hgs, hfx, hxh, hst]⟩
    · exfalso
      have hh := given_hangs_false' hr (find_mem hf) hk
      have : ancestors s.started true (s.started.length + 1) e = [] := by
        unfold ancestors; rw [hf]; simp [hh]
      rw [this] at hj; cases hj
    · exact ⟨.oneOwner, by simp, by simpa [enderOk] using ownsNow_of_ownsLive hd hown⟩
  · rw [codeEnders_lent (Or.inl hk)]
    rcases hcase with h1 | ⟨hg, -⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ | hown
    · exact ⟨.holder, by simp, by simp [enderOk, h1, hv]⟩
    · rw [hk] at hg; cases hg
    · exact ⟨.lenderAbove, by simp, by
      simp only [enderOk, List.any_eq_true, Bool.and_eq_true, List.contains_iff_mem,
        Option.any_eq_true, beq_iff_eq]
      exact ⟨j, hj, hjs, x, hfx, hxh⟩⟩
    · exact ⟨.oneOwner, by simp, by simpa [enderOk] using ownsNow_of_ownsLive hd hown⟩

/-! ## Statement 10 -/

/-- Every narrowing of a reached state names a permission of it. -/
def NP (s : State) : Prop :=
  ∀ n ∈ s.started, n.kind = .narrowing →
    ∃ it ∈ s.started, n.src = some it.id ∧
      (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release)

theorem bind_find {src : Option Id} {L : List Item} {it : Item}
    (h : (src.bind (find L)) = some it) : src = some it.id ∧ it ∈ L := by
  cases src with
  | none => simp at h
  | some i =>
    simp only [Option.bind_some] at h
    have := find_id h
    subst this
    exact ⟨rfl, find_mem h⟩

theorem NP_step (b : BaseRecord) (l : Line) (a : Act) (h : NP l.state) :
    NP (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro n hn hkn
    rcases mem_take_started hn with hn | ⟨st, hst, hts, -, -, -⟩
    · obtain ⟨it, hit, hs, hk⟩ := h n hn hkn
      exact ⟨it, by rw [take_started]; exact List.mem_append_left _ hit, hs, hk⟩
    · have hsb := Backed_starts (judge_taken_backed hj) st hst
      have hp := startBacked_payloadOk hsb
      subst hts
      unfold payloadOk at hp
      rcases hpl : n.payload with b | ⟨c, u⟩
      case names => simp [hkn, hpl] at hp
      rcases b with _ | r | _ | _ | _ | _ | _ | _ | _
      all_goals first | (simp [hkn, hpl] at hp; done) | skip
      simp only [hkn, hpl, Option.any_eq_true, Bool.and_eq_true, Bool.or_eq_true,
        beq_iff_eq] at hp
      obtain ⟨it, hit, ⟨hk, -⟩, -⟩ := hp
      obtain ⟨h1, h2⟩ := bind_find hit
      exact ⟨it, by rw [take_started]; exact List.mem_append_left _ h2, h1,
        by rcases hk with (h | h) | h <;> simp [h]⟩

theorem NP_reached : ∀ s, Reached Table.v5 s → NP s :=
  Reached.reached_of_step (t := Table.v5) (P := NP)
    (fun d _ n hn hkn => by
      simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
        or_assoc] at hn
      rcases hn with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
        simp_all [Item.ownership])
    (fun n hn => by cases hn)
    (fun b l a h => NP_step b l a h)

theorem anOwnerHoldsEveryPartOfHerLane : Machine.Laws.anOwnerHoldsEveryPartOfHerLane := by
  refine ⟨by decide, ?_⟩
  intro b l o p n hreach hmem hk hh hst
  have hr : Reached Table.v5 l.state := ⟨b, l, hreach, rfl⟩
  have hd := distinct_reached _ hr
  have hfo := find_of_distinct _ hd o hmem
  have hsh := Reached.everyItemHasItsShape_v5 _ hr o hmem
  have hnp := NP_reached _ hr
  have hhang : o.hangs = false := by
    unfold Item.shaped at hsh
    have e : (Table.v3.entry .ownership).lasts = .once := by decide
    rw [hk, e] at hsh
    simp at hsh
    exact hsh.1
  have hnarr : l.state.started.filter (fun x => x.kind == .narrowing && x.src == some o.id) = [] := by
    rw [List.filter_eq_nil_iff]
    intro x hx
    simp only [Bool.and_eq_true, beq_iff_eq, not_and]
    intro hkx hsx
    obtain ⟨it, hit, hs, hkit⟩ := hnp x hx hkx
    rw [hsx] at hs
    have hid : it.id = o.id := (Option.some.inj hs).symm
    have h1 := find_of_distinct _ hd it hit
    rw [hid, hfo] at h1
    have : o = it := Option.some.inj h1
    rw [← this, hk] at hkit
    rcases hkit with h | h | h <;> cases h
  have hrn : rightNow l.state.started o (.part n) = some ⟨n, true, true, true⟩ := by
    unfold rightNow
    have hro : rightOn o (.part n) = some ⟨n, true, true, true⟩ := by simp [rightOn, hk]
    rw [hro]
    have hanc : ancestors l.state.started true (l.state.started.length + 1) o.id = [] := by
      unfold ancestors; rw [hfo]; simp [hhang]
    simp [narrowedTo, hnarr, hanc]
  refine ⟨hrn, ?_, ?_⟩
  · unfold maySee
    rw [List.any_eq_true]
    refine ⟨o, hmem, ?_⟩
    simp [hh, hrn, hst, seesPart]
  · intro it hit hkit
    have hknd : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
      rcases hkit with h | h | h <;> simp [h]
    have hend : l.state.ended.contains o.id = false := by
      unfold stands at hst
      rw [hfo] at hst
      have hsl : o.slot = none := by
        unfold Item.shaped at hsh
        have e : (Table.v3.entry .ownership).lasts = .once := by decide
        rw [hk, e] at hsh
        simp at hsh
        exact hsh.2
      simp only [hsl, Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hst
      unfold chainLive at hst
      rw [hfo] at hst
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at hst
      exact hst.1
    unfold Line.rightsSeenBy
    rw [List.mem_filter]
    refine ⟨hit, ?_⟩
    simp only [hknd, Bool.true_and, Bool.or_eq_true, List.any_eq_true]
    left; left; left
    have hend' : o.id ∉ l.state.ended := by simpa using hend
    exact ⟨o, hmem, by simp [hk, hh, hend']⟩

end Machine.Proofs.Ed3.E_Permissions
