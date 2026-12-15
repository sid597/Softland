import Machine.Proofs.Laws.E_Permissions_Proofs

/-!
# Section E (Permissions): proofs against the frozen core d7a609cc, second try

Takes the seven that `E_Permissions_Proofs.lean` left. Reuses its helpers.

Proved: `whoMayEndAPermissionMaySeeIt`, `aWriteNeedsTheRightToWrite`,
`anOwnerHoldsEveryPartOfHerLane`, `aPermissionIsOnOnePartAndGivesWhatItSays`.
Proved false: `passingARightToAPersonNeedsTheRightToGive`,
`aPermissionIsEndedByOneOfFour` (both on a history of a draft lane: `liveWith`
lets the agent stand on its lend in the lane after the lend has ended, because
the lend's id is also the id the base lists for its right to make lanes), and
`onlyAnOwnerSetsARuleALimitOrASetting` (on a state no history reaches: an
agent holds an ended ownership whose id is in `draftStanding`).
-/

open Machine Machine.Pairs Machine.LawsPairs Machine.Proofs.E

namespace Machine.Proofs.E2

/-! ## The judge of `Table.v3`, with what it stands on outside the lane kept -/

theorem judge_v3 {base : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v3 base s a = .taken) :
    liveWith Table.v3.staleInLive a s.started s.ended
        (draftStanding (base.at (judgingPoint Table.v3 s a).base) s a) = true ∧
      a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)) = true ∧
      ∃ si, Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) si Table.v3
        (draftStanding (base.at (judgingPoint Table.v3 s a).base) s a) = true := by
  unfold judge at h
  dsimp only at h
  have hl : Table.v3.lanesAreMade = true := rfl
  have hv : Table.v3.hiddenIsMissing = true := rfl
  rw [if_pos hl] at h
  generalize (base.at (if Table.v3.signInAtJudging = true then (judgingPoint Table.v3 s a).base
    else a.stamp.base)).toSignIns = si at h
  by_cases h1 : (!liveWith Table.v3.staleInLive a s.started s.ended
        (draftStanding (base.at (judgingPoint Table.v3 s a).base) s a) ||
      (Table.v3.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)))) = true
  · rw [if_pos h1] at h; cases h
  · rw [if_neg h1] at h
    by_cases h2 : (!Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) si Table.v3
        (draftStanding (base.at (judgingPoint Table.v3 s a).base) s a)) = true
    · rw [if_pos h2] at h; cases h
    · rw [hv] at h1
      simp only [Bool.not_eq_true, Bool.or_eq_false_iff, Bool.not_eq_false, Bool.true_and] at h1 h2
      exact ⟨by simpa using h1.1, by simpa using h1.2, si, by simpa using h2⟩

theorem mem_of_find {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it ∈ l := by
  unfold find at h; exact List.mem_of_find?_eq_some h

theorem bind_some' {α β : Type} {o : Option α} {f : α → Option β} {b : β}
    (h : o.bind f = some b) : ∃ x, o = some x ∧ f x = some b := by
  cases o with
  | none => cases h
  | some x => exact ⟨x, rfl, h⟩

theorem id_of_find {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it.id = e := by
  unfold find at h
  have := List.find?_some h
  simpa using this

/-! ## Proved -/

theorem whoMayEndAPermissionMaySeeIt : Machine.Laws.whoMayEndAPermissionMaySeeIt := by
  intro base l a e it _ hj he hf hk
  obtain ⟨-, hsee, -⟩ := judge_v3 hj
  have h1 := List.all_eq_true.1 hsee e he
  rw [hf] at h1
  simp only [Option.all_some] at h1
  have hk' : (it.kind == .given || it.kind == .lent || it.kind == .release) = true := by
    revert hk; cases it.kind <;> simp [Kind.isRight]
  unfold Line.rightsSeenBy
  simp only
  rw [List.mem_filter]
  refine ⟨mem_of_find hf, ?_⟩
  unfold seesItem at h1
  rw [if_pos hk'] at h1
  rw [hk', Bool.true_and]
  simp only [Bool.or_assoc] at h1 ⊢
  exact h1

theorem aWriteNeedsTheRightToWrite : Machine.Laws.aWriteNeedsTheRightToWrite := by
  intro base s a hj st hst hk
  obtain ⟨hlive, -, si, hb⟩ := judge_v3 hj
  generalize hout : draftStanding (base.at (judgingPoint Table.v3 s a).base) s a = outside at hlive hb
  have hsb := backed_starts hb st hst
  unfold startBacked at hsb
  have hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .write := by
    rw [hk]; decide
  simp only [hc, Bool.and_eq_true] at hsb
  have hw := hsb.2.1
  rw [Bool.or_eq_true] at hw
  rcases hw with hw | hw
  · obtain ⟨q, hq, hqw⟩ := (Option.any_eq_true _ _).1 hw
    obtain ⟨it, hit, hrn⟩ := bind_some' hq
    obtain ⟨i, hi, hfi⟩ := bind_some' hit
    have hmine := List.mem_of_find?_eq_some hfi
    have hidi : it.id = i := by simpa using List.find?_some hfi
    unfold stood at hmine
    obtain ⟨hmine, hhold⟩ := List.mem_filter.1 hmine
    obtain ⟨j, hj, hfj⟩ := List.mem_filterMap.1 hmine
    have hidj : it.id = j := id_of_find hfj
    have hj' : it.id ∈ a.standsOn := hidj ▸ hj
    simp only [Bool.and_eq_true] at hqw
    by_cases ho : outside.contains it.id = true
    · right
      exact ⟨it.id, by rw [hidi]; exact hi, List.contains_iff_mem.1 ho⟩
    · left
      unfold liveWith at hlive
      simp only [Bool.and_eq_true, List.all_eq_true] at hlive
      have := hlive.1.2 it.id hj'
      rw [Bool.or_eq_true] at this
      rcases this with h | h
      · exact absurd h ho
      · simp only [Bool.and_eq_true] at h
        exact ⟨it, q, mem_of_find hfj, by rw [hidi]; exact hi, hj', by simpa using hhold, h.1,
          hrn, hqw.1, hqw.2⟩
  · obtain ⟨i, hi, hc⟩ := (Option.any_eq_true _ _).1 hw
    right
    exact ⟨i, hi, List.contains_iff_mem.1 hc⟩

theorem ownership_shape {s : State} (hw : s.wellMade = true) {o : Item} (ho : o ∈ s.started)
    (hk : o.kind = .ownership) : o.hangs = false ∧ o.slot = none := by
  have := wellMade_shaped hw o ho
  unfold Item.shaped at this
  rw [hk] at this
  have e : (Table.v3.entry .ownership).lasts = .once := by decide
  rw [e] at this
  simp at this
  exact this

theorem anOwnerHoldsEveryPartOfHerLane : Machine.Laws.anOwnerHoldsEveryPartOfHerLane := by
  refine ⟨rfl, ?_⟩
  intro l o p n hw ho hok hoh hst hnar
  have hfind := find_of_distinct _ (wellMade_distinct hw) o ho
  obtain ⟨hhang, hslot⟩ := ownership_shape hw ho hok
  have hro : rightOn o (.part n) = some ⟨n, true, true, true⟩ := by simp [rightOn, hok]
  have hanc : ancestors l.state.started true (l.state.started.length + 1) o.id = [] := by
    unfold ancestors; rw [hfind]; simp [hhang]
  have hnt : narrowedTo l.state.started o ⟨n, true, true, true⟩ = ⟨n, true, true, true⟩ := by
    unfold narrowedTo
    have : l.state.started.filter (fun x => x.kind == .narrowing && x.src == some o.id) = [] := by
      rw [List.filter_eq_nil_iff]
      intro x hx
      have := hnar x hx
      by_cases hxk : x.kind = .narrowing
      · simp [hxk, this hxk]
      · simp [hxk]
    rw [this]; rfl
  have hrn : rightNow l.state.started o (.part n) = some ⟨n, true, true, true⟩ := by
    unfold rightNow; rw [hro, hanc]; simp [hnt]
  have hne : l.state.ended.contains o.id = false := by
    unfold stands at hst
    rw [hfind] at hst
    simp only [hslot, Option.isSome_none, Bool.false_eq_true, ite_false] at hst
    unfold chainLive at hst
    rw [hfind] at hst
    simp only [Bool.and_eq_true] at hst
    simpa using hst.1
  refine ⟨hro, ?_, ?_⟩
  · unfold maySee
    rw [List.any_eq_true]
    exact ⟨o, ho, by simp [hoh, hrn, hst]⟩
  · intro it hit hk
    unfold Line.rightsSeenBy
    simp only
    rw [List.mem_filter]
    refine ⟨hit, ?_⟩
    have howner : l.state.started.any (fun it => it.kind == .ownership && it.holder == .person p &&
        !l.state.ended.contains it.id) = true := by
      have hne' : o.id ∉ l.state.ended := by simpa using hne
      rw [List.any_eq_true]; exact ⟨o, ho, by simp [hok, hoh, hne']⟩
    rw [howner]
    rcases hk with h | h | h <;> simp [h]

/-! ## Proved false: a draft lane in which agent 9 holds the lend 77, which is
also the id the base lists for its right to make lanes. D (person 4) makes
the lane through agent 9 (agent 9 makes it), lends 77 to agent 9 from her
ownership 11, agent 9 lends 78 from it to C (person 3), and D ends 77. -/

def dBase : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)] }]
def hD : List Act := [make 10 (agent 9) 4, lend 77 (me 4) 11 (.agent 9) full5,
  lend 78 (agent 9) 77 (.person 3) full5, endOf 79 (me 4) (.part 5) [77] [11]]
def sD : State := (run .v3 dBase {} hD).state

example : verdicts .v3 dBase {} hD = [.taken, .taken, .taken, .taken] := by decide +kernel

/-- After 77 has ended, agent 9 lends from it to C again. -/
def aL : Act := lend 80 (agent 9) 77 (.person 3) full5
def stL : Start :=
  { id := 80, kind := .lent, holder := .person 3, payload := .body (.right full5),
    src := some 77, hangs := true }

theorem passingARightToAPersonNeedsTheRightToGive_false :
    ¬ Machine.Laws.passingARightToAPersonNeedsTheRightToGive := by
  intro h
  obtain ⟨it, q, -, hsrc, -, -, hs, -, -⟩ :=
    h dBase sD aL (by decide +kernel) stL (by simp [aL, lend, stL]) (Or.inr rfl) (by decide +kernel)
  have hid : it.id = 77 := by
    simp only [stL, Option.some.injEq] at hsrc; exact hsrc.symm
  rw [hid] at hs
  exact absurd hs (by decide +kernel)

/-- After 77 has ended, agent 9 ends 78, standing on 77. -/
def aE : Act := endOf 81 (agent 9) (.part 5) [78] [77]
def i78 : Item := (sD.started.filter (fun it => it.id == 78)).headD (Item.ownership ⟨101, 1, 1⟩)

theorem aPermissionIsEndedByOneOfFour_false :
    ¬ Machine.Laws.aPermissionIsEndedByOneOfFour := by
  intro h
  have hanc : ancestors sD.started true (sD.started.length + 1) 78 = [77, 11] := by
    decide +kernel
  rcases h dBase sD aE 78 i78 (by decide +kernel) (by simp [aE, endOf]) (by decide +kernel)
      (by decide +kernel) with
    h1 | ⟨hg, -⟩ | ⟨j, hj, hjs, hjst, -⟩ | ⟨o, ho, hok, hoh, -⟩
  · exact absurd h1 (by decide +kernel)
  · exact absurd hg (by decide +kernel)
  · rw [hanc] at hj
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hj
    rcases hj with rfl | rfl
    · exact absurd hjst (by decide +kernel)
    · exact absurd hjs (by decide +kernel)
  · have : ∀ o ∈ sD.started, o.kind = .ownership → o.holder ≠ .agent 9 := by decide +kernel
    exact this o ho hok hoh

/-! ## Proved false on a state no history reaches: the agent that made the
draft lane holds its ownership 11, which is ended, and 11 is the id the base
lists for the agent's right to make lanes. The agent sets a rule standing on
11. -/

def dBase2 : BaseRecord := [{ pol0 with makers := [(11, .agent 9, 4)] }]
def s0D : State := (run .v3 dBase2 {} [make 10 (agent 9) 4]).state
def sO : State :=
  { s0D with started := s0D.started.map (fun it =>
      if it.id == 11 then { it with holder := .agent 9 } else it), ended := [11] }
def aR : Act := control 90 (agent 9) 11 5 .rule (.rule (.valueAtMost 1))
def stR : Start :=
  { id := 90, kind := .rule, holder := .agent 9, payload := .body (.rule (.valueAtMost 1)),
    slot := some (0, 0) }

theorem onlyAnOwnerSetsARuleALimitOrASetting_false :
    ¬ Machine.Laws.onlyAnOwnerSetsARuleALimitOrASetting := by
  intro h
  obtain ⟨o, ho, hok, -, -, hst⟩ :=
    h.2 dBase2 sO aR (by decide +kernel) stR (by simp [aR, Pairs.control, stR, Pairs.agent]) (Or.inl rfl)
  have : ∀ o ∈ sO.started, o.kind = .ownership → stands sO.started sO.ended o.id = false := by
    decide +kernel
  rw [this o ho hok] at hst
  cases hst

/-! ## A give or a lend sits on the part its right is on, in every state reached -/

theorem rightOn_place {it : Item} {pl : Place} {r : Right} (h : rightOn it pl = some r) :
    pl = .part r.part := by
  cases pl with
  | part p =>
    unfold rightOn at h
    dsimp only at h
    by_cases h1 : (it.kind == .ownership) = true
    · rw [if_pos h1] at h; cases h; rfl
    · rw [if_neg h1] at h
      by_cases h2 : (it.kind == .given || it.kind == .lent) = true
      · rw [if_pos h2] at h
        split at h
        · rename_i x _
          by_cases h3 : (x.part == p) = true
          · rw [if_pos h3] at h; cases h; simp at h3; rw [h3]
          · rw [if_neg h3] at h; cases h
        · cases h
      · rw [if_neg h2] at h; cases h
  | _ => simp [rightOn] at h

theorem narrowedTo_part (started : List Item) (it : Item) (r : Right) :
    (narrowedTo started it r).part = r.part := by
  unfold narrowedTo; split
  · split <;> rfl
  · rfl

theorem fold_part' {f : Right → Id → Right} (hf : ∀ acc j, (f acc j).part = acc.part) :
    ∀ (l : List Id) (init : Right), (l.foldl f init).part = init.part := by
  intro l
  induction l with
  | nil => intro init; rfl
  | cons j js ih => intro init; simp only [List.foldl_cons, ih, hf]

theorem rightNow_place {started : List Item} {it : Item} {pl : Place} {s : Right}
    (h : rightNow started it pl = some s) : pl = .part s.part := by
  unfold rightNow at h
  obtain ⟨r, hr, hs⟩ := Option.map_eq_some_iff.1 h
  rw [← hs, fold_part']
  · rw [narrowedTo_part]; exact rightOn_place hr
  · intro acc j; split
    · split <;> rfl
    · rfl

theorem start_part {a : Act} {started sent ended now si st outside} {q : Right}
    (h : startBacked Table.v3 a started sent ended now si st outside = true)
    (hk : st.kind = .given ∨ st.kind = .lent) (hp : st.payload = .body (.right q)) :
    a.place = .part q.part := by
  unfold startBacked at h
  rcases hk with hk | hk
  · have hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .give := by
      rw [hk]; decide
    simp only [hc, Bool.and_eq_true] at h
    have h2 := h.2
    rw [hp] at h2
    split at h2
    · rename_i n r it s h1 hr h3 hs
      obtain ⟨_, _, hrn⟩ := bind_some' hs
      have hpl := rightNow_place hrn
      simp only [Payload.body.injEq, Body.right.injEq] at hr
      subst hr
      simp only [Bool.and_eq_true] at h2
      have hw := h2.1.1.2
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    · simp at h2
  · have hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .lend := by
      rw [hk]; decide
    simp only [hc, Bool.and_eq_true] at h
    have h2 := h.2
    rw [hp] at h2
    split at h2
    · rename_i r it s hr h3 hs
      obtain ⟨_, _, hrn⟩ := bind_some' hs
      have hpl := rightNow_place hrn
      simp only [Payload.body.injEq, Body.right.injEq] at hr
      subst hr
      simp only [Bool.and_eq_true] at h2
      have hw := h2.1.1
      unfold Right.within at hw
      simp only [Bool.and_eq_true, beq_iff_eq] at hw
      rw [hpl, hw.1.1.1.1]
    · rename_i hr _; cases hr
    · simp at h2

def PartP (s : State) : Prop := ∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) →
  ∀ q, it.payload = .body (.right q) → it.place = .part q.part

theorem take_P {base : BaseRecord} {s : State} {a : Act} (hP : PartP s)
    (hj : judge Table.v3 base s a = .taken) (now : Stamp) (root : Party) : PartP (s.take a now root) := by
  obtain ⟨si, outside, -, hb⟩ := judge_backed hj
  intro it hit hk q hq
  simp only [State.take, List.mem_append, List.mem_map] at hit
  rcases hit with hit | ⟨st, hst, rfl⟩
  · exact hP it hit hk q hq
  · exact start_part (backed_starts hb st hst) hk hq

theorem answer_taken {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v3 base a = .judged .taken) : judge Table.v3 base l.state a = .taken := by
  unfold Line.answer at h
  have h1 : Table.v3.idsOnce = true := rfl
  rw [h1] at h
  simp only [Bool.not_true, Bool.false_eq_true, ite_false] at h
  split at h
  · cases h
  · split at h
    · split at h <;> cases h
    · split at h
      · cases h
      · injection h

theorem lstep_P {base : BaseRecord} {l : Line} {a : Act} (hP : PartP l.state) :
    PartP (Line.step Table.v3 base l a).state := by
  unfold Line.step
  split
  · rename_i v hv
    dsimp only
    split
    · rename_i hvt
      have : v = .taken := by simpa using hvt
      subst this
      exact take_P hP (answer_taken hv) _ _
    · exact hP
  · exact hP

theorem run_P (base : BaseRecord) : ∀ (h : List Act) (l : Line), PartP l.state →
    PartP (h.foldl (Line.step Table.v3 base) l).state := by
  intro h; induction h with
  | nil => intro l hl; exact hl
  | cons a as ih => intro l hl; exact ih _ (lstep_P hl)

theorem runBase_P : ∀ (h : List Act) (x : Line × BaseRecord), PartP x.1.state →
    PartP (h.foldl (baseStep Table.v3) x).1.state := by
  intro h; induction h with
  | nil => intro x hx; exact hx
  | cons a as ih => intro x hx; apply ih; unfold baseStep; dsimp only; exact lstep_P hx

theorem aPermissionIsOnOnePartAndGivesWhatItSays :
    Machine.Laws.aPermissionIsOnOnePartAndGivesWhatItSays := by
  refine ⟨fun s hs => ⟨fun base h => by unfold run; exact run_P base h ⟨s, []⟩ hs,
    fun h => by unfold runBase; exact runBase_P h _ hs⟩, ?_⟩
  intro it pl q hk
  constructor
  · intro h
    cases pl with
    | part p =>
      unfold rightOn at h
      dsimp only at h
      have hk1 : (it.kind == .ownership) = false := by simpa using hk
      rw [hk1] at h
      simp only [Bool.false_eq_true, ite_false] at h
      by_cases h2 : (it.kind == .given || it.kind == .lent) = true
      · rw [if_pos h2] at h
        split at h
        · rename_i r hpay
          by_cases h3 : (r.part == p) = true
          · rw [if_pos h3] at h; cases h
            simp only [beq_iff_eq] at h3
            refine ⟨by simpa using h2, hpay, by rw [h3]⟩
          · rw [if_neg h3] at h; cases h
        · cases h
      · rw [if_neg h2] at h; cases h
    | _ => simp [rightOn] at h
  · rintro ⟨hk2, hp, rfl⟩
    rcases hk2 with h | h <;> simp [rightOn, h, hp]

#print axioms whoMayEndAPermissionMaySeeIt
#print axioms aPermissionIsOnOnePartAndGivesWhatItSays
#print axioms aWriteNeedsTheRightToWrite
#print axioms anOwnerHoldsEveryPartOfHerLane
#print axioms passingARightToAPersonNeedsTheRightToGive_false
#print axioms aPermissionIsEndedByOneOfFour_false
#print axioms onlyAnOwnerSetsARuleALimitOrASetting_false

end Machine.Proofs.E2
