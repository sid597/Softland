import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.E_Permissions
import Machine.Proofs.Ed4.Reached_Proofs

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

namespace Machine.Proofs.Ed4.E_Permissions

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
      it.heldBy a.sender.who = true := by
  unfold stood at h
  rw [List.mem_filter, List.mem_filterMap] at h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := h
  have := find_id hf
  subst this
  exact ⟨find_mem hf, hf, hi, hh⟩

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
      (rootsOf Table.v5 b s a) s.line = true := by
  obtain ⟨j, hj⟩ := madeStarts_mem a.id a.starts 0 st hst
  exact ⟨j, Backed_starts (judge_taken_backed h) _ (by rw [v5_starts]; exact hj)⟩

theorem stands_of_taken {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {i : Id} (hi : i ∈ a.standsOn) {it : Item}
    (hf : find s.started i = some it) : stands s.started s.ended i = true := by
  have := (liveWith_iff.mp (judge_taken_live h)).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi)
  rcases this with h1 | h1
  · simp [hf] at h1
  · simp only [Bool.and_eq_true] at h1; exact h1.1.1

/-- What everyone holds is a give or a narrowing (D6, `startBacked`'s fourth
conjunct), in every state a taken act leaves. -/
def NoEv (s : State) : Prop :=
  ∀ it ∈ s.started, it.holder = .everyone → it.kind = .given ∨ it.kind = .narrowing

theorem NoEv_step (b : BaseRecord) (l : Line) (a : Act) (h : NoEv l.state) :
    NoEv (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hev
    rcases mem_take_started hit with hold | ⟨st, hst, hts, -, -, -⟩
    · exact h it hold hev
    · have hk : it.kind = st.kind := congrArg (·.kind) hts
      have hh : it.holder = st.holder := congrArg (·.holder) hts
      have hsb := Backed_starts (judge_taken_backed hj) st hst
      have h4 := (startBacked_iff.mp hsb).2.2.2.1
      rw [hh] at hev
      rw [hk]
      simpa [hev] using h4

theorem NoEv_reached : ∀ s, Reached Table.v5 s → NoEv s :=
  Reached.reached_of_step (t := Table.v5) (P := NoEv)
    (fun it h => by simp at h) (fun _ it h => by simp at h)
    (fun b l a h => NoEv_step b l a h)

theorem reached_of_next {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt Table.v5 b l a) : Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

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
    {ln : LineOf}
    (hk : st.kind = .given ∨ st.kind = .lent) (hp : st.holder.isPerson = true)
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true) :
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
    · exfalso; contradiction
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
    {ln : LineOf}
    (hk : st.kind = .given)
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true) :
    st.holder.isPerson = true ∨ st.holder = .everyone := by
  unfold starterOk at h
  rw [hk] at h
  simp only [cs_given] at h
  split at h
  · left
    obtain ⟨n, hn⟩ : ∃ n, st.holder = .person n := ⟨_, ‹st.holder = _›⟩
    rw [hn]; rfl
  · right; assumption
  · simp at h

theorem ownership_person {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf}
    (hk : st.kind = .ownership)
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true) :
    st.holder.isPerson = true := by
  unfold starterOk at h
  rw [hk] at h
  simp only [cs_ownership] at h
  simp only [Option.any_eq_true, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨os, -, seat, -, -, hh⟩ := h
  rw [hh]; rfl

theorem ownsNow_live {b : BaseRecord} {s : State} {a : Act} (hn : NoEv s)
    (hj : judge Table.v5 b s a = .taken) (h : ownsNow (Table.v5.idsOf a) s.started = true) :
    ownsLive s a := by
  unfold ownsNow at h
  rw [stood_idsOf, List.any_eq_true] at h
  obtain ⟨o, ho, hk⟩ := h
  obtain ⟨him, hfind, hon, hh⟩ := mem_stood ho
  have hk' : o.kind = .ownership := by simpa using hk
  refine ⟨o, him, hk', ?_, hon, stands_of_taken hj hon hfind⟩
  simp only [Item.heldBy, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true] at hh
  rcases hh with hh | ⟨hev, -⟩
  · exact hh
  · rcases hn o him hev with h | h <;> rw [hk'] at h <;> cases h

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
  refine ⟨fun hk => ?_, ?_⟩
  · exact given_person (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_starterOk hsb)
  constructor
  · intro hk
    rcases hk with hk | hk | hk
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
  intro b l a hnx hj st hst hk
  have hn := NoEv_reached _ (reached_of_next hnx)
  obtain ⟨j, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .oneOwner := by
    rcases hk with hk | hk | hk <;> rw [hk]
    · exact cs_rule
    · exact cs_limit
    · exact cs_setting
  have hc' : codeStarter Table.v5 ({ st with id := ⟨a.id, j⟩ } : Start).kind
      (Table.v5.entry ({ st with id := ⟨a.id, j⟩ } : Start).kind).startedBy = .oneOwner := hc
  have hso' : ownsNow (Table.v5.idsOf a) l.state.started = true := by
    rw [← hso]; simp only [starterOk, hc']
  exact ownsNow_live hn hj hso'

/-! ## onlyAnOwnerGivesToEveryone (law 24, new in run 5) -/

theorem cs_release : codeStarter Table.v5 .release (Table.v5.entry .release).startedBy = .lend := by
  decide

/-- Nothing is lent to everyone (`startBacked`'s `.lend` arm). -/
theorem lend_not_everyone {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf}
    (hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend)
    (hev : st.holder = .everyone)
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true) : False := by
  unfold starterOk at h
  simp only [hc, hev] at h
  split at h <;> simp_all

theorem onlyAnOwnerGivesToEveryone : Machine.Laws.onlyAnOwnerGivesToEveryone := by
  intro b l a hnx hj st hst hk hev
  obtain ⟨j, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hev' : ({ st with id := ⟨a.id, j⟩ } : Start).holder = .everyone := hev
  rcases hk with hk | hk | hk
  · unfold starterOk at hso
    rw [show ({ st with id := ⟨a.id, j⟩ } : Start).kind = .given from hk] at hso
    simp only [cs_given, hev'] at hso
    split at hso
    · exfalso
      rename_i n r it s hhold hpay hit hs
      rw [hev'] at hhold
      cases hhold
    · rename_i r it s hhold hpay hit hs
      obtain ⟨h1, h2⟩ := src_find hit
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      rw [stood_idsOf] at h2
      obtain ⟨him, hfind, hon, -⟩ := mem_stood h2
      simp only [Bool.and_eq_true, beq_iff_eq] at hso
      obtain ⟨⟨⟨⟨hko, hho⟩, hg⟩, -⟩, -⟩ := hso
      rw [idsOf_place] at hs
      exact ⟨it, s, him, h1, hon, hko, hho, stands_of_taken hj hon hfind, hs, hg⟩
    · simp at hso
  · exact (lend_not_everyone (st := { st with id := ⟨a.id, j⟩ }) (by
      show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend
      rw [hk]; exact cs_lent) hev' hso).elim
  · exact (lend_not_everyone (st := { st with id := ⟨a.id, j⟩ }) (by
      show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend
      rw [hk]; exact cs_release) hev' hso).elim

/-! ## Statement 4 -/

/-- The first half of `aPermissionIsEndedByOneOfFour` without the giver's name
(`it.giver`), which the core does not read: that statement is false on the
frozen core (D6). What is proved is what the core's four enders give. -/
theorem ender_cases (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item)
    (hn : NoEv l.state)
    (hj : judge Table.v5 b l.state a = .taken) (he : e ∈ a.ends)
    (hf : find l.state.started e = some it) (hr : it.kind.isRight = true) :
    it.holder = a.sender.who ∨
      (it.kind = .given ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find l.state.started g = some x ∧
        x.heldBy a.sender.who = true ∧ stands l.state.started l.state.ended g = true) ∨
      (∃ j ∈ ancestors l.state.started true (l.state.started.length + 1) e, j ∈ a.standsOn ∧
        stands l.state.started l.state.ended j = true ∧
        ∃ x, find l.state.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive l.state a := by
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
      exact ownsNow_live hn hj (by simpa [enderOk] using hok)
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
      exact ownsNow_live hn hj (by simpa [enderOk] using hok)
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
      exact ownsNow_live hn hj (by simpa [enderOk] using hok)

/-! ## Statement 5 is below, after `ownership_not_ended` -/

/-! ## Statement 9 (run 4's proof, kept as text: the statement is false on edition 4) -/

/-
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
-/

/-! ## Statement 7 -/

theorem outside_sub (b : BaseRecord) (s : State) (a : Act) {i : Id}
    (h : i ∈ outsideOf Table.v5 b s a) :
    i ∈ draftStanding (b.at (judgingPoint Table.v5 s a).base) s a := by
  unfold outsideOf rootsOf at h
  split at h
  · unfold polOf nowOf at h
    rw [judgingPoint_idsOf] at h
    have : draftPairs ((b.at (judgingPoint Table.v5 s a).base).atDeploy s) s (Table.v5.idsOf a) =
        draftPairs (b.at (judgingPoint Table.v5 s a).base) s a := by
      simp [draftPairs, idsOf_sender, Policy.atDeploy]
    rw [this] at h
    exact h
  · simp at h

/- Run 4's proof of `aWriteNeedsTheRightToWrite`, kept as text. On edition 4 the
statement reads `it.holder = a.sender.who` while the core's `stood` takes what
everyone holds too (`Item.heldBy`, D6): see the report.
theorem aWriteNeedsTheRightToWrite : Machine.Laws.aWriteNeedsTheRightToWrite := by
  intro b l a _ hj st hst hk
  obtain ⟨j, hsb⟩ := taken_start hj hst
  have hc : codeStarter Table.v5 ({ st with id := ⟨a.id, j⟩ } : Start).kind
      (Table.v5.entry ({ st with id := ⟨a.id, j⟩ } : Start).kind).startedBy = .write := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .write
    rw [hk]; exact cs_row
  have hso := startBacked_starterOk hsb
  have hw' : (((st.src.bind (fun i => (stood (Table.v5.idsOf a) l.state.started).find?
          (fun it => it.id == i))).bind
        (fun it => rightNow l.state.started it (Table.v5.idsOf a).place)).any
          (fun r => r.write && r.reaches (Table.v5.idsOf a)) ||
      st.src.any (fun i => (draftNamed (Table.v5.idsOf a) l.state.started
        (outsideOf Table.v5 b l.state a)).contains i)) = true ∧
      (Table.v5.idsOf a).sender.who ≠ .system := by
    unfold starterOk at hso
    simp only [hc, Bool.and_eq_true, bne_iff_ne, ne_eq] at hso
    exact hso
  obtain ⟨hw, -⟩ := hw'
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
-/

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
    (by simp [distinct])
    (fun _ => by simp [distinct])
    (fun b l a h => distinct_step b l a h)

/-! ## Statement 8 -/

theorem ownsNow_of_ownsLive {s : State} {a : Act} (hd : distinct (s.started.map (·.id)) = true)
    (h : ownsLive s a) : ownsNow a s.started = true := by
  obtain ⟨o, ho, hok, hoh, hon, -⟩ := h
  unfold ownsNow stood
  rw [List.any_eq_true]
  exact ⟨o, List.mem_filter.2 ⟨List.mem_filterMap.2 ⟨o.id, hon, find_of_distinct _ hd o ho⟩,
    by simp [Item.heldBy, hoh]⟩, by simp [hok]⟩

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

/-! ## Statement 5 -/

theorem whoMayEndAPermissionMaySeeIt : Machine.Laws.whoMayEndAPermissionMaySeeIt := by
  intro b l a e it hnx hj he hf hr
  have hR := reached_of_next hnx
  have hn := NoEv_reached _ hR
  have hk : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    cases h : it.kind <;> simp_all [Kind.isRight]
  unfold Line.rightsSeenBy
  rw [List.mem_filter]
  refine ⟨find_mem hf, ?_⟩
  simp only [hk, Bool.true_and, Bool.or_eq_true]
  rcases ender_cases b l a e it hn hj he hf hr with h1 |
      ⟨hkg, g, x, hsrc, -, hfx, hxh, hst⟩ | ⟨j, hj', -, hjst, x, hfx, hxh⟩ | ⟨o, ho, hok, hoh, -, hos⟩
  · exact Or.inl (Or.inl (Or.inr (by simp [Item.heldBy, h1])))
  · have hh := given_hangs_false' hR (find_mem hf) hkg
    exact Or.inl (Or.inr (by simp [hh, hsrc, hfx, hxh, hst]))
  · refine Or.inr ?_
    simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true, beq_iff_eq]
    rw [find_id hf]
    exact ⟨j, hj', ⟨x, hfx, hxh⟩, hjst⟩
  · have hne := ownership_not_ended hR ho hok hos
    refine Or.inl (Or.inl (Or.inl ?_))
    simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true']
    exact ⟨o, ho, ⟨hok, hoh⟩, hne⟩

/-- The second half of `eachOfTheFourCanEndAPermission`: each of the four
names-sees the permission (`namesSee`, D13), each by one line of it. -/
theorem four_see {s : State} {a : Act} {e : Id} {it : Item}
    (hr : Reached Table.v5 s) (hf : find s.started e = some it)
    (hk : it.kind = .given ∨ it.kind = .lent)
    (hcase : it.holder = a.sender.who ∨
      (it.kind = .given ∧ it.giver = some a.sender.who ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find s.started g = some x ∧ x.heldBy a.sender.who = true ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) :
    namesSee s a it = true := by
  have hd := distinct_reached s hr
  have hid : it.id = e := find_id hf
  have hperm : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    rcases hk with h | h <;> simp [h]
  unfold namesSee
  simp only [hperm, ↓reduceIte, Bool.or_eq_true]
  rcases hcase with h1 | ⟨hkg, -, g, x, hsrc, hgs, hfx, hxh, hst⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ |
      hown
  · exact Or.inl (Or.inl (Or.inr (by simp [h1])))
  · have hh := given_hangs_false' hr (find_mem hf) hkg
    exact Or.inr (Or.inl (by simp [hh, hsrc, hgs, hfx, hxh, hst]))
  · refine Or.inr (Or.inr ?_)
    rw [hid]
    simp only [List.any_eq_true, Bool.and_eq_true, Option.any_eq_true, beq_iff_eq,
      List.contains_iff_mem]
    exact ⟨j, hj, ⟨hjs, x, hfx, hxh⟩, hjst⟩
  · refine Or.inl (Or.inl (Or.inl ?_))
    have := ownsNow_of_ownsLive hd hown
    unfold ownsNow at this
    simpa using this

theorem eachOfTheFourCanEndAPermission : Machine.Laws.eachOfTheFourCanEndAPermission := by
  intro s a sent now e it hr hf hk hcase
  have hd := distinct_reached s hr
  refine ⟨?_, four_see hr hf hk hcase⟩
  rw [endBacked_iff]
  refine ⟨it, hf, ?_⟩
  have hv : (it.kind != .voice) = true := by rcases hk with hk | hk <;> simp [hk]
  rcases hk with hk | hk
  · rw [codeEnders_given hk]
    rcases hcase with h1 | ⟨-, -, g, x, hsrc, hgs, hfx, hxh, hst⟩ | ⟨j, hj, hjs, hjst, x, hfx, hxh⟩ | hown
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
    (fun n hn => by simp at hn)
    (fun _ n hn => by simp at hn)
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

end Machine.Proofs.Ed4.E_Permissions

/-!
# E_Permissions, run 4, stage 3, tier 2 (opus)

Proofs of two statements of `Machine/Laws/E_Permissions.lean` on the frozen
core af839ec6.

- `whoMaySee`: proved, and of every state (the reached hypothesis is not
  used). `maySee` is unfolded: a fold of `Right.meet` keeps see of a whole
  part exactly when every right it meets has see and covers that same part
  (`seesPart_meet`, `fold_sees`), once for the narrowings (`narrowed_sees`) and
  once for the ancestors (`rightNow_sees`). Contract: no.
- `aPermissionIsOnOnePartAndGivesWhatItSays`: proved. (1) an invariant of
  reached states by `Reached.reached_of_step`, a taken give or lend asking
  `r.within s` of `rightNow` on the act's place (`Line.step_state`,
  `mem_take_started`, `judge_taken_backed`, `Backed_starts`,
  `startBacked_starterOk`); (2) an unfolding of `rightOn`; (3) `Content.code`
  is one-to-one (`content_inj`: each code is prefix-free, `PF`). Contract: yes
  for (1), no for (2) and (3).

Not closed (left out, no `sorry`): `aNarrowingKeepsTheIdAndCapsWhatWasLent`.
-/

namespace Machine.Proofs.Ed4.E_PermissionsB

open Machine Machine.Contract Machine.Laws

/-! ## whoMaySee -/

theorem find_id' {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it.id = e := by
  have := List.find?_some h
  simpa using this

theorem seesPart_iff (r : Right) :
    seesPart r = true ↔ r.see = true ∧ r.covers = .part r.part := by
  rcases r with ⟨c, s, w, g⟩
  cases c <;> simp [seesPart, Right.part, Covers.partOf]

theorem seesPart_meet (r x : Right) :
    seesPart (r.meet x) = true ↔ seesPart r = true ∧ x.see = true ∧ x.covers = r.covers := by
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  cases c <;> cases d <;>
    simp [Right.meet, Covers.meet, Covers.within, seesPart] <;> split <;> simp_all <;> grind

theorem meet_covers (r x : Right) (h : seesPart (r.meet x) = true) :
    (r.meet x).covers = r.covers := by
  have := (seesPart_meet r x).1 h
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  obtain ⟨h1, h2, h3⟩ := this
  simp at h3
  subst h3
  cases d <;> simp [Right.meet, Covers.meet, Covers.within]

theorem fold_sees {α : Type} (g : Right → α → Right) (P : α → Covers → Prop)
    (h1 : ∀ acc a, seesPart (g acc a) = true ↔ seesPart acc = true ∧ P a acc.covers)
    (h2 : ∀ acc a, seesPart (g acc a) = true → (g acc a).covers = acc.covers) :
    ∀ (l : List α) (r : Right),
      (seesPart (l.foldl g r) = true ↔ seesPart r = true ∧ ∀ a ∈ l, P a r.covers) ∧
      (seesPart (l.foldl g r) = true → (l.foldl g r).covers = r.covers) := by
  intro l
  induction l with
  | nil => intro r; simp
  | cons a rest ih =>
    intro r
    obtain ⟨i1, i2⟩ := ih (g r a)
    simp only [List.foldl]
    constructor
    · rw [i1]
      constructor
      · rintro ⟨hs, hP⟩
        obtain ⟨hr, ha⟩ := (h1 r a).1 hs
        have hc := h2 r a hs
        refine ⟨hr, ?_⟩
        intro b hb
        rcases List.mem_cons.1 hb with rfl | hb
        · exact ha
        · have := hP b hb; rwa [hc] at this
      · rintro ⟨hr, hP⟩
        have hs : seesPart (g r a) = true := (h1 r a).2 ⟨hr, hP a (by simp)⟩
        have hc := h2 r a hs
        refine ⟨hs, ?_⟩
        intro b hb
        rw [hc]; exact hP b (by simp [hb])
    · intro hs
      have hs' : seesPart (g r a) = true := ((i1).1 hs).1
      rw [i2 hs, h2 r a hs']

theorem rightOn_part {it : Item} {pl : Place} {q : Right} (h : rightOn it pl = some q) :
    pl = .part q.part := by
  unfold rightOn at h
  split at h
  · rename_i p
    split at h
    · cases h; rfl
    · split at h
      · split at h
        · rename_i r _
          split at h
          · cases h; rename_i hp; simp at hp; rw [hp]
          · cases h
        · cases h
      · cases h
  · cases h

/-- One step of `narrowedTo`'s fold. -/
def nstep (acc : Right) (n : Item) : Right :=
  match n.payload with
  | .body (.right x) => acc.meet x
  | _ => acc

def nP (n : Item) (c : Covers) : Prop :=
  ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = c

theorem nstep_h1 (acc : Right) (n : Item) :
    seesPart (nstep acc n) = true ↔ seesPart acc = true ∧ nP n acc.covers := by
  unfold nstep nP
  split
  · rename_i x hx
    rw [seesPart_meet]; simp [hx]
  · rename_i hx
    constructor
    · intro h; exact ⟨h, fun x hx' => absurd hx' (hx x)⟩
    · exact fun h => h.1

theorem nstep_h2 (acc : Right) (n : Item) :
    seesPart (nstep acc n) = true → (nstep acc n).covers = acc.covers := by
  unfold nstep
  split
  · exact meet_covers _ _
  · intro _; rfl

theorem narrowed_sees (started : List Item) (it : Item) (r : Right) :
    (seesPart (narrowedTo started it r) = true ↔ seesPart r = true ∧
      ∀ n ∈ started, n.kind = .narrowing → n.src = some it.id →
        ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = r.covers) ∧
    (seesPart (narrowedTo started it r) = true → (narrowedTo started it r).covers = r.covers) := by
  have := fold_sees nstep nP nstep_h1 nstep_h2
    (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)) r
  have e : narrowedTo started it r =
      (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)).foldl nstep r := rfl
  rw [e]
  refine ⟨?_, this.2⟩
  rw [this.1]
  simp only [nP, List.mem_filter, Bool.and_eq_true, beq_iff_eq]
  constructor
  · rintro ⟨h, h'⟩; exact ⟨h, fun n hn hk hs => h' n ⟨hn, hk, hs⟩⟩
  · rintro ⟨h, h'⟩; exact ⟨h, fun n ⟨hn, hk, hs⟩ => h' n hn hk hs⟩

/-- One step of `rightNow`'s fold over the ancestors. -/
def astep (started : List Item) (pl : Place) (acc : Right) (j : Id) : Right :=
  match find started j with
  | some x =>
    (match rightOn x pl with
     | some xr => acc.meet (narrowedTo started x xr)
     | none => acc)
  | none => acc

def aP (started : List Item) (pl : Place) (j : Id) (c : Covers) : Prop :=
  ∀ y, find started j = some y → ∀ yr, rightOn y pl = some yr →
    seesPart (narrowedTo started y yr) = true ∧ (narrowedTo started y yr).covers = c

theorem astep_h1 (started : List Item) (pl : Place) (acc : Right) (j : Id) :
    seesPart (astep started pl acc j) = true ↔ seesPart acc = true ∧ aP started pl j acc.covers := by
  unfold astep aP
  split
  · rename_i y hy
    split
    · rename_i yr hyr
      rw [seesPart_meet]
      constructor
      · rintro ⟨h1, h2, h3⟩
        refine ⟨h1, ?_⟩
        intro y' hy' yr' hyr'
        rw [hy] at hy'; cases hy'; rw [hyr] at hyr'; cases hyr'
        have hs : seesPart (narrowedTo started y yr) = true := by
          rw [seesPart_iff]; refine ⟨h2, ?_⟩; unfold Right.part; rw [h3]
          exact ((seesPart_iff _).1 h1).2
        exact ⟨hs, h3⟩
      · rintro ⟨h1, h2⟩
        obtain ⟨a, b⟩ := h2 y hy yr hyr
        exact ⟨h1, ((seesPart_iff _).1 a).1, b⟩
    · rename_i hyr
      constructor
      · intro h; refine ⟨h, ?_⟩
        intro y' hy' yr' hyr'
        rw [hy] at hy'; cases hy'; rw [hyr] at hyr'; cases hyr'
      · exact fun h => h.1
  · rename_i hy
    constructor
    · intro h; refine ⟨h, ?_⟩
      intro y' hy'
      rw [hy] at hy'; cases hy'
    · exact fun h => h.1

theorem astep_h2 (started : List Item) (pl : Place) (acc : Right) (j : Id) :
    seesPart (astep started pl acc j) = true → (astep started pl acc j).covers = acc.covers := by
  unfold astep
  split
  · split
    · exact meet_covers _ _
    · intro _; rfl
  · intro _; rfl

theorem rightNow_sees (started : List Item) (it : Item) (pl : Place) (q : Right)
    (hq : rightOn it pl = some q) :
    (rightNow started it pl).any seesPart = true ↔
      q.see = true ∧ q.covers = .part q.part ∧
      (∀ n ∈ started, n.kind = .narrowing → n.src = some it.id →
        ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part q.part) ∧
      ∀ j ∈ ancestors started true (started.length + 1) it.id, ∀ y,
        find started j = some y → ∀ yr, rightOn y pl = some yr →
          yr.see = true ∧ yr.covers = .part yr.part ∧
          ∀ n ∈ started, n.kind = .narrowing → n.src = some j →
            ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part yr.part := by
  have hA := fold_sees (astep started pl) (aP started pl) (astep_h1 started pl)
    (astep_h2 started pl) (ancestors started true (started.length + 1) it.id)
    (narrowedTo started it q)
  have hN := narrowed_sees started it q
  have hpl := rightOn_part hq
  have e : rightNow started it pl = (rightOn it pl).map (fun r =>
      (ancestors started true (started.length + 1) it.id).foldl (astep started pl)
        (narrowedTo started it r)) := rfl
  rw [e, hq]
  simp only [Option.map_some, Option.any_some]
  rw [hA.1]
  simp only [aP]
  constructor
  · rintro ⟨hs, hj⟩
    obtain ⟨hq', hn⟩ := hN.1.1 hs
    obtain ⟨qs, qc⟩ := (seesPart_iff q).1 hq'
    refine ⟨qs, qc, fun n hn1 hn2 hn3 x hx => by rw [← qc]; exact hn n hn1 hn2 hn3 x hx, ?_⟩
    intro j hj' y hy yr hyr
    obtain ⟨ys, -⟩ := hj j hj' y hy yr hyr
    obtain ⟨yr', yn⟩ := (narrowed_sees started y yr).1.1 ys
    obtain ⟨yrs, yrc⟩ := (seesPart_iff yr).1 yr'
    refine ⟨yrs, yrc, ?_⟩
    intro n hn1 hn2 hn3 x hx
    have := yn n hn1 hn2 (by rw [hn3, find_id' hy]) x hx
    rw [← yrc]; exact this
  · rintro ⟨qs, qc, hn, hj⟩
    have hq' : seesPart q = true := (seesPart_iff q).2 ⟨qs, qc⟩
    have hs : seesPart (narrowedTo started it q) = true :=
      hN.1.2 ⟨hq', fun n hn1 hn2 hn3 x hx => by rw [qc]; exact hn n hn1 hn2 hn3 x hx⟩
    refine ⟨hs, ?_⟩
    rw [hN.2 hs]
    intro j hj' y hy yr hyr
    obtain ⟨yrs, yrc, yn⟩ := hj j hj' y hy yr hyr
    have hpy := rightOn_part hyr
    have hpart : yr.part = q.part := by rw [hpl] at hpy; exact (Place.part.inj hpy).symm
    have yr' : seesPart yr = true := (seesPart_iff yr).2 ⟨yrs, yrc⟩
    have ys : seesPart (narrowedTo started y yr) = true := by
      refine (narrowed_sees started y yr).1.2 ⟨yr', ?_⟩
      intro n hn1 hn2 hn3 x hx
      rw [yrc]; exact yn n hn1 hn2 (by rw [hn3, find_id' hy]) x hx
    refine ⟨ys, ?_⟩
    rw [(narrowed_sees started y yr).2 ys, yrc, qc, hpart]

/- Run 4's proof of `whoMaySee`, kept as text: the statement is false on the
frozen core (the map's "mend after the read · laws 25, 35").
theorem whoMaySee : Machine.Laws.whoMaySee := by
  intro s who pl _
  unfold maySee
  simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq]
  constructor
  · rintro ⟨it, hit, ⟨hh, hr⟩, hst⟩
    cases hq : rightOn it pl with
    | none => unfold rightNow at hr; rw [hq] at hr; simp at hr
    | some q =>
      exact ⟨it, hit, hh, hst, q, hq, (rightNow_sees _ _ _ _ hq).1 hr⟩
  · rintro ⟨it, hit, hh, hst, q, hq, rest⟩
    exact ⟨it, hit, ⟨hh, (rightNow_sees _ _ _ _ hq).2 rest⟩, hst⟩
-/

/-! ## aPermissionIsOnOnePartAndGivesWhatItSays, clause 3: the code of a content is one-to-one

`PF f`: no code of `f` is the start of another, and two equal codes come from
one value. -/

def PF {α : Type} (f : α → List Nat) : Prop :=
  ∀ (a b : α) (l1 l2 : List Nat), f a ++ l1 = f b ++ l2 → a = b ∧ l1 = l2

theorem PF_nat : PF (fun (n : Nat) => [n]) := by
  intro a b l1 l2 h
  simpa using h

theorem PF_pair : PF (fun (x : Nat × Nat) => [x.1, x.2]) := by
  rintro ⟨a, b⟩ ⟨c, d⟩ l1 l2 h
  simp at h
  obtain ⟨rfl, rfl, rfl⟩ := h
  exact ⟨rfl, rfl⟩

theorem flat_aux {α : Type} {f : α → List Nat} (hf : PF f) :
    ∀ (xs ys : List α) (l1 l2 : List Nat), xs.length = ys.length →
      xs.flatMap f ++ l1 = ys.flatMap f ++ l2 → xs = ys ∧ l1 = l2 := by
  intro xs
  induction xs with
  | nil =>
    intro ys l1 l2 hl h
    cases ys with
    | nil => simpa using h
    | cons _ _ => simp at hl
  | cons x xs ih =>
    intro ys l1 l2 hl h
    cases ys with
    | nil => simp at hl
    | cons y ys =>
      simp only [List.flatMap_cons, List.append_assoc] at h
      obtain ⟨rfl, h'⟩ := hf _ _ _ _ h
      obtain ⟨rfl, h''⟩ := ih ys l1 l2 (by simpa using hl) h'
      exact ⟨rfl, h''⟩

theorem PF_list {α : Type} {f : α → List Nat} (hf : PF f) : PF (codeList f) := by
  intro a b l1 l2 h
  simp only [codeList, List.cons_append, List.cons.injEq] at h
  exact flat_aux hf a b l1 l2 h.1 h.2

theorem PF_opt {α : Type} {f : α → List Nat} (hf : PF f) : PF (codeOpt f) := by
  intro a b l1 l2 h
  cases a with
  | none =>
    cases b with
    | none => simpa [codeOpt] using h
    | some y => simp [codeOpt] at h
  | some x =>
    cases b with
    | none => simp [codeOpt] at h
    | some y =>
      simp only [codeOpt, List.cons_append, List.cons.injEq] at h
      obtain ⟨rfl, h'⟩ := hf _ _ _ _ h.2
      exact ⟨rfl, h'⟩

theorem PF_party : PF Party.code := by
  intro a b l1 l2 h
  rcases a with n | ⟨p, v⟩ | _ | n <;> rcases b with m | ⟨p', v'⟩ | _ | m <;>
    simp [Party.code] at h ⊢ <;> (try simp_all)

theorem PF_actId : PF ActId.code := by
  intro a
  induction a with
  | picked s l v =>
    intro b l1 l2 h
    cases b with
    | picked s' l' v' =>
      simp only [ActId.code, List.cons_append, List.append_assoc, List.nil_append,
        List.cons.injEq, true_and] at h
      obtain ⟨rfl, h'⟩ := PF_party _ _ _ _ h
      simp only [List.cons.injEq] at h'
      obtain ⟨rfl, rfl, rfl⟩ := h'
      exact ⟨rfl, rfl⟩
    | caused s' c' => simp [ActId.code] at h
  | caused s c ih =>
    intro b l1 l2 h
    cases b with
    | picked _ _ _ => simp [ActId.code] at h
    | caused s' c' =>
      simp only [ActId.code, List.cons_append, List.append_assoc, List.cons.injEq,
        true_and] at h
      obtain ⟨rfl, h'⟩ := PF_party _ _ _ _ h
      obtain ⟨rfl, h''⟩ := ih _ _ _ h'
      exact ⟨rfl, h''⟩

theorem PF_id : PF Id.code := by
  rintro ⟨a, i⟩ ⟨b, j⟩ l1 l2 h
  simp only [Id.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_actId _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨rfl, rfl⟩ := h'
  exact ⟨rfl, rfl⟩

theorem PF_place : PF Place.code := by
  intro a b l1 l2 h
  rcases a with n | _ | _ | p <;> rcases b with m | _ | _ | q <;>
    simp [Place.code] at h ⊢ <;> (try simp_all)

theorem PF_covers : PF Covers.code := by
  intro a b l1 l2 h
  rcases a with n | ⟨n, ⟨d⟩⟩ <;> rcases b with m | ⟨m, ⟨e⟩⟩ <;>
    simp only [Covers.code, List.cons_append, List.nil_append,
      List.cons.injEq, true_and] at h
  all_goals first
    | (exact absurd h.1 (by decide))
    | skip
  · obtain ⟨rfl, rfl⟩ := h; exact ⟨rfl, rfl⟩
  · obtain ⟨rfl, h'⟩ := h
    obtain ⟨rfl, h''⟩ := PF_list PF_nat _ _ _ _ h'
    exact ⟨rfl, h''⟩

theorem codeBool_inj {a b : Bool} (h : codeBool a = codeBool b) : a = b := by
  cases a <;> cases b <;> simp_all [codeBool]

theorem PF_right : PF Right.code := by
  rintro ⟨c, s, w, g⟩ ⟨c', s', w', g'⟩ l1 l2 h
  simp only [Right.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_covers _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨h1, h2, h3, rfl⟩ := h'
  rw [codeBool_inj h1, codeBool_inj h2, codeBool_inj h3]
  exact ⟨rfl, rfl⟩

theorem PF_rowval : PF RowVal.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;> simp [RowVal.code] at h ⊢ <;> (try simp_all)

theorem stale_code_iff (a b : Stale) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [Stale.code], fun h => h ▸ rfl⟩

theorem fixed_code_iff (a b : FixedAct) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [FixedAct.code], fun h => h ▸ rfl⟩

theorem kind_code_iff (a b : Kind) : a.code = b.code ↔ a = b :=
  ⟨fun h => by cases a <;> cases b <;> simp_all [Kind.code], fun h => h ▸ rfl⟩

theorem PF_rule : PF Rule.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;> simp [Rule.code, stale_code_iff] at h ⊢ <;> (try simp_all)

theorem PF_seat : PF Seat.code := by
  rintro ⟨i, p, w⟩ ⟨i', p', w'⟩ l1 l2 h
  simp only [Seat.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, h'⟩ := PF_id _ _ _ _ h
  simp only [List.cons.injEq] at h'
  obtain ⟨rfl, rfl, rfl⟩ := h'
  exact ⟨rfl, rfl⟩

theorem PF_fixed : PF (fun (f : FixedAct) => [f.code]) := by
  intro a b l1 l2 h
  simp only [List.cons_append, List.nil_append, List.cons.injEq] at h
  exact ⟨(fixed_code_iff a b).1 h.1, h.2⟩

/-- `counting` is not in the code; `Counting` has one value, so nothing is lost. -/
theorem PF_os : PF OwnerState.code := by
  rintro ⟨se, T, ti, sg, ⟨⟩, vd, vt, vl, st⟩ ⟨se', T', ti', sg', ⟨⟩, vd', vt', vl', st'⟩ l1 l2 h
  simp only [OwnerState.code, List.append_assoc, List.cons_append, List.nil_append] at h
  obtain ⟨rfl, k1⟩ := PF_list PF_seat _ _ _ _ h
  simp only [List.cons.injEq] at k1
  obtain ⟨rfl, k2⟩ := k1
  obtain ⟨rfl, k3⟩ := PF_opt PF_nat _ _ _ _ k2
  simp only [List.cons.injEq] at k3
  obtain ⟨h1, -, h2, h3, h4, k4⟩ := k3
  obtain ⟨rfl, rfl⟩ := PF_list PF_fixed _ _ _ _ k4
  rw [codeBool_inj h1, codeBool_inj h2, codeBool_inj h3, codeBool_inj h4]
  exact ⟨rfl, rfl⟩

theorem PF_body : PF Body.code := by
  intro a b l1 l2 h
  cases a <;> cases b <;>
    simp only [Body.code, List.cons_append, List.append_assoc, List.nil_append,
      List.cons.injEq, true_and] at h
  all_goals first
    | (exact absurd h.1 (by decide))
    | skip
  case none.none => exact ⟨rfl, h⟩
  case right.right r r' =>
    obtain ⟨rfl, h'⟩ := PF_right _ _ _ _ h; exact ⟨rfl, h'⟩
  case row.row v d v' d' =>
    obtain ⟨rfl, k1⟩ := PF_rowval _ _ _ _ h
    obtain ⟨rfl, k2⟩ := PF_opt PF_nat _ _ _ _ k1
    exact ⟨rfl, k2⟩
  case distances.distances b a l b' a' l' =>
    obtain ⟨rfl, rfl, rfl, h'⟩ := h; exact ⟨rfl, h'⟩
  case owners.owners os os' =>
    obtain ⟨rfl, h'⟩ := PF_os _ _ _ _ h; exact ⟨rfl, h'⟩
  case rule.rule r r' =>
    obtain ⟨rfl, h'⟩ := PF_rule _ _ _ _ h; exact ⟨rfl, h'⟩
  case num.num n n' =>
    obtain ⟨rfl, h'⟩ := h; exact ⟨rfl, h'⟩
  case person.person n n' =>
    obtain ⟨rfl, h'⟩ := h; exact ⟨rfl, h'⟩
  case piece.piece k k' =>
    obtain ⟨hk, h'⟩ := h; exact ⟨by rw [(kind_code_iff k k').1 hk], h'⟩
  case voiceFor.voiceFor d u d' u' =>
    rcases d with ⟨d⟩; rcases d' with ⟨d'⟩
    obtain ⟨rfl, k1⟩ := PF_list PF_nat _ _ _ _ h
    obtain ⟨rfl, k2⟩ := PF_opt PF_id _ _ _ _ k1
    exact ⟨rfl, k2⟩

theorem PF_start : PF (StartOf.code) := by
  rintro ⟨i, k, ho, p, sl, sr, hg, rp⟩ ⟨i', k', ho', p', sl', sr', hg', rp'⟩ l1 l2 H
  simp only [StartOf.code, List.append_assoc, List.cons_append, List.nil_append] at H
  obtain ⟨rfl, H1⟩ := PF_id _ _ _ _ H
  simp only [List.cons.injEq] at H1
  obtain ⟨hk, H2⟩ := H1
  obtain ⟨rfl, H3⟩ := PF_party _ _ _ _ H2
  obtain ⟨rfl, H4⟩ := PF_body _ _ _ _ H3
  obtain ⟨rfl, H5⟩ := PF_opt PF_pair _ _ _ _ H4
  obtain ⟨rfl, H6⟩ := PF_opt PF_id _ _ _ _ H5
  simp only [List.cons.injEq] at H6
  obtain ⟨hh, H7⟩ := H6
  obtain ⟨rfl, rfl⟩ := PF_opt PF_id _ _ _ _ H7
  rw [(kind_code_iff k k').1 hk, codeBool_inj hh]
  exact ⟨rfl, rfl⟩

/-- `Content.code` is one-to-one (the core's comment at `Content.code`: "a
theorem that this file does not prove"). -/
theorem content_inj {a b : Content} (h : a.code = b.code) : a = b := by
  rcases a with ⟨p, s, e⟩
  rcases b with ⟨p', s', e'⟩
  simp only [Content.code, List.append_assoc] at h
  obtain ⟨rfl, k1⟩ := PF_place _ _ _ _ h
  obtain ⟨rfl, k2⟩ := PF_list PF_start _ _ _ _ k1
  obtain ⟨rfl, -⟩ := PF_list PF_id e e' [] [] (by simpa using k2)
  rfl

theorem exact_cover (t : Table) (r : Right) (x y : Act)
    (hr : r.covers = Covers.act (contentOf (t.idsOf x))) :
    r.reaches (t.idsOf y) = true ↔ contentOf (t.idsOf y) = contentOf (t.idsOf x) := by
  unfold Right.reaches
  rw [hr]
  simp only [Covers.act, Content.digest, beq_iff_eq, Digest.mk.injEq]
  exact ⟨content_inj, fun h => by rw [h]⟩

/-! ## Clause 2: what one permission gives -/

theorem clause2 (it : Item) (pl : Place) (q : Right) (hk : it.kind ≠ .ownership) :
    rightOn it pl = some q ↔
      ((it.kind = .given ∨ it.kind = .lent) ∧ it.payload = .body (.right q) ∧
        pl = .part q.part) := by
  cases pl with
  | part p =>
    unfold rightOn
    have h1 : (it.kind == .ownership) = false := by simpa using hk
    simp only [h1, Bool.false_eq_true, ite_false]
    by_cases h2 : (it.kind == .given || it.kind == .lent) = true
    · rw [if_pos h2]
      have h2' : it.kind = .given ∨ it.kind = .lent := by simpa using h2
      simp only [h2', true_and]
      cases hp : it.payload with
      | names c u => simp
      | body b =>
        cases b with
        | right r =>
          by_cases h3 : r.part = p
          · subst h3
            simp only [beq_self_eq_true, ite_true, Option.some.injEq, Payload.body.injEq,
              Body.right.injEq, Place.part.injEq]
            constructor
            · rintro rfl; exact ⟨rfl, rfl⟩
            · rintro ⟨rfl, -⟩; rfl
          · have h4 : (r.part == p) = false := by simpa using h3
            simp only [h4, Bool.false_eq_true, ite_false, reduceCtorEq, false_iff,
              Payload.body.injEq, Body.right.injEq, Place.part.injEq, not_and]
            rintro rfl h; exact h3 h.symm
        | _ => simp
    · rw [if_neg h2]
      have : ¬ (it.kind = .given ∨ it.kind = .lent) := by simpa using h2
      simp [this]
  | _ => simp [rightOn]

/-! ## Clause 1: a give or a lend sits on its right's part, in a reached state -/

theorem meet_part (r x : Right) : (r.meet x).part = r.part := by
  rcases r with ⟨c, s, w, g⟩
  rcases x with ⟨d, s', w', g'⟩
  cases c <;> cases d <;>
    simp [Right.meet, Covers.meet, Covers.within, Right.part, Covers.partOf] <;> split <;>
    simp_all <;> grind

theorem fold_part {α : Type} {f : Right → α → Right} (hf : ∀ acc j, (f acc j).part = acc.part) :
    ∀ (l : List α) (init : Right), (l.foldl f init).part = init.part := by
  intro l
  induction l with
  | nil => intro init; rfl
  | cons j js ih => intro init; simp only [List.foldl_cons, ih, hf]

theorem narrowedTo_part (started : List Item) (it : Item) (r : Right) :
    (narrowedTo started it r).part = r.part := by
  unfold narrowedTo
  apply fold_part
  intro acc n
  split
  · exact meet_part _ _
  · rfl

theorem rightNow_place {started : List Item} {it : Item} {pl : Place} {s : Right}
    (h : rightNow started it pl = some s) : pl = .part s.part := by
  unfold rightNow at h
  obtain ⟨r, hr, hs⟩ := Option.map_eq_some_iff.1 h
  rw [← hs, fold_part]
  · rw [narrowedTo_part]; exact rightOn_part hr
  · intro acc j
    split
    · split
      · exact meet_part _ _
      · rfl
    · rfl

theorem cs_given : codeStarter Table.v5 .given (Table.v5.entry .given).startedBy = .give := by decide
theorem cs_lent : codeStarter Table.v5 .lent (Table.v5.entry .lent).startedBy = .lend := by decide

theorem start_part {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {q : Right} {ln : LineOf}
    (h : starterOk Table.v5 a started sent ended now si st outside roots ln = true)
    (hk : st.kind = .given ∨ st.kind = .lent) (hp : st.payload = .body (.right q)) :
    a.place = .part q.part := by
  unfold starterOk at h
  rcases hk with hk | hk <;> rw [hk] at h
  · simp only [cs_given, hp] at h
    split at h
    · rename_i n r it s hhold hpay hit hs
      simp only [Payload.body.injEq, Body.right.injEq] at hpay
      subst hpay
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      have hpl := rightNow_place hs
      simp only [Bool.and_eq_true] at h
      have hw := h.1.1.2
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    · rename_i r it s hhold hpay hit hs
      simp only [Payload.body.injEq, Body.right.injEq] at hpay
      subst hpay
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      have hpl := rightNow_place hs
      simp only [Bool.and_eq_true] at h
      have hw := h.1.2
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    · simp at h
  · simp only [cs_lent, hp] at h
    split at h
    · rename_i r it s hpay hit hs
      simp only [Payload.body.injEq, Body.right.injEq] at hpay
      subst hpay
      rw [hit] at hs
      simp only [Option.bind_some] at hs
      have hpl := rightNow_place hs
      simp only [Bool.and_eq_true] at h
      have hw := h.1.1.2
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    all_goals first | (simp at h; done) | simp_all

def PartP (s : State) : Prop := ∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) →
  ∀ q, it.payload = .body (.right q) → it.place = .part q.part

theorem PartP_step (b : BaseRecord) (l : Line) (a : Act) (h : PartP l.state) :
    PartP (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk q hq
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk q hq
    · have hsb := Backed_starts (judge_taken_backed hj) st hst
      have hso := startBacked_starterOk hsb
      subst hts
      rw [hpl]
      exact start_part hso hk hq

theorem PartP_reached : ∀ s, Reached Table.v5 s → PartP s :=
  Reached.reached_of_step (t := Table.v5) (P := PartP)
    (fun it hn => by simp at hn)
    (fun _ it hn => by simp at hn)
    (fun b l a h => PartP_step b l a h)

theorem aPermissionIsOnOnePartAndGivesWhatItSays :
    Machine.Laws.aPermissionIsOnOnePartAndGivesWhatItSays :=
  ⟨fun s hs => PartP_reached s hs, clause2, exact_cover⟩

end Machine.Proofs.Ed4.E_PermissionsB

/-! ## Proved false on the frozen core (D6): histories on the machine begun empty

Owner 1 makes lane 5 and gives everyone see and give (or write) on part 5; a
person who holds only what everyone holds stands on it (`stood`, `Item.heldBy`). -/

namespace Machine.Proofs.Ed4.E_PermissionsF

open Machine Machine.Laws Machine.ReachedExamples

def lid (v : Nat) : ActId := .picked (.person 1) 5 v
def pid (v : Nat) : ActId := .picked (.person 4) 5 v
def S : Id := ⟨lid 10, 1⟩
def G : Id := ⟨lid 20, 0⟩

def mkL : Act := mk5 (pers 1) 10 1 4

def giveAllW : Act :=
  { id := lid 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨lid 20, 0⟩, kind := .given, holder := .everyone,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some S }],
    standsOn := [S] }

def rowSt : Start :=
  { id := ⟨pid 60, 0⟩, kind := .row, holder := .person 4,
    payload := .body (.row (.value 1)), slot := some (0, 0), src := some G }

/-- Person 4 writes a row on the write that everyone holds. -/
def row4 : Act :=
  { id := pid 60, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [rowSt], standsOn := [G] }

def hist : List Arrival := [mkL, giveAllW].map (.lane 5)
def b : BaseRecord := (wE Table.v5 hist).base.2
def l : Line := laneE Table.v5 hist

theorem reached : ReachedLane Table.v5 b l :=
  ⟨wE Table.v5 hist, 5, ⟨[5], firstActs ++ hist, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem next : nextActAt Table.v5 b l row4 :=
  Or.inr ⟨reached, by decide +kernel⟩

theorem taken : judge Table.v5 b l.state row4 = .taken := by decide +kernel

theorem hG : ∀ it ∈ l.state.started, it.id = G → it.holder = .everyone := by
  have h : (l.state.started.all (fun it => it.id != G || it.holder == .everyone)) = true := by
    decide +kernel
  intro it hit hid
  have := List.all_eq_true.1 h it hit
  simpa [hid] using this

theorem hGfound : (find l.state.started G).isSome = true := by decide +kernel

/-- Law 29 with 59, D6: `aWriteNeedsTheRightToWrite` asks the right's holder to be the
sender, while the core's `stood` takes a right everyone holds. Person 4 writes a row on
the write owner 1 gave everyone: taken at a reached line, and no item of person 4's is
its source. Cause: new (not on the map): the statement's `it.holder = a.sender.who`
should be `it.heldBy a.sender.who = true`, as `passingARightToAPersonNeedsTheRightToGive`
reads it. Reached by one person and her agents: no (a second person who owns nothing
writes). -/
theorem aWriteNeedsTheRightToWrite_false : ¬ Machine.Laws.aWriteNeedsTheRightToWrite := by
  intro h
  have := h b l row4 next taken rowSt (by simp [row4]) rfl
  rcases this with ⟨it, q, hm, hsrc, -, hh, -⟩ | ⟨i, hsrc, -, hnone, -⟩
  · have hid : it.id = G := (Option.some.inj hsrc).symm
    have := hG it hm hid
    rw [this] at hh
    cases hh
  · have : i = G := Option.some.inj hsrc.symm
    subst this
    have h2 := hGfound
    rw [hnone] at h2
    cases h2

end Machine.Proofs.Ed4.E_PermissionsF
