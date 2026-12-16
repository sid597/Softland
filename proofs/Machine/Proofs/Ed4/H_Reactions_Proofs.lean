import Machine.Contract
import Machine.Laws.H_Reactions
import Machine.Proofs.Basic
import Machine.Proofs.Chains
import Machine.Proofs.ThirdPass
import Machine.Proofs.Ed4.Reached_Proofs

open Machine Machine.Contract Machine.Proofs Machine.Laws

/-!
# H. Reactions: stage 3, prove 1 (run 5, edition 4, frozen 28c5f962)

All four statements of H:

- `aPersonIsNeverHeldBack`, `aChainOfLendsHasAMaximum`: run 4's proofs, mended for edition 4
  (the table-generic `noC`, `starterOk`'s line argument, `siOf`). Through the contract.
- `oneCountAppliesToEveryParty`: through the contract (`judge_taken`, `refuser_none_iff`,
  `judge_refused_limit_iff`): the refuser's count is `heldCount` of the core's root, a level of
  2 or more for a counted start, a taken act's new items counted to that root.
- `storedCodeWritesOnlyWhereItsCauseSat` (stuck, cause-map route 13): `Backed_iff`'s cause
  conjunct and `Line.causeOk`, plus the invariant `ReleaseOk` of every reached state (a
  release is given by a person from an item she holds, as a see), proved by `reached_of_step`.
-/

namespace Machine.Proofs.Ed4.H_Reactions

abbrev noC (t : Table) : Table := { t with causes := false }

theorem answers_N (t : Table) (p : Nat) (x : Item) (stops : List FixedAct) :
    answers (noC t) p x stops = answers t p x stops := rfl

theorem openChallengesBy_N (t : Table) (p : Nat) (stops : List FixedAct) (begun : Item → Bool) :
    ∀ l, openChallengesBy (noC t) p stops begun l = openChallengesBy t p stops begun l
  | [] => rfl
  | x :: xs => by simp only [openChallengesBy, answers_N, openChallengesBy_N t p stops begun xs]

theorem timedOut_N (t : Table) (started : List Item) (sent : List Sent) (timer : Option Nat)
    (now : Stamp) (p : Nat) : timedOut (noC t) started sent timer now p = timedOut t started sent timer now p := by
  unfold timedOut
  simp only [openChallengesBy_N]

theorem bySilence_N (t : Table) (a : Act) (started : List Item) (sent : List Sent) (now : Stamp)
    (os : OwnerState) (v : List Nat) :
    bySilence (noC t) a started sent now os v = bySilence t a started sent now os v := by
  unfold bySilence
  simp only [timedOut_N]

theorem tBacked_N (t : Table) (a : Act) (started : List Item) (sent : List Sent) (now : Stamp) :
    tBacked (noC t) a started sent now = tBacked t a started sent now := by
  unfold tBacked
  simp only [bySilence_N]

theorem endBacked_N (t : Table) (a : Act) (s : List Item) (sent : List Sent) (ended : List Id)
    (now : Stamp) (e : Id) :
    endBacked (noC t) a s sent ended now e = endBacked t a s sent ended now e := by
  unfold endBacked
  simp only [tBacked_N]
  rfl

theorem payloadOk_N (t : Table) (a : Act) (s : List Item) (ended : List Id) (si : SignIns) (st : Start) (ln : LineOf) :
    payloadOk (noC t) a s ended si st ln = payloadOk t a s ended si st ln := rfl
theorem inBase_N (t : Table) (s : List Item) (ln : LineOf) : inBase (noC t) s ln = inBase t s ln := rfl
theorem makes_N (t : Table) (a : Act) (s : List Item) (ln : LineOf) : makes (noC t) a s ln = makes t a s ln := rfl
theorem codeStarter_N (t : Table) (k : Kind) (s : Starter) : codeStarter (noC t) k s = codeStarter t k s := rfl
theorem placed_N (t : Table) (a : Act) (s : List Item) : placed (noC t) a s = placed t a s := rfl
theorem mustSign_N (t : Table) (a : Act) (s : List Item) ln : mustSign (noC t) a s ln = mustSign t a s ln := rfl
theorem entry_N (t : Table) (k : Kind) : (noC t).entry k = t.entry k := rfl
theorem endBacked_N' (t : Table) (a : Act) (s : List Item) (sent : List Sent) (ended : List Id)
    (now : Stamp) : endBacked (noC t) a s sent ended now = endBacked t a s sent ended now :=
  funext (endBacked_N t a s sent ended now)
theorem startBacked_N (t : Table) (a : Act) (s : List Item) (sent : List Sent) (ended : List Id)
    (now : Stamp) (si : SignIns) (st : Start) (o : List Id) (r : List (Id × Nat)) (ln : LineOf) :
    startBacked (noC t) a s sent ended now si st o r ln = startBacked t a s sent ended now si st o r ln := by
  simp only [startBacked, tBacked_N, payloadOk_N, inBase_N, makes_N, codeStarter_N, entry_N, endBacked_N]

theorem idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem backed_N (t : Table) {a : Act} (hc : a.cause = none) (hr : a.sender.who.isReaction = false)
    (started : List Item) (sent : List Sent) (ended : List Id) (now : Stamp) (si : SignIns)
    (outside : List Id) (roots : List (Id × Nat)) (ln : LineOf) :
    Backed a started sent ended now si t outside roots ln =
      Backed a started sent ended now si (noC t) outside roots ln := by
  have h1 : caused t a started = true := by simp [caused, hc, hr]
  unfold Backed
  have e2 : (noC t).causes = false := rfl
  simp only [e2, hr, entry_N, startBacked_N, endBacked_N, placed_N, mustSign_N, endBacked_N', Bool.and_false, Bool.or_false, Bool.not_true,
      Bool.not_false, Bool.true_or, Bool.false_or, Bool.and_true, Bool.false_and, Bool.not_true, Bool.true_and]
  by_cases ht : t.causes = true
  · simp only [ht, h1, Bool.not_true, Bool.false_or, Bool.and_true]
  · have ht' : t.causes = false := by simpa using ht
    simp only [ht', Bool.not_false, Bool.true_or, Bool.and_true]

theorem restsOnSilence_N (t : Table) (a : Act) (s : List Item) (sent : List Sent) (n : Stamp) :
    restsOnSilence (noC t) a s sent n = restsOnSilence t a s sent n := by
  unfold restsOnSilence; simp only [bySilence_N]

theorem levelAt_N (t : Table) (s : State) (n : Stamp) (a : Act) :
    levelAt (noC t) s n a = levelAt t s n a := by
  unfold levelAt; simp only [restsOnSilence_N]; rfl

theorem idsOf_N (t : Table) (a : Act) : (noC t).idsOf a = t.idsOf a := rfl
theorem judgingPoint_N (t : Table) (s : State) (a : Act) : judgingPoint (noC t) s a = judgingPoint t s a := rfl

theorem judge_N (t : Table) {base : BaseRecord} {s : State} {a : Act} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) :
    judge t base s a = judge (noC t) base s a := by
  have hc' : (t.idsOf a).cause = none := by rw [idsOf_cause]; exact hc
  have hr' : (t.idsOf a).sender.who.isReaction = false := by rw [idsOf_sender]; exact hr
  unfold judge
  simp only [idsOf_N, judgingPoint_N, tBacked_N, levelAt_N]
  rw [backed_N t hc' hr']
  rfl

theorem aPersonIsNeverHeldBack : Machine.Laws.aPersonIsNeverHeldBack := by
  intro base l a hc hr
  have hco : l.causeOk a = true := by simp [Line.causeOk, hc]
  show l.answer Table.v5 base a = l.answer (noC Table.v5) base a
  unfold Line.answer
  have e3 : Table.v5.causes = true := rfl
  have e4 : (noC Table.v5).causes = false := rfl
  simp only [e3, e4, hr, hco, Bool.and_false, Bool.false_and, Bool.not_true, Bool.and_true,
    Bool.false_eq_true, ite_false]
  rw [judge_N Table.v5 hc hr]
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
    {roots : List (Id × Nat)} {ln : LineOf}
    (hcs : codeStarter t st.kind (t.entry st.kind).startedBy = .lend)
    (h : Contract.starterOk t a started sent ended now si st outside roots ln = true) :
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
  have hsi : (Contract.siOf (v5WithMaxChain c) b l.state a).maxLends =
      (policyFor b l.state a).maxLends := by
    rw [signInsFor_eq]
    unfold signInsFor policyFor SignIns.atDeploy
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

theorem counted_eq (k : Kind) : k.counted = countedKind k := by
  cases k <;> rfl

theorem foldl_max_ge (l : List Nat) : ∀ (init x : Nat), x ∈ l → x ≤ l.foldl max init := by
  induction l with
  | nil => intro init x h; cases h
  | cons y ys ih =>
    intro init x h
    simp only [List.foldl]
    rcases List.mem_cons.1 h with h | h
    · subst h
      have : ∀ (l : List Nat) (i : Nat), i ≤ l.foldl max i := by
        intro l; induction l with
        | nil => intro i; exact Nat.le_refl _
        | cons z zs ih2 => intro i; exact Nat.le_trans (Nat.le_max_left i z) (ih2 _)
      exact Nat.le_trans (Nat.le_max_right _ _) (this ys _)
    · exact ih _ _ h

theorem level_ge {t : Table} {started : List Item} {a : Act} {st : Start} (hs : st ∈ a.starts)
    {n : Nat} (hn : (t.entry st.kind).level = .is n) : n ≤ Act.level t started a := by
  unfold Act.level maxOf
  apply foldl_max_ge
  apply List.mem_append_left
  apply List.mem_map.2
  exact ⟨st, hs, by rw [hn]⟩

theorem countedStart_level {started : List Item} {a : Act} {st : Start} (hs : st ∈ a.starts)
    (hc : st.kind.counted = true) : 2 ≤ Act.level Table.v5 started a := by
  have : ∃ n, 2 ≤ n ∧ (Table.v5.entry st.kind).level = .is n := by
    revert hc; cases hk : st.kind <;> intro hc <;> first | cases hc | skip
    all_goals first
      | exact ⟨3, by decide, rfl⟩
      | exact ⟨2, by decide, rfl⟩
  obtain ⟨n, h2, hn⟩ := this
  exact Nat.le_trans h2 (level_ge hs hn)

theorem contentOf_kinds (a : Act) :
    (contentOf a).starts.map (·.kind) = a.starts.map (·.kind) := by
  simp only [contentOf, List.map_map]
  apply List.map_congr_left
  intro st _
  simp only [Function.comp, bodyAll, Start.inAct, Start.forContent]
  split <;> rfl

theorem bySilence_counted {t : Table} {a : Act} {started : List Item} {sent : List Sent} {now : Stamp}
    {os : OwnerState} {v : List Nat} {st : Start} (hs : st ∈ a.starts) (hc : st.kind.counted = true) :
    bySilence t a started sent now os v = false := by
  unfold bySilence
  cases hss : startsState a with
  | none => rfl
  | some os' =>
    simp only
    cases hl : a.starts.length == 1 with
    | false => simp
    | true =>
      exfalso
      have hl' : a.starts.length = 1 := by simpa using hl
      obtain ⟨x, hx⟩ := List.length_eq_one_iff.1 hl'
      rw [hx] at hs
      unfold startsState at hss
      rw [hx] at hss
      have hsx : st = x := by simpa using hs
      subst hsx
      simp only [List.findSome?_cons, List.findSome?_nil] at hss
      have : st.kind ≠ .ownerState := by intro h; rw [h] at hc; cases hc
      simp [this] at hss

theorem timerOnShape_kind {started : List Item} {c : Content} (h : timerOnShape started c = true) :
    ∃ st0 : StartOf Body, c.starts.map (·.kind) = [st0.kind] ∧ st0.kind = .ownerState := by
  unfold timerOnShape at h
  split at h
  · rename_i os x hx
    refine ⟨_, by rw [hx]; rfl, ?_⟩
    simp only [Bool.and_eq_true, beq_iff_eq] at h
    exact h.1.2
  · cases h

theorem not_levelZero_counted {s : State} {now : Stamp} {a : Act} {st : Start} (hs : st ∈ a.starts)
    (hc : st.kind.counted = true) : levelZero Table.v5 s now a = false := by
  unfold levelZero
  have h1 : restsOnSilence Table.v5 a s.started s.sent now = false := by
    unfold restsOnSilence
    split
    · exact bySilence_counted hs hc
    · rfl
  have h2 : timerOnShape s.started (contentOf a) = false := by
    cases h : timerOnShape s.started (contentOf a)
    · rfl
    · exfalso
      obtain ⟨st0, hk, h0⟩ := timerOnShape_kind h
      rw [contentOf_kinds] at hk
      have hmem : st.kind ∈ a.starts.map (·.kind) := List.mem_map.2 ⟨st, hs, rfl⟩
      rw [hk] at hmem
      simp only [List.mem_singleton] at hmem
      rw [hmem, h0] at hc
      cases hc
  simp [h1, h2]

theorem actRoot_mem (a : Act) (started : List Item) (agents : List (AgentId × Nat)) :
    actRoot a started agents ∈ lawRoots a started agents := by
  unfold actRoot lawRoots
  cases hw : a.sender.who with
  | person p => simp
  | agent n =>
    rcases hf : agents.find? (·.1 == n) with _ | ⟨x1, x2⟩ <;> simp [hf]
  | reaction n =>
    cases hs : stood a started with
    | nil => simp
    | cons it rest => simp [List.mem_map]
  | system =>
    cases hs : stood a started with
    | nil => simp
    | cons it rest => simp [List.mem_map]
  | everyone =>
    cases hs : stood a started with
    | nil => simp
    | cons it rest => simp [List.mem_map]

theorem madeStarts_kinds (x : ActId) : ∀ (i : Nat) (l : List Start),
    (madeStarts x i l).map (·.kind) = l.map (·.kind)
  | _, [] => rfl
  | i, st :: rest => by simp [madeStarts, madeStarts_kinds x (i + 1) rest]

theorem idsOf_kinds (a : Act) : (Table.v5.idsOf a).starts.map (·.kind) = a.starts.map (·.kind) := by
  show (madeStarts a.id 0 a.starts).map (·.kind) = _
  exact madeStarts_kinds _ _ _

theorem filter_len_kinds (p : Kind → Bool) (l l' : List Start)
    (h : l.map (·.kind) = l'.map (·.kind)) :
    (l.filter (fun st => p st.kind)).length = (l'.filter (fun st => p st.kind)).length := by
  rw [← List.countP_eq_length_filter, ← List.countP_eq_length_filter]
  have := congrArg (List.countP p) h
  simpa [List.countP_map, Function.comp_def] using this

theorem Line.answer_limit {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged (.refused .limit)) :
    judge t base l.state a = .refused .limit := by
  unfold Line.answer at h
  repeat' split at h
  all_goals first
    | exact Answer.judged.inj h
    | exact absurd h (by simp)
    | simp_all

theorem actRoot_idsOf (a : Act) (s : List Item) (ag : List (AgentId × Nat)) :
    actRoot (Table.v5.idsOf a) s ag = actRoot a s ag := by
  unfold actRoot stood
  rw [Contract.idsOf_sender, Contract.idsOf_standsOn]

theorem heldCount_eq (l : Line) (a : Act) (ag : List (AgentId × Nat)) :
    (viewOf Table.v5 l.state (Table.v5.idsOf a) ag).count =
      heldCount l.state a.place (actRoot a l.state.started ag) := by
  show countFor Table.v5 l.state (Table.v5.idsOf a) ag = _
  unfold countFor heldCount stillCounted
  rw [actRoot_idsOf, Contract.idsOf_place]
  dsimp only
  congr 1
  apply List.filter_congr
  intro it _
  rw [counted_eq]
  have : Table.v5.countHeld = true := rfl
  simp [this]

theorem limit_eq (l : Line) (a : Act) (ag ag' : List (AgentId × Nat)) :
    (viewOf Table.v5 l.state (Table.v5.idsOf a) ag).limit =
      (viewOf Table.v5 l.state a ag').limit := by
  show (l.state.started.filter (fun it => it.kind == .limit && it.place == (Table.v5.idsOf a).place)).getLast?.bind numOf = _
  rw [Contract.idsOf_place]
  rfl

theorem oneCountAppliesToEveryParty : Machine.Laws.oneCountAppliesToEveryParty := by
  intro b l a hna agents
  refine ⟨actRoot a l.state.started agents, actRoot_mem _ _ _, ?_⟩
  intro k inForce
  have hag : (Contract.polOf Table.v5 b l.state a).agents = agents := by
    show ((b.at (judgingPoint Table.v5 l.state (Table.v5.idsOf a)).base).atDeploy l.state).agents = _
    rw [Contract.judgingPoint_idsOf]; rfl
  have hcap : (Contract.polOf Table.v5 b l.state a).cap = (policyFor b l.state a).cap := by
    show ((b.at (judgingPoint Table.v5 l.state (Table.v5.idsOf a)).base).atDeploy l.state).cap = _
    rw [Contract.judgingPoint_idsOf]; rfl
  have hk : ((Table.v5.idsOf a).starts.filter (fun st => st.kind.counted)).length = k := by
    show _ = (a.starts.filter (fun st => countedKind st.kind)).length
    have := filter_len_kinds countedKind (Table.v5.idsOf a).starts a.starts (idsOf_kinds a)
    rw [← this]
    congr 1
    apply List.filter_congr
    intro st _
    exact counted_eq _
  have hlim : (viewOf Table.v5 l.state (Table.v5.idsOf a) (Contract.polOf Table.v5 b l.state a).agents).limit
      = (viewOf Table.v5 l.state a agents).limit := limit_eq _ _ _ _
  have hcnt : (viewOf Table.v5 l.state (Table.v5.idsOf a) (Contract.polOf Table.v5 b l.state a).agents).count
      = heldCount l.state a.place (actRoot a l.state.started agents) := by
    rw [hag]; exact heldCount_eq _ _ _
  have hInF : limitInForce (viewOf Table.v5 l.state (Table.v5.idsOf a) (Contract.polOf Table.v5 b l.state a).agents).limit
      (Contract.polOf Table.v5 b l.state a).cap = inForce := by
    rw [hlim, hcap]
  constructor
  · intro hT
    have hj := answer_taken hT
    have href := (judge_taken hj).2.2
    rw [Contract.refuser_none_iff] at href
    obtain ⟨-, -, -, hlo, -⟩ := href
    unfold Contract.limitObjects at hlo
    refine ⟨?_, ?_⟩
    · intro n hpart hk0 hn
      obtain ⟨st, hst, hstc⟩ : ∃ st ∈ a.starts, countedKind st.kind = true := by
        have hk0' : 0 < (a.starts.filter (fun st => countedKind st.kind)).length := hk0
        have : (a.starts.filter (fun st => countedKind st.kind)) ≠ [] := by
          intro h; rw [h] at hk0'; simp at hk0'
        obtain ⟨st, hst⟩ := List.exists_mem_of_ne_nil _ this
        exact ⟨st, (List.mem_filter.1 hst).1, (List.mem_filter.1 hst).2⟩
      obtain ⟨st', hst', hst'e⟩ := idsOf_starts_of_mem (t := Table.v5) hst
      have hkind : st'.kind = st.kind := by rw [hst'e]
      have hc' : st'.kind.counted = true := by rw [hkind, counted_eq]; exact hstc
      have hlz := not_levelZero_counted (s := l.state) (now := judgingPoint Table.v5 l.state (Table.v5.idsOf a)) hst' hc'
      have hlv : 2 ≤ levelAt Table.v5 l.state (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a) := by
        rw [← Contract.judgingPoint_idsOf Table.v5 l.state a]
        rw [Contract.levelAt_of_not_levelZero hlz]
        exact countedStart_level hst' hc'
      rw [hInF.symm] at hn
      rw [hn, hcnt, hk] at hlo
      have hpl : (Table.v5.idsOf a).place = a.place := Contract.idsOf_place _ _
      simp only [hpl, hpart, hlv, decide_true, Bool.true_and] at hlo
      obtain ⟨m, hm⟩ : ∃ m, a.place = .part m := by
        revert hpart
        cases h : a.place with
        | part m => intro _; exact ⟨m, rfl⟩
        | _ => intro h'; exact absurd h' (by simp [Place.isPart])
      simp only [hm, Bool.true_and] at hlo ⊢
      have := of_decide_eq_false hlo
      omega
    · have hs := lineStep_state Table.v5 b l a
      rw [if_pos hT, step_taken hj] at hs
      have hs2 := congrArg State.started hs
      rw [take_started] at hs2
      rw [hs2, List.drop_left]
      simp only [List.all_eq_true]
      intro it hit
      simp only [newItems, List.mem_map] at hit
      obtain ⟨st, _, rfl⟩ := hit
      simp only [Bool.or_eq_true, Bool.not_eq_true', beq_iff_eq]
      exact Or.inr rfl
  · intro hR
    have hj := Line.answer_limit hR
    have href := (Contract.judge_refused_limit_iff.1 hj).2.2
    unfold Contract.refusal at href
    rw [Contract.refuser_limit_iff] at href
    obtain ⟨-, -, -, hlo⟩ := href
    unfold Contract.limitObjects at hlo
    simp only [Bool.and_eq_true] at hlo
    obtain ⟨-, h3⟩ := hlo
    generalize hI : limitInForce (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).limit (polOf Table.v5 b l.state a).cap = I at h3
    cases I with
    | none => cases h3
    | some n =>
      refine ⟨n, hI ▸ hInF.symm, ?_⟩
      have := of_decide_eq_true h3
      rw [hcnt, hk] at this
      exact this

theorem payloadOk_release {t : Table} {a : Act} {s : List Item} {ended : List Id} {si : SignIns}
    {st : Start} {ln : LineOf} (hk : st.kind = .release)
    (h : payloadOk t a s ended si st ln = true) :
    ∃ r, st.payload = .body (.right r) ∧ r.see = true ∧ a.sender.who.isPerson = true := by
  unfold payloadOk at h
  cases hp : st.payload with
  | names c u => simp [hk, hp] at h
  | body b =>
    cases b <;> simp [hk, hp] at h
    rename_i r
    exact ⟨r, rfl, h.1.1, h.1.2⟩

theorem lend_release_src {t : Table} {a : Act} {s : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} {r : Right} (hk : st.kind = .release) (hp : st.payload = .body (.right r))
    (hcs : codeStarter t st.kind (t.entry st.kind).startedBy = .lend)
    (h : Contract.starterOk t a s sent ended now si st outside roots ln = true) :
    ∃ j x, st.src = some j ∧ find s j = some x ∧ x.heldBy a.sender.who = true ∧ x.holder ≠ .everyone := by
  simp only [Contract.starterOk, hcs, hp] at h
  split at h
  · rename_i heq1 heq2
    obtain ⟨i, hi, hf⟩ := Option.bind_eq_some_iff.1 heq1
    obtain ⟨h1, h2, -, h4⟩ := srcItem_spec hf
    refine ⟨i, _, hi, h2, h4, ?_⟩
    have := (Bool.and_eq_true_iff.1 (Bool.and_eq_true_iff.1 (Bool.and_eq_true_iff.1 h).1).1).1
    simpa using this
  all_goals (exfalso; simp_all)

/-- Every release of a state: a person gave it, from an item she holds, as a see. -/
def ReleaseOk (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .release →
    ∃ p r j x, it.giver = some (.person p) ∧ it.payload = .body (.right r) ∧ r.see = true ∧
      it.src = some j ∧ find s.started j = some x ∧ x.holder = .person p

theorem releaseOk_step (b : BaseRecord) (l : Line) (a : Act) (ih : ReleaseOk l.state) :
    ReleaseOk (l.step Table.v5 b a).state := by
  rcases lineStep_cases Table.v5 b l a with h | ⟨-, hj, hs⟩
  · rw [h]; exact ih
  · rw [hs]
    intro it hit hk
    rw [take_started] at hit
    rcases List.mem_append.1 hit with hold | hnew
    · obtain ⟨p, r, j, x, h1, h2, h3, h4, h5, h6⟩ := ih it hold hk
      exact ⟨p, r, j, x, h1, h2, h3, h4, by rw [take_started]; exact find_append h5, h6⟩
    · simp only [newItems, List.mem_map] at hnew
      obtain ⟨st, hst, rfl⟩ := hnew
      simp only at hk
      have hb := Contract.Backed_starts (judge_taken hj).2.1 st hst
      have hpay := Contract.startBacked_payloadOk hb
      have hord := Contract.startBacked_starterOk hb
      obtain ⟨r, hr, hsee, hper⟩ := payloadOk_release hk hpay
      have hcs : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
        rw [hk]; rfl
      obtain ⟨j, x, hsrc, hfind, hheld, hne⟩ := lend_release_src hk hr hcs hord
      obtain ⟨p, hp⟩ : ∃ p, a.sender.who = .person p := by
        have := hper; rw [Contract.idsOf_sender] at this
        revert this; cases a.sender.who <;> simp [Party.isPerson]
      refine ⟨p, r, j, x, ?_, hr, hsee, ?_, ?_, ?_⟩
      · simp [isPermission, hk, hp, Contract.idsOf_sender]
      · simpa using hsrc
      · rw [take_started]; exact find_append hfind
      · rw [Contract.idsOf_sender, hp] at hheld
        simp only [Item.heldBy, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true, Party.isPerson] at hheld
        rcases hheld with h | ⟨h, _⟩
        · exact h
        · exact absurd h hne

theorem releaseOk_reached : ∀ s, Reached Table.v5 s → ReleaseOk s :=
  Machine.Proofs.Ed4.Reached.reached_of_step (P := ReleaseOk)
    (fun it hit => by cases hit) (fun _ it hit => by cases hit)
    (fun b l a ih => releaseOk_step b l a ih)

theorem reached_of_next {b : BaseRecord} {l : Line} {a : Act} (hna : nextActAt Table.v5 b l a) :
    Reached Table.v5 l.state := by
  rcases hna with ⟨hr, -⟩ | ⟨hr, -⟩
  · exact ⟨b, l, Or.inl hr, rfl⟩
  · exact ⟨b, l, Or.inr hr, rfl⟩

theorem released_spec {a : Act} {started : List Item} {pl : Place}
    (h : released a started pl = true) :
    ∃ it ∈ stood a started, it.kind = .release ∧ ∃ r p, it.payload = .body (.right r) ∧
      pl = .part p ∧ r.part = p ∧ seesPart (narrowedTo started it r) = true ∧
      ∃ j x r', it.src = some j ∧ find started j = some x ∧ rightNow started x pl = some r' ∧
        seesPart r' = true := by
  unfold released at h
  simp only [List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨it, hit, ⟨hk, hm⟩, hsrc⟩ := h
  refine ⟨it, hit, hk, ?_⟩
  split at hm
  · rename_i _ _ r p hpay
    simp only [Bool.and_eq_true, beq_iff_eq] at hm
    refine ⟨r, p, hpay, rfl, hm.1, hm.2, ?_⟩
    cases hs : it.src with
    | none => simp [hs] at hsrc
    | some j =>
      simp only [hs, Option.any_some] at hsrc
      cases hx : find started j with
      | none => simp [hx] at hsrc
      | some x =>
        simp only [hx, Option.any_some] at hsrc
        cases hr' : rightNow started x (.part p) with
        | none => simp [hr'] at hsrc
        | some r' =>
          simp only [hr', Option.any_some] at hsrc
          exact ⟨j, x, r', by first | rfl | assumption, by first | rfl | assumption, by first | rfl | assumption, hsrc⟩
  · cases hm

theorem reaction_not_person (w : Party) (h : w.isReaction = true) : w.isPerson = false := by
  cases w <;> simp_all [Party.isReaction, Party.isPerson]

theorem outside_reaction (b : BaseRecord) (s : State) (a : Act) (h : a.sender.who.isReaction = true) :
    Contract.outsideOf Table.v5 b s a = [] := by
  have : ∃ n, a.sender.who = .reaction n := by
    revert h; cases a.sender.who <;> simp [Party.isReaction]
  obtain ⟨n, hn⟩ := this
  unfold Contract.outsideOf Contract.rootsOf
  have hl : Table.v5.lanesAreMade = true := rfl
  simp [hl, draftPairs, Contract.idsOf_sender, hn]

theorem rightOn_kind {x : Item} {pl : Place} (h : (rightOn x pl).isSome = true) :
    x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
  unfold rightOn at h
  split at h
  · rename_i p
    by_cases h1 : x.kind = .ownership
    · exact .inl h1
    · by_cases h2 : x.kind = .given
      · exact .inr (.inl h2)
      · by_cases h3 : x.kind = .lent
        · exact .inr (.inr h3)
        · simp [h1, h2, h3] at h
  · simp at h

theorem slot_none_perm {x : Item} (hx : x.shaped = true)
    (hk : x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent) : x.slot = none := by
  unfold Item.shaped at hx
  have h1 : (Table.v3.entry .ownership).lasts ≠ .untilReplaced := by decide
  have h2 : (Table.v3.entry .given).lasts ≠ .untilReplaced := by decide
  have h3 : (Table.v3.entry .lent).lasts ≠ .untilReplaced := by decide
  have hne : (Table.v3.entry x.kind).lasts ≠ .untilReplaced := by
    rcases hk with hk | hk | hk <;> rw [hk] <;> assumption
  revert hx
  cases hl : (Table.v3.entry x.kind).lasts <;> simp_all

theorem storedCodeWritesOnlyWhereItsCauseSat : Machine.Laws.storedCodeWritesOnlyWhereItsCauseSat := by
  intro b l a hna hT
  have hj := answer_taken hT
  have hparts := answer_taken_parts (t := Table.v5) rfl hT
  obtain ⟨hlive, hbacked, href⟩ := judge_taken hj
  have hB := Contract.Backed_iff.mp hbacked
  have hcaused : caused Table.v5 (Table.v5.idsOf a) l.state.started = true := by
    have := hB.2.2.2.2.2.2.1
    simpa [show Table.v5.causes = true from rfl] using this
  unfold caused at hcaused
  rw [idsOf_cause, Contract.idsOf_sender] at hcaused
  have hreach := reached_of_next hna
  have hrel := releaseOk_reached _ hreach
  have hshape := Machine.Proofs.Ed4.Reached.everyItemHasItsShape_v5 _ hreach
  refine ⟨?_, ?_⟩
  · intro hr
    cases hc : a.cause with
    | none => rw [hc] at hcaused; simp [hr] at hcaused
    | some c => rfl
  · intro c hc
    rw [hc] at hcaused
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hcaused
    obtain ⟨⟨⟨hr, -⟩, -⟩, hm⟩ := hcaused
    refine ⟨hr, ?_⟩
    cases hpl : c.place with
    | none => rw [hpl] at hm; cases hm
    | some pl =>
      rw [hpl] at hm
      refine ⟨pl, rfl, ?_, ?_⟩
      · have hco := hparts.2.2.1 rfl hr
        unfold Line.causeOk at hco
        simp only [hc] at hco
        cases hh : l.held c.act with
        | none => rw [hh, hpl] at hco; simp at hco
        | some j =>
          rw [hh, hpl] at hco
          simp only [Bool.and_eq_true, beq_iff_eq] at hco
          exact ⟨j, rfl, hco.1.1, (Option.some.inj hco.1.2).symm⟩
      · simp only [Bool.or_eq_true, beq_iff_eq, Contract.idsOf_place] at hm
        rcases hm with hm | hm
        · exact Or.inl hm
        · right
          obtain ⟨it, hit, hk, r, p, hpay, hpl', hrp, hnar, j, x, r', hsrc, hxf, hxr, hsee'⟩ :=
            released_spec hm
          subst hpl'
          have hmem := mem_stood.1 hit
          obtain ⟨⟨i, hi, hfind⟩, hheld⟩ := hmem
          rw [Contract.idsOf_sender] at hheld
          rw [Contract.idsOf_standsOn] at hi
          have hid : i = it.id := (find_id hfind).symm
          have hitmem : it ∈ l.state.started := find_mem hfind
          have hsh := hshape it hitmem
          have hhang : it.hangs = true := by
            have : (Table.v3.entry it.kind).lasts = .whileSource := by rw [hk]; rfl
            unfold Item.shaped at hsh; rw [this] at hsh
            simp only [Bool.and_eq_true] at hsh
            exact hsh.1.1
          have hslot : it.slot = none := by
            have : (Table.v3.entry it.kind).lasts = .whileSource := by rw [hk]; rfl
            unfold Item.shaped at hsh; rw [this] at hsh
            simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at hsh
            exact hsh.2
          have hout : Machine.Proofs.outsideOf Table.v5 b l.state a = [] :=
            outside_reaction b l.state a hr
          have hst : stands l.state.started l.state.ended it.id = true := by
            have := (Machine.Proofs.live_parts hlive).2.2.2.1 i hi
            rw [hout] at this
            rcases this with h | h
            · cases h
            · rw [← hid]; exact h.1
          have hfi : find l.state.started it.id = some it := by rw [← hid]; exact hfind
          have hcl : chainLive l.state.started l.state.ended (l.state.started.length + 1) it.id = true := by
            unfold stands at hst
            rw [hfi] at hst
            simp only [hslot, Option.isSome_none, Bool.false_eq_true, ite_false] at hst
            exact hst
          have hcl2 : chainLive l.state.started l.state.ended l.state.started.length j = true := by
            rw [chainLive, hfi] at hcl
            simp only [hhang, hsrc, Bool.and_eq_true, Bool.not_true, Bool.false_or] at hcl
            exact hcl.2
          have hxid : x.id = j := find_id hxf
          have hxmem : x ∈ l.state.started := find_mem hxf
          have hxkind : x.kind = .ownership ∨ x.kind = .given ∨ x.kind = .lent := by
            apply rightOn_kind (pl := .part p)
            unfold rightNow at hxr
            obtain ⟨rr, hrr, -⟩ := Option.map_eq_some_iff.1 hxr
            rw [hrr]; rfl
          have hxslot : x.slot = none := slot_none_perm (hshape x hxmem) hxkind
          have hxst : stands l.state.started l.state.ended x.id = true := by
            unfold stands
            rw [hxid, hxf]
            simp only [hxslot, Option.isSome_none, Bool.false_eq_true, ite_false]
            exact chainLive_fuel_succ hcl2
          obtain ⟨pg, r0, j0, x0, hg, hpay0, hsee0, hsrc0, hf0, hxh⟩ := hrel it hitmem hk
          have hj0 : j0 = j := Option.some.inj (hsrc0.symm.trans hsrc)
          subst hj0
          have hx0 : x0 = x := Option.some.inj (hf0.symm.trans hxf)
          subst hx0
          have hr0 : r0 = r := by
            have := hpay0.symm.trans hpay
            cases this; rfl
          subst hr0
          have hnp : a.sender.who.isPerson = false := reaction_not_person _ hr
          refine ⟨it, hitmem, hid ▸ hi, ?_, hk, hhang, hst, ⟨pg, hg, ?_⟩, ⟨j0, x0, r', hsrc, hxf, hxr, hsee'⟩,
            r0, hpay, hsee0, by rw [hrp], hnar⟩
          · simp only [Item.heldBy, hnp, Bool.and_false, Bool.or_false, beq_iff_eq] at hheld
            exact hheld
          · unfold maySee
            apply List.any_eq_true.2
            refine ⟨x0, hxmem, ?_⟩
            simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq]
            exact ⟨⟨Or.inl hxh, by rw [hxr]; exact hsee'⟩, hxst⟩

end Machine.Proofs.Ed4.H_Reactions
