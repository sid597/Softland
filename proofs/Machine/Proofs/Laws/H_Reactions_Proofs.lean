import Machine.Proofs.Chains
import Machine.Proofs.ThirdPass
import Machine.Laws.H_Reactions
import Machine.LawsPairs.H_Reactions

/-!
# Section H (Reactions): proofs against the frozen core d7a609cc
-/

open Machine Machine.Pairs Machine.LawsPairs

namespace Machine.Proofs.H

/-! ## aPersonIsNeverHeldBack -/

abbrev v3NoCauses : Table := { Table.v3 with causes := false }

theorem caused_none {t : Table} {a : Act} {started : List Item} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) : caused t a started = true := by
  simp [caused, hc, hr]

theorem answers_N' (p : Nat) (x : Item) (stops : List FixedAct) :
    answers v3NoCauses p x stops = answers Table.v3 p x stops := rfl

theorem openChallengesBy_N (p : Nat) (stops : List FixedAct) :
    ∀ l, openChallengesBy v3NoCauses p stops l = openChallengesBy Table.v3 p stops l
  | [] => rfl
  | x :: xs => by simp only [openChallengesBy, answers_N', openChallengesBy_N p stops xs]

theorem timedOut_N : timedOut v3NoCauses = timedOut Table.v3 := by
  funext l sent timer now p
  simp only [timedOut, openChallengesBy_N]; try rfl

theorem bySilence_N : bySilence v3NoCauses = bySilence Table.v3 := by
  funext a l sent now os v; simp only [bySilence, timedOut_N]; try rfl

theorem tBacked_N : tBacked v3NoCauses = tBacked Table.v3 := by
  funext a l sent now; simp only [tBacked, bySilence_N]; try rfl

theorem endBacked_N : endBacked v3NoCauses = endBacked Table.v3 := by
  funext a s sent e n x; simp only [endBacked, tBacked_N]; try rfl

theorem startBacked_N : @startBacked v3NoCauses = @startBacked Table.v3 := by
  funext a s sent e n si st outside; simp only [startBacked, tBacked_N, endBacked_N]; try rfl

theorem restsOnSilence_N : restsOnSilence v3NoCauses = restsOnSilence Table.v3 := by
  funext a s sent n; simp only [restsOnSilence, bySilence_N]; try rfl

theorem levelAt_N : levelAt v3NoCauses = levelAt Table.v3 := by
  funext s n a; simp only [levelAt, restsOnSilence_N]; try rfl

theorem startBacked_N' (a : Act) (s : List Item) (sent : List Sent) (e : List Id) (n : Stamp)
    (si : SignIns) (st : Start) (outside : List Id) :
    startBacked v3NoCauses a s sent e n si st outside = startBacked Table.v3 a s sent e n si st outside := by
  exact congrArg (fun f => f a s sent e n si st outside) startBacked_N

theorem endBacked_N' (a : Act) (s : List Item) (sent : List Sent) (e : List Id) (n : Stamp) :
    endBacked v3NoCauses a s sent e n = endBacked Table.v3 a s sent e n :=
  congrArg (fun f => f a s sent e n) endBacked_N

theorem backed_N {a : Act} (hc : a.cause = none) (hr : a.sender.who.isReaction = false)
    (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns)
    (outside : List Id) :
    Backed a started sent ended now si Table.v3 outside =
      Backed a started sent ended now si v3NoCauses outside := by
  have h1 : caused Table.v3 a started = true := caused_none hc hr
  have e1 : Table.v3.causes = true := rfl
  have e2 : v3NoCauses.causes = false := rfl
  simp only [Backed, h1, e1, e2, hr, Bool.and_false, Bool.or_false, Bool.not_true,
    Bool.not_false, Bool.true_or, Bool.false_or, Bool.and_true, startBacked_N', endBacked_N']
  try rfl

theorem judge_causes {base : BaseRecord} {s : State} {a : Act} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) :
    judge Table.v3 base s a = judge v3NoCauses base s a := by
  simp only [judge, backed_N hc hr, levelAt_N]
  try rfl

/-- Laws 42, 45. -/
theorem aPersonIsNeverHeldBack : Machine.Laws.aPersonIsNeverHeldBack := by
  intro base l a hc hr
  have hco : l.causeOk a = true := by simp [Line.causeOk, hc]
  show l.answer Table.v3 base a = l.answer v3NoCauses base a
  unfold Line.answer
  have e1 : Table.v3.idsOnce = true := rfl
  have e2 : v3NoCauses.idsOnce = true := rfl
  have e3 : Table.v3.causes = true := rfl
  have e4 : v3NoCauses.causes = false := rfl
  simp only [e1, e2, e3, e4, hco, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
    Bool.true_and]
  rw [judge_causes hc hr]

/-! ## aChainOfLendsHasAMaximum: false (a hand lent as a piece meets no maximum) -/

def handItem : Item :=
  { id := 650, kind := .hand, holder := .person 1, payload := .body (.piece .cap),
    place := .policy, giver := some (.person 1) }
def sHand : State := { lane3 with started := lane3.started ++ [handItem] }
def stL : Start :=
  { id := 700, kind := .lent, holder := .agent 9, payload := .body (.piece .cap),
    src := some 650, hangs := true }
def actL : Act :=
  { id := own (me 1) 700, sender := me 1, place := .part 5, starts := [stL], standsOn := [650] }
/-- The base says agent 9 is person 1's (law 60). -/
def bAg : BaseRecord := [{ pol0 with agents := [(9, 1)] }]

theorem aChainOfLendsHasAMaximum_false : ¬ Machine.Laws.aChainOfLendsHasAMaximum := by
  intro h
  have ht : judge (v3WithMaxChain 0) bAg sHand actL = .taken := by decide +kernel
  obtain ⟨it, _, _, hle, _⟩ := h 0 bAg sHand actL ht stL (by simp [actL]) (Or.inl rfl)
  omega

/-! ## oneCountAppliesToEveryParty: false (a release is a permission lent, and is not counted) -/

/-- A lends reaction 7 a right on part 5 and releases it; her second lend, a third counted
thing under the limit 2, is taken. -/
def relHist : List Act := [limit2, install 330 7 5, release 332 (me 1) 101 7 5]

theorem oneCountAppliesToEveryParty_false : ¬ Machine.Laws.oneCountAppliesToEveryParty := by
  intro h
  have h1 := (h b0 lane3 relHist (install 331 8 5)).1 (by decide +kernel)
  have h2 := h1.1 2 (by decide +kernel) (by decide +kernel)
  revert h2
  decide +kernel

/-! ## storedCodeWritesOnlyWhereItsCauseSat -/

/-- Every release in a state hangs and a person gave it. -/
def RelOk (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .release → it.hangs = true ∧ ∃ p, it.giver = some (.person p)

/-- A release that a taken act starts hangs, and its sender is a person. -/
theorem release_new {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .release) : st.hangs = true ∧ ∃ p, a.sender.who = .person p := by
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsb := (backed_parts hb).2.1 st hst
  obtain ⟨h1, h2⟩ := startBacked_parts hsb
  have e : (Table.v3.entry .release).lasts = .whileSource := rfl
  rw [hk, e] at h1
  simp only [Bool.and_eq_true] at h1
  refine ⟨h1.1.1, ?_⟩
  simp only [payloadOk, hk] at h2
  cases hp : st.payload with
  | body b =>
    cases b <;> simp [hp] at h2
    cases hw : a.sender.who <;> simp [Party.isPerson, hw] at h2 ⊢
  | names c u => simp [hp] at h2

theorem relOk_step (base : BaseRecord) (l : Line) (a : Act) (h : RelOk l.state) :
    RelOk (l.step Table.v3 base a).state := by
  rcases lineStep_cases Table.v3 base l a with h1 | ⟨-, hj, h2⟩
  · rw [h1]; exact h
  · rw [h2]
    intro it hit hk
    rw [take_started] at hit
    rcases List.mem_append.1 hit with hold | hnew
    · exact h it hold hk
    · simp only [newItems, List.mem_map] at hnew
      obtain ⟨st, hst, rfl⟩ := hnew
      simp only at hk
      obtain ⟨hh, p, hp⟩ := release_new hj hst hk
      refine ⟨hh, p, ?_⟩
      simp [isPermission, hk, hp]

theorem relOk_run (base : BaseRecord) (h : List Act) :
    ∀ (l : Line), RelOk l.state → RelOk (runL Table.v3 base l h).state := by
  induction h with
  | nil => intro l hl; exact hl
  | cons a h ih =>
    intro l hl
    rw [runL_cons]
    exact ih _ (relOk_step base l a hl)

theorem outside_nil {base : BaseRecord} {s : State} {a : Act} (hr : a.sender.who.isReaction = true) :
    outsideOf Table.v3 base s a = [] := by
  unfold outsideOf draftStanding
  cases hw : a.sender.who with
  | reaction n => simp
  | person p => simp [hw, Party.isReaction] at hr
  | agent n => simp [hw, Party.isReaction] at hr
  | system => simp [hw, Party.isReaction] at hr

/-- Laws 42, 45. -/
theorem storedCodeWritesOnlyWhereItsCauseSat : Machine.Laws.storedCodeWritesOnlyWhereItsCauseSat := by
  intro base s h a c l hinv hc hans
  have hRel : RelOk l.state := relOk_run base h ⟨s, []⟩ hinv
  obtain ⟨-, -, hco, hj⟩ := answer_taken_parts (t := Table.v3) rfl hans
  obtain ⟨hlive, hb, -⟩ := judge_taken hj
  have hca := (backed_all hb).2.2.2.1 rfl
  simp only [caused, hc, Bool.and_eq_true] at hca
  obtain ⟨⟨⟨hre, -⟩, -⟩, hmatch⟩ := hca
  have hco' := hco rfl hre
  simp only [Line.causeOk, hc] at hco'
  cases hpl : c.place with
  | none => simp [hpl] at hmatch
  | some pl =>
    simp only [hpl] at hmatch hco'
    cases hh : l.held c.act with
    | none => simp [hh, hpl] at hco'
    | some j =>
      simp only [hh, Bool.and_eq_true, beq_iff_eq] at hco'
      obtain ⟨⟨hv, hpj⟩, -⟩ := hco'
      have hjp : j.act.place = pl := (Option.some.inj hpj).symm
      refine ⟨hre, pl, rfl, ⟨j, rfl, by simpa using hv, hjp⟩, ?_⟩
      simp only [Bool.or_eq_true, beq_iff_eq] at hmatch
      rcases hmatch with hp | hrel
      · exact .inl hp
      · right
        simp only [released, stood, List.any_eq_true, List.mem_filter, List.mem_filterMap,
          Bool.and_eq_true, beq_iff_eq] at hrel
        obtain ⟨it, ⟨⟨i, hi, hf⟩, hholder⟩, hkind, hpay⟩ := hrel
        have hid : it.id = i := find_id hf
        refine ⟨it, find_mem hf, hid ▸ hi, hholder, hkind, (hRel it (find_mem hf) hkind).1, ?_,
          (hRel it (find_mem hf) hkind).2, ?_⟩
        · have := hlive
          simp only [liveWith, Bool.and_eq_true, List.all_eq_true] at this
          have h3 := this.1.2 i hi
          rw [outside_nil hre] at h3
          simp only [List.not_mem_nil, List.contains_nil, Bool.false_or, Bool.and_eq_true] at h3
          rw [hid]
          exact h3.1
        · cases hp2 : it.payload with
          | body b =>
            cases b <;> simp [hp2] at hpay
            rename_i r
            cases pl <;> simp [hp2] at hpay
            rename_i n
            exact ⟨r, rfl, hpay.2, by rw [hpay.1]⟩
          | names _ _ => simp [hp2] at hpay

end Machine.Proofs.H
