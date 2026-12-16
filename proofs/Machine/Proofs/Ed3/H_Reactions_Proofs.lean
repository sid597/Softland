import Machine.Contract
import Machine.Laws.H_Reactions
import Machine.Proofs.Basic
import Machine.Proofs.Chains

open Machine Machine.Contract Machine.Proofs Machine.Laws

namespace Machine.Proofs.Ed3.H_Reactions

abbrev v5N : Table := { Table.v5 with causes := false }

theorem answers_N (p : Nat) (x : Item) (stops : List FixedAct) :
    answers v5N p x stops = answers Table.v5 p x stops := rfl

theorem openChallengesBy_N (p : Nat) (stops : List FixedAct) :
    ∀ l, openChallengesBy v5N p stops l = openChallengesBy Table.v5 p stops l
  | [] => rfl
  | x :: xs => by simp only [openChallengesBy, answers_N, openChallengesBy_N p stops xs]

theorem timedOut_N : timedOut v5N = timedOut Table.v5 := by
  funext l sent timer now p
  simp only [timedOut, openChallengesBy_N]; try rfl

theorem bySilence_N : bySilence v5N = bySilence Table.v5 := by
  funext a l sent now os v; simp only [bySilence, timedOut_N]; try rfl

theorem tBacked_N : tBacked v5N = tBacked Table.v5 := by
  funext a l sent now; simp only [tBacked, bySilence_N]; try rfl

theorem endBacked_N : endBacked v5N = endBacked Table.v5 := by
  funext a s sent e n x; simp only [endBacked, tBacked_N]; try rfl

theorem startBacked_N : @startBacked v5N = @startBacked Table.v5 := by
  funext a s sent e n si st outside roots; simp only [startBacked, tBacked_N, endBacked_N]; try rfl

theorem restsOnSilence_N : restsOnSilence v5N = restsOnSilence Table.v5 := by
  funext a s sent n; simp only [restsOnSilence, bySilence_N]; try rfl

theorem levelAt_N : levelAt v5N = levelAt Table.v5 := by
  funext s n a; simp only [levelAt, restsOnSilence_N]; try rfl

theorem idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem backed_N {a : Act} (hc : a.cause = none) (hr : a.sender.who.isReaction = false)
    (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns)
    (outside : List Id) (roots : List (Id × Nat)) :
    Backed a started sent ended now si Table.v5 outside roots =
      Backed a started sent ended now si v5N outside roots := by
  have h1 : caused Table.v5 a started = true := by simp [caused, hc, hr]
  have e1 : Table.v5.causes = true := rfl
  have e2 : v5N.causes = false := rfl
  have h3 := congrArg (fun f => f a started sent ended now si) startBacked_N
  have h4 := congrArg (fun f => f a started sent ended now) endBacked_N
  unfold Backed
  simp only [e1, e2, h1, hr, Bool.and_false, Bool.or_false, Bool.not_true,
    Bool.not_false, Bool.true_or, Bool.false_or, Bool.and_true]
  rw [startBacked_N, endBacked_N]
  rfl

theorem judge_N {base : BaseRecord} {s : State} {a : Act} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) :
    judge Table.v5 base s a = judge v5N base s a := by
  have hc' : (Table.v5.idsOf a).cause = none := by rw [idsOf_cause]; exact hc
  have hr' : (Table.v5.idsOf a).sender.who.isReaction = false := by rw [idsOf_sender]; exact hr
  have hB : backedOk Table.v5 base s a = backedOk v5N base s a := by
    unfold backedOk
    exact backed_N hc' hr' _ _ _ _ _ _ _
  have hL : refusedLive Table.v5 base s a = refusedLive v5N base s a := rfl
  have hR : refusal Table.v5 base s a = refusal v5N base s a := by
    unfold refusal; rw [levelAt_N]; rfl
  rw [judge_eq, judge_eq, hB, hL, hR]
  rfl

theorem aPersonIsNeverHeldBack : Machine.Laws.aPersonIsNeverHeldBack := by
  intro base l a hc hr
  have hco : l.causeOk a = true := by simp [Line.causeOk, hc]
  have e3 : Table.v5.causes = true := rfl
  have e4 : v5N.causes = false := rfl
  show l.answer Table.v5 base a = l.answer v5N base a
  unfold Line.answer
  simp only [e3, e4, hr, hco, Bool.and_false, Bool.false_and, Bool.not_true, Bool.and_true,
    Bool.false_eq_true, ite_false]
  rw [judge_N hc hr]
  rfl



/-- The source item a lend's start names is one the sender stands on, in the state. -/
theorem srcItem_of {a : Act} {started : List Item} {st : Start} {it : Item}
    (h : (st.src.bind fun i => List.find? (fun it => it.id == i) (stood a started)) = some it) :
    st.src = some it.id ∧ it ∈ started := by
  obtain ⟨i, hi, hf⟩ := Option.bind_eq_some_iff.1 h
  obtain ⟨h1, h2, -, -⟩ := srcItem_spec hf
  exact ⟨by rw [hi, h1], find_mem h2⟩

/-- What a lend that `starterOk` passes has: a source item the sender stands on, under the
longest chain in force. -/
theorem lend_underMax {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hcs : codeStarter t st.kind (t.entry st.kind).startedBy = .lend)
    (h : Contract.starterOk t a started sent ended now si st outside roots = true) :
    ∃ it, st.src = some it.id ∧ it ∈ started ∧
      (match lendMax t.maxChain si.maxLends with
       | some n => chainLength started it.id + 1 ≤ n
       | none => True) := by
  simp only [Contract.starterOk, hcs] at h
  split at h
  · rename_i heq1 heq2
    refine ⟨_, (srcItem_of heq1).1, (srcItem_of heq1).2, ?_⟩
    have hU := (Bool.and_eq_true_iff.1 h).2
    revert hU
    cases lendMax t.maxChain si.maxLends <;> simp
  · rename_i heq1
    refine ⟨_, (srcItem_of heq1).1, (srcItem_of heq1).2, ?_⟩
    have hU := (Bool.and_eq_true_iff.1 h).2
    revert hU
    cases lendMax t.maxChain si.maxLends <;> simp
  · rename_i heq1
    refine ⟨_, (srcItem_of heq1).1, (srcItem_of heq1).2, ?_⟩
    have hU := (Bool.and_eq_true_iff.1 h).2
    revert hU
    cases lendMax t.maxChain si.maxLends <;> simp
  · cases h

/-- Law 44. Through the contract: yes (`judge_taken`, `Backed_starts`,
`startBacked_starterOk`). -/
theorem aChainOfLendsHasAMaximum : Machine.Laws.aChainOfLendsHasAMaximum := by
  intro c b l a _ hj st hst hk
  obtain ⟨st', hst', he⟩ := idsOf_starts_of_mem (t := v5WithMaxChain c) (a := a) hst
  have hk' : st'.kind = st.kind := by rw [he]
  have hb := Contract.Backed_starts (judge_taken hj).2.1 st' hst'
  have ho := Contract.startBacked_starterOk hb
  have hcs : codeStarter (v5WithMaxChain c) st'.kind
      ((v5WithMaxChain c).entry st'.kind).startedBy = .lend := by
    rw [hk']; rcases hk with hk | hk <;> rw [hk] <;> rfl
  obtain ⟨it, hsrc, hit, hmax⟩ := lend_underMax hcs ho
  have hsrc' : st.src = some it.id := by
    have : st'.src = st.src := by rw [he]
    rw [← this]; exact hsrc
  have hpt : judgingPoint (v5WithMaxChain c) l.state a = judgingPoint .v3 l.state a := rfl
  have hsi : (signInsFor (v5WithMaxChain c) b l.state a).maxLends =
      (policyFor b l.state a).maxLends := by
    unfold signInsFor policyFor
    rw [hpt]; rfl
  rw [hsi] at hmax
  refine ⟨it, hit, hsrc', ?_, ?_⟩
  · revert hmax
    cases hm : (policyFor b l.state a).maxLends with
    | none => simp [lendMax, v5WithMaxChain]
    | some n => simp only [lendMax, v5WithMaxChain]; intro h; omega
  · intro n hn
    rw [hn] at hmax
    simp only [lendMax, v5WithMaxChain] at hmax
    omega


end Machine.Proofs.Ed3.H_Reactions
