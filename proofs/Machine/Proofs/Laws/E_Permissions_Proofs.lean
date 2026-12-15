import Machine.Laws.E_Permissions
import Machine.LawsPairs.E_Permissions

/-!
# Section E (Permissions): proofs against the frozen core d7a609cc

Proved: `anOwnershipIsEndedOnlyByAnOwnerAct`, `eachOfTheFourCanEndAPermission`,
`aPermissionKeepsWhoGaveItAndWhatFrom`.
Proved false: `aPermissionIsSeenByTheSameFour`, `whoMaySee`,
`aNarrowingKeepsTheIdAndCapsWhatWasLent` (each `_false`), and one the mend
had not named: `agentsRunsAndReactionsOnlyBorrow_false` (a maker for an agent
is taken in the base). No unproved step, no `native_decide`: the concrete facts are
by `decide +kernel`.
-/

open Machine Machine.Pairs Machine.LawsPairs

namespace Machine.Proofs.E


def narrowTo (id : Id) (s : Sender) (src : Id) (holder : Party) (r : Right) (on : List Id := []) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }
def full5 : Right := ⟨5, true, true, true⟩
def seeOnly : Right := ⟨5, true, false, false⟩
def wOnly : Right := ⟨5, false, true, false⟩

def hDead : List Act := [g1, g2, g3, endOf 311 (me 4) (.part 5) [302] [301]]
def lDead : Line := lineOf hDead
def i303 : Item := (lDead.state.started.filter (fun it => it.id == 303)).headD (Item.ownership ⟨101, 1, 1⟩)

def i301 : Item := (lDead.state.started.filter (fun it => it.id == 301)).headD (Item.ownership ⟨101, 1, 1⟩)

theorem aPermissionIsSeenByTheSameFour_false :
    ¬ Machine.Laws.aPermissionIsSeenByTheSameFour := by
  intro h
  have h1 := (h lDead (.agent 9) i303).1 (by decide +kernel)
  obtain ⟨_, _, h2⟩ := h1
  have hanc : (ancestors lDead.state.started true (lDead.state.started.length + 1) i303.id) = [302, 301] := by
    decide +kernel
  rcases h2 with h2 | ⟨hh, _⟩ | ⟨j, hj, hs, x, hx, hxh⟩ | ⟨o, ho, hok, hoh, hon⟩
  · exact absurd h2 (by decide +kernel)
  · exact absurd hh (by decide +kernel)
  · rw [hanc] at hj
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hj
    rcases hj with rfl | rfl
    · exact absurd hs (by decide +kernel)
    · have : find lDead.state.started 301 = some i301 := by decide +kernel
      rw [this] at hx
      cases hx
      exact absurd hxh (by decide +kernel)
  · have : ∀ o ∈ lDead.state.started, o.kind = .ownership → o.holder ≠ .agent 9 := by decide +kernel
    exact this o ho hok hoh

/-- A gives D full on part 5; A narrows it to write only; D narrows it back to full. -/
def hWide : List Act :=
  [g1, narrowTo 350 (me 1) 301 (.person 4) wOnly [101], narrowTo 351 (me 4) 301 (.person 4) full5 [301]]
def sWide : State := stateOf hWide
def n350 : Item := (sWide.started.filter (fun it => it.id == 350)).headD (Item.ownership ⟨101, 1, 1⟩)


/-- A gives D see on the one exact act `eActA` (the pairs' refused half of
`whoMaySee`): the frozen core lets her see the whole part 5, though no right of
hers covers the whole part. The run's first counterexample (`hWide`, a later
narrowing widening back) is kept above. -/
def sExact : State := stateOf [eGiveExactSee]

theorem whoMaySee_false : ¬ Machine.Laws.whoMaySee := by
  intro h
  have h1 := (h sExact (.person 4) (.part 5)).1 (by decide +kernel)
  obtain ⟨it, hit, hh, _, q, hq, _, hcov, _⟩ := h1
  have hall : ∀ it ∈ sExact.started, it.holder = .person 4 →
      (rightOn it (.part 5)).all (fun q => decide (q.covers = .part q.part) = false) = true := by
    decide +kernel
  have := hall it hit hh
  rw [hq] at this
  simp [hcov] at this

/-- A gives D full; A narrows to see only; D narrows back to full (taken: the latest wins). -/
def hN : List Act := [g1, narrowTo 350 (me 1) 301 (.person 4) seeOnly [101]]
def sN : State := stateOf hN
def aN : Act := narrowTo 351 (me 4) 301 (.person 4) full5 [301]
def stN : Start :=
  { id := 351, kind := .narrowing, holder := .person 4, payload := .body (.right full5), src := some 301 }
def i301' : Item := (sN.started.filter (fun it => it.id == 301)).headD (Item.ownership ⟨101, 1, 1⟩)


/-- A narrows D's full 301 on part 5 to the one exact act `eActA` (the pairs'
refused half of `aNarrowingKeepsTheIdAndCapsWhatWasLent`): taken, and 301 then
still covers the whole part, because `Right.meet` keeps the first cover. The
run's first counterexample (`hN`, `aN`: a later narrowing widening back) is kept
above. -/
def qA : Right := ⟨Covers.act (contentOf eActA), true, true, false⟩
def sA : State := stateOf [g1]
def stA : Start :=
  { id := 380, kind := .narrowing, holder := .person 4, payload := .body (.right qA), src := some 301 }
def yA : Item := (sA.started.filter (fun it => it.id == 301)).headD (Item.ownership ⟨101, 1, 1⟩)
def xA : Item := ((step Table.v3 b0 sA eNarrowToA).1.started.filter (fun it => it.id == 301)).headD
  (Item.ownership ⟨101, 1, 1⟩)
def rA : Right := (rightNow (step Table.v3 b0 sA eNarrowToA).1.started xA (.part 5)).getD full5

theorem aNarrowingKeepsTheIdAndCapsWhatWasLent_false :
    ¬ Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent := by
  intro h
  have h4 := (h b0 sA eNarrowToA stA 301 yA qA (by decide +kernel) (List.mem_singleton.2 rfl)
    (by decide +kernel) rfl rfl (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)).2.2.2
    xA (by decide +kernel) (Or.inl (by decide +kernel)) (.part 5) rA (by decide +kernel)
  exact absurd h4.2.2.2 (by decide +kernel)

def agentMaker1 : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1,
    starts := [{ id := 641, kind := .maker, holder := .agent 9, payload := .body .none }],
    standsOn := [101] }

def stMaker : Start := { id := 641, kind := .maker, holder := .agent 9, payload := .body .none }

example : judge Table.v3 [policyOf aBase3] aBase3 agentMaker1 = .taken := by decide +kernel

theorem agentsRunsAndReactionsOnlyBorrow_false :
    ¬ Machine.Laws.agentsRunsAndReactionsOnlyBorrow := by
  intro h
  have := (h [policyOf aBase3] aBase3 agentMaker1 (by decide +kernel) stMaker
    (by simp [agentMaker1, stMaker])).1 (Or.inr (Or.inr (Or.inr rfl)))
  exact absurd this (by decide +kernel)


theorem judge_backed {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    ∃ si outside, liveWith t.staleInLive a s.started s.ended outside = true ∧
      Backed a s.started s.sent s.ended (judgingPoint t s a) si t outside = true := by
  unfold judge at h
  dsimp only at h
  generalize (if t.lanesAreMade = true then draftStanding (base.at (judgingPoint t s a).base) s a
    else []) = outside at h
  generalize (base.at (if t.signInAtJudging = true then (judgingPoint t s a).base
    else a.stamp.base)).toSignIns = si at h
  refine ⟨si, outside, ?_⟩
  by_cases h1 : (!liveWith t.staleInLive a s.started s.ended outside ||
      (t.hiddenIsMissing && !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)))) = true
  · rw [if_pos h1] at h; cases h
  · rw [if_neg h1] at h
    by_cases h2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a) si t outside) = true
    · rw [if_pos h2] at h; cases h
    · simp only [Bool.not_eq_true, Bool.or_eq_false_iff, Bool.not_eq_false] at h1 h2
      exact ⟨by simpa using h1.1, by simpa using h2⟩

theorem backed_ends {a : Act} {started sent ended now si t outside}
    (h : Backed a started sent ended now si t outside = true) :
    ∀ e ∈ a.ends, endBacked t a started sent ended now e = true := by
  unfold Backed at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact h.2

theorem backed_starts {a : Act} {started sent ended now si t outside}
    (h : Backed a started sent ended now si t outside = true) :
    ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside = true := by
  unfold Backed at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact h.1.2

theorem v3_tInCode : Table.v3.tInCode = true := by decide
theorem v3_notPiece : ∀ k : Kind, (k = .given ∨ k = .lent ∨ k = .ownership) → isPiece Table.v3 k = false := by
  intro k hk; rcases hk with rfl | rfl | rfl <;> decide
theorem codeEnders_eq (it : Item) (who : Party) (hk : it.kind = .given ∨ it.kind = .lent ∨ it.kind = .ownership) :
    codeEnders Table.v3 it who = (Table.v3.entry it.kind).endedBy := by
  have h1 := v3_notPiece _ hk
  have h2 : (it.kind == .key) = false := by rcases hk with h | h | h <;> simp [h]
  have h3 : (it.kind == .lane) = false := by rcases hk with h | h | h <;> simp [h]
  simp [codeEnders, v3_tInCode, h1, h2, h3]
example : Table.v3.ownerGive = .one := rfl
example : (Table.v3.entry .ownership).endedBy = [.ownerAct] := rfl

theorem v3_given_enders : (Table.v3.entry .given).endedBy = [.holder, .giverById, .oneOwner] := by decide
theorem v3_lent_enders : (Table.v3.entry .lent).endedBy = [.holder, .lenderAbove, .oneOwner] := by decide

theorem anOwnershipIsEndedOnlyByAnOwnerAct : Machine.Laws.anOwnershipIsEndedOnlyByAnOwnerAct := by
  intro base s a e it hj he hf hk
  obtain ⟨si, outside, -, hb⟩ := judge_backed hj
  have heb := backed_ends hb e he
  unfold endBacked at heb
  rw [hf] at heb
  simp only at heb
  have hen : (Table.v3.entry it.kind).endedBy = [.ownerAct] := by rw [hk]; rfl
  rw [codeEnders_eq it _ (Or.inr (Or.inr hk)), hen] at heb
  simp only [List.any_cons, List.any_nil, Bool.or_false] at heb
  obtain ⟨os, hos, h⟩ := (Option.any_eq_true _ _).1 heb
  refine ⟨os, hos, fun seat hseat hid => ?_⟩
  simp only [Bool.not_eq_true', List.any_eq_false, beq_iff_eq] at h
  exact h seat hseat hid

theorem find_of_distinct : ∀ (l : List Item), distinct (l.map (·.id)) = true →
    ∀ o ∈ l, find l o.id = some o := by
  intro l
  induction l with
  | nil => intro _ o ho; cases ho
  | cons x xs ih =>
    intro hd o ho
    simp only [List.map_cons, distinct, Bool.and_eq_true, Bool.not_eq_true'] at hd
    rcases List.mem_cons.1 ho with rfl | ho
    · simp [find, List.find?_cons]
    · have hne : x.id ≠ o.id := by
        intro h
        have : ((xs.map (·.id)).contains x.id) = true := by
          rw [List.contains_iff_mem]; exact List.mem_map.2 ⟨o, ho, h.symm⟩
        rw [hd.1] at this; cases this
      have := ih hd.2 o ho
      simp only [find] at this ⊢
      rw [List.find?_cons]
      have hb : (x.id == o.id) = false := by simpa using hne
      simp only [hb]
      exact this

theorem wellMade_distinct {s : State} (h : s.wellMade = true) : distinct (s.started.map (·.id)) = true := by
  unfold State.wellMade State.sound at h
  simp only [Bool.and_eq_true] at h
  exact h.1.1.1.1.1.1

theorem wellMade_shaped {s : State} (h : s.wellMade = true) : ∀ it ∈ s.started, it.shaped = true := by
  unfold State.wellMade at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact h.1.1.1.2

theorem ownsNow_of_ownsLive {s : State} {a : Act} (hw : s.wellMade = true) (h : ownsLive s a) :
    ownsNow a s.started = true := by
  obtain ⟨o, ho, hok, hoh, hon, -⟩ := h
  unfold ownsNow stood
  rw [List.any_eq_true]
  refine ⟨o, List.mem_filter.2 ⟨List.mem_filterMap.2 ⟨o.id, hon, find_of_distinct _ (wellMade_distinct hw) o ho⟩, by simp [hoh]⟩, by simp [hok]⟩

theorem given_hangs_false {s : State} (hw : s.wellMade = true) {it : Item} (hit : it ∈ s.started)
    (hk : it.kind = .given) : it.hangs = false := by
  have := wellMade_shaped hw it hit
  unfold Item.shaped at this
  rw [hk] at this
  have e : (Table.v3.entry .given).lasts = .once := by decide
  rw [e] at this
  simp at this
  exact this.1

theorem eachOfTheFourCanEndAPermission : Machine.Laws.eachOfTheFourCanEndAPermission := by
  intro s a sent now e it hw hf hk h
  unfold endBacked
  rw [hf]
  simp only
  rw [codeEnders_eq it _ (by rcases hk with h | h <;> simp [h])]
  have hv : (it.kind != .voice) = true := by rcases hk with hk | hk <;> simp [hk]
  rcases hk with hk | hk
  · rw [hk, v3_given_enders]
    simp only [List.any_cons, List.any_nil, Bool.or_false]
    rcases h with h | ⟨-, g, x, h1, h2, h3, h4, h5⟩ | ⟨j, hj, h2, h3, x, h4, h5⟩ | h
    · simp [h, hk]
    · simp [h1, h2, h3, h4, h5]
    · exfalso
      have hit : it ∈ s.started := by
        unfold find at hf; exact List.mem_of_find?_eq_some hf
      have hh := given_hangs_false hw hit hk
      have : ancestors s.started true (s.started.length + 1) e = [] := by
        unfold ancestors; rw [hf]; simp [hh]
      rw [this] at hj; cases hj
    · simp [ownsNow_of_ownsLive hw h]
  · rw [hk, v3_lent_enders]
    simp only [List.any_cons, List.any_nil, Bool.or_false]
    rcases h with h | ⟨hg, g, x, h1, h2, h3, h4, h5⟩ | ⟨j, hj, h2, h3, x, h4, h5⟩ | h
    · simp [h, hk]
    · rw [hk] at hg; cases hg
    · have : ((ancestors s.started true (s.started.length + 1) e).any (fun j =>
          a.standsOn.contains j && (find s.started j).any (fun x => x.holder == a.sender.who))) = true := by
        rw [List.any_eq_true]
        exact ⟨j, hj, by simp [h2, h4, h5]⟩
      rw [this]; simp
    · simp [ownsNow_of_ownsLive hw h]


theorem start_lasts {t : Table} {a : Act} {started sent ended now si st outside}
    (h : startBacked t a started sent ended now si st outside = true) :
    (match (t.entry st.kind).lasts with
   | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
   | .untilReplaced => !st.hangs && st.slot.isSome
   | _ => !st.hangs && st.slot.isNone) = true := by
  unfold startBacked at h
  simp only [Bool.and_eq_true] at h
  exact h.1.1.1.2

theorem aPermissionKeepsWhoGaveItAndWhatFrom : Machine.Laws.aPermissionKeepsWhoGaveItAndWhatFrom := by
  intro base s a hj st hst hk
  obtain ⟨si, outside, -, hb⟩ := judge_backed hj
  have hl := start_lasts (backed_starts hb st hst)
  have hstep : (step Table.v3 base s a).1 = s.take a (judgingPoint Table.v3 s a)
      (actRoot a s.started (base.at (judgingPoint Table.v3 s a).base).agents) := by
    unfold step; simp [hj]
  rw [hstep]
  refine ⟨_, List.mem_append_right _ (List.mem_map.2 ⟨st, hst, rfl⟩), rfl, ?_⟩
  rcases hk with hk | hk
  · have e : (Table.v3.entry .given).lasts = .once := by decide
    rw [hk, e] at hl
    simp at hl
    have hp : isPermission .given = true := rfl
    simp [hk, hp, hl.1, State.take]
  · have e : (Table.v3.entry .lent).lasts = .whileSource := by decide
    rw [hk, e] at hl
    simp at hl
    have hp : isPermission .lent = true := rfl
    simp [hk, hp, hl.1.1, State.take]

#print axioms aPermissionKeepsWhoGaveItAndWhatFrom
#print axioms whoMaySee_false
#print axioms aNarrowingKeepsTheIdAndCapsWhatWasLent_false
#print axioms eachOfTheFourCanEndAPermission

end Machine.Proofs.E
