import Machine.Proofs.Ed4.B_Judging_Proofs

/-!
# B_Judging, tier 2 (run 5, edition 4, frozen core 28c5f962)

Given: `aTakenWriteIsWithinTheLimitInForce`, `anActComesThroughALiveSignInWay`,
`anActStandsOnlyOnRightsSheHolds`, `aVerdictReadsHerStandingOnlyFromTheIdsItNames`.
Proved here: `anActComesThroughALiveSignInWay`, through the contract
(`judge_taken_backed`, `Backed_iff`, `siOf_ways`) and one invariant of a
reached base (`FirstKeyInv`: its first item is a key; while it has started
nothing, its record holds no taken act and its base record no sign-in way).
The other three are not closed; `R5/sections/B_Judging-prove2.md` says where.
-/

namespace Machine.Proofs.Ed4.B_Judging2
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.B_Judging

theorem madeStarts_length (x : ActId) : ∀ (sts : List Start) i, (madeStarts x i sts).length = sts.length := by
  intro sts
  induction sts with
  | nil => intro i; rfl
  | cons s0 rest ih => intro i; simp [madeStarts, ih]

theorem madeStarts_fwd2 (x : ActId) : ∀ (sts : List Start) i, ∀ st ∈ sts,
    ∃ st' ∈ madeStarts x i sts, st'.kind = st.kind ∧ st'.holder = st.holder := by
  intro sts
  induction sts with
  | nil => intro i st h; cases h
  | cons s0 rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨_, List.mem_cons_self .., rfl, rfl⟩
    · obtain ⟨st', h1, h2⟩ := ih (i + 1) st h
      exact ⟨st', List.mem_cons_of_mem _ h1, h2⟩

/-- What the first-key invariant holds of a reached base: its first item is a
key, and while it has started nothing, its record holds no taken act and no
policy of its base record holds a sign-in way. -/
def FirstKeyInv (l : Line) (b : BaseRecord) : Prop :=
  (∀ it, l.state.started.head? = some it → it.kind = .key) ∧
  (l.state.started = [] → (∀ j ∈ l.record, j.verdict ≠ .taken) ∧ ∀ P ∈ b, P.ways = [])

theorem policyOf_ways_nil (s : State) (h : s.started = []) : (policyOf s).ways = [] := by
  unfold policyOf; simp [h]

theorem at_ways_nil {b : BaseRecord} (h : ∀ P ∈ b, P.ways = []) (m : Nat) : (b.at m).ways = [] := by
  unfold BaseRecord.at
  rw [List.getD_eq_getElem?_getD]
  cases hx : b[min m (b.length - 1)]? with
  | none => rfl
  | some P => exact h P (List.mem_of_getElem? hx)

theorem firstOwner_nil (s : State) (h : s.started = []) : s.firstOwner = none := by
  unfold State.firstOwner; rw [h]; cases s.line <;> rfl

/-- A taken answer is a taken verdict, and a reaction's cause was true to the
record. -/
theorem answer_taken {b : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v5 b a = .judged .taken) :
    judge Table.v5 b l.state a = .taken ∧
      (a.sender.who.isReaction = true → l.causeOk a = true) := by
  have hc5 : Table.v5.causes = true := rfl
  unfold Line.answer at h
  simp only [show Table.v5.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
    ite_false] at h
  cases hi : a.idOk with
  | false => simp [hi] at h
  | true =>
    cases hh : l.held a.id with
    | some j =>
      simp only [hi, hh, Bool.not_true, Bool.false_eq_true, ite_false] at h
      split at h <;> simp at h
    | none =>
      simp only [hi, hh, Bool.not_true, Bool.false_eq_true, ite_false] at h
      split at h <;> (repeat' split at h) <;> simp_all

/-- At a base that has started nothing, a taken act starts one key. -/
theorem taken_at_nil {b : BaseRecord} {l : Line} {a : Act} (hi : FirstKeyInv l b)
    (hn : l.state.started = []) (h : l.answer Table.v5 b a = .judged .taken) :
    ∃ k, (Table.v5.idsOf a).starts = [k] ∧ k.kind = .key := by
  obtain ⟨hj, hc⟩ := answer_taken h
  have hB := Backed_iff.mp (judge_taken_backed hj)
  obtain ⟨hrec, hways⟩ := hi.2 hn
  have h4 := hB.2.2.2.1
  have h7 := hB.2.2.2.2.2.2.1
  simp only [idsOf_sender, show Table.v5.causes = true from rfl, Bool.true_and,
    Bool.or_eq_true] at h4
  rcases h4 with hr | h4
  · -- a reaction: its cause is a taken act of the record, which holds none
    exfalso
    have hok := hc hr
    simp only [show Table.v5.causes = true from rfl, Bool.not_true, Bool.false_or] at h7
    unfold caused at h7
    unfold Line.causeOk at hok
    rw [idsOf_cause] at h7
    cases hcause : a.cause with
    | none => rw [hcause] at h7; simp [idsOf_sender, hr] at h7
    | some c =>
      rw [hcause] at h7 hok
      simp only at h7 hok
      cases hheld : l.held c.act with
      | none =>
        rw [hheld] at hok
        cases hp : c.place with
        | none => rw [hp] at h7; simp at h7
        | some p => rw [hp] at hok; simp at hok
      | some j =>
        rw [hheld] at hok
        simp only [Bool.and_eq_true, beq_iff_eq] at hok
        unfold Line.held at hheld
        exact hrec j (List.mem_of_find?_eq_some hheld) hok.1.1
  · split at h4
    · -- the deploy's outcome: no first owner yet, so her first key
      rename_i hd
      simp only [Bool.and_eq_true, Bool.or_eq_true] at h4
      obtain ⟨-, h4⟩ := h4
      have hfo : (siOf Table.v5 b l.state a).firstOwner = none := by
        unfold siOf SignIns.atDeploy; simp only; exact firstOwner_nil _ hn
      rw [hfo] at h4
      rcases h4 with ⟨-, hk⟩ | h4
      · unfold firstKey at hk
        simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at hk
        obtain ⟨⟨⟨⟨-, hlen⟩, hall⟩, -⟩, -⟩ := hk
        match hs : (Table.v5.idsOf a).starts with
        | [] => rw [hs] at hlen; cases hlen
        | _ :: _ :: _ => rw [hs] at hlen; simp at hlen
        | [k] =>
          refine ⟨k, rfl, ?_⟩
          have := hall k (by rw [hs]; exact List.mem_singleton_self _)
          exact this.1
      · simp at h4
    · -- through a sign-in way: the base's record holds none yet
      exfalso
      have hw : (siOf Table.v5 b l.state a).ways = [] := by
        unfold siOf SignIns.atDeploy; simp only
        exact at_ways_nil hways _
      rw [hw] at h4
      simp at h4

theorem step_cases (b : BaseRecord) (l : Line) (a : Act) :
    l.step Table.v5 b a = l ∨ ∃ v, l.answer Table.v5 b a = .judged v ∧
      (∀ j ∈ (l.step Table.v5 b a).record, j ∈ l.record ∨ j.verdict = v) ∧
      (v ≠ .taken → (l.step Table.v5 b a).state = l.state) ∧
      (v = .taken → ∃ now root, (l.step Table.v5 b a).state =
        l.state.take (Table.v5.idsOf a) now root) := by
  unfold Line.step
  cases hans : l.answer Table.v5 b a with
  | used => left; rfl
  | again v => left; rfl
  | judged v =>
    right
    refine ⟨v, rfl, fun j hj => ?_, fun hv => ?_, fun hv => ?_⟩
    · simp only [List.mem_append, List.mem_singleton] at hj
      rcases hj with hj | rfl
      · exact Or.inl hj
      · exact Or.inr rfl
    · simp [hv]
    · subst hv; exact ⟨_, _, rfl⟩

theorem firstKeyInv_step (b : BaseRecord) (l : Line) (a : Act) (hi : FirstKeyInv l b)
    (b' : BaseRecord) (hb' : b' = b ∨ b' = b ++ [policyOf (l.step Table.v5 b a).state]) :
    FirstKeyInv (l.step Table.v5 b a) b' := by
  -- the base record's policies, while the line has started nothing
  have hbw : (l.step Table.v5 b a).state.started = [] → (∀ P ∈ b, P.ways = []) →
      ∀ P ∈ b', P.ways = [] := by
    intro hn hw P hP
    rcases hb' with rfl | rfl
    · exact hw P hP
    · simp only [List.mem_append, List.mem_singleton] at hP
      rcases hP with hP | rfl
      · exact hw P hP
      · exact policyOf_ways_nil _ hn
  rcases step_cases b l a with he | ⟨v, hans, hrec, hst, htk⟩
  · have hbw' := hbw
    rw [he] at hbw'
    rw [he]
    exact ⟨hi.1, fun hn => ⟨(hi.2 hn).1, hbw' hn (hi.2 hn).2⟩⟩
  · by_cases hv : v = .taken
    · subst hv
      obtain ⟨now, root, he⟩ := htk rfl
      have hs : (l.step Table.v5 b a).state.started =
          l.state.started ++ (Table.v5.idsOf a).starts.map (fun st =>
            { st with place := (Table.v5.idsOf a).place, stamp := now, root := root,
                      giver := if isPermission st.kind then some (Table.v5.idsOf a).sender.who else none,
                      givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                      lentFrom := if isPermission st.kind && st.hangs then st.src else none }) := by
        rw [he]; rfl
      cases hn : l.state.started with
      | nil =>
        obtain ⟨k, hk, hkk⟩ := taken_at_nil hi hn hans
        rw [hn, hk] at hs
        refine ⟨fun it hit => ?_, fun h0 => ?_⟩
        · rw [hs] at hit; simp at hit; rw [← hit]; exact hkk
        · rw [hs] at h0; simp at h0
      | cons i0 rest =>
        rw [hn] at hs
        refine ⟨fun it hit => ?_, fun h0 => ?_⟩
        · rw [hs] at hit
          simp only [List.cons_append, List.head?_cons, Option.some.injEq] at hit
          subst hit
          exact hi.1 _ (by rw [hn]; rfl)
        · rw [hs] at h0; simp at h0
    · have hs := hst hv
      refine ⟨by rw [hs]; exact hi.1, fun hn => ?_⟩
      rw [hs] at hn
      refine ⟨fun j hj => ?_, hbw (by rw [hs]; exact hn) (hi.2 hn).2⟩
      rcases hrec j hj with hj | hj
      · exact (hi.2 hn).1 j hj
      · rw [hj]; exact hv

theorem ite_eq_or {α : Type} (c : Prop) [Decidable c] (x y : α) :
    (if c then x else y) = y ∨ (if c then x else y) = x := by
  by_cases h : c <;> simp [h]

/-- The first-key invariant holds of every reached base. -/
theorem firstKeyInv_reached : ∀ b l, ReachedBase Table.v5 b l → FirstKeyInv l b := by
  refine reachedBase_inv (P := FirstKeyInv) ?_ (fun x a hx => ?_)
  · unfold FirstKeyInv
    refine ⟨fun it h => (by cases h), fun _ => ⟨fun j h => (by cases h), fun P hP => ?_⟩⟩
    simp only [List.mem_singleton] at hP
    subst hP
    exact policyOf_ways_nil _ rfl
  · obtain ⟨a', -, hy⟩ := baseStep_split x.2 x.1 a
    rw [hy]
    refine firstKeyInv_step x.2 x.1 a' hx _ ?_
    dsimp only
    exact ite_eq_or _ _ _

/- Taken out after neon (run 5, stage 4): the statement's words changed and it is
false on the frozen core (`B_Judging_Proofs3.anActComesThroughALiveSignInWay_false`).

/-- Laws 9, 23 (edition 4, D1). -/
theorem anActComesThroughALiveSignInWay : Machine.Laws.anActComesThroughALiveSignInWay := by
  intro b l a hnext hj
  have hB := Backed_iff.mp (judge_taken_backed hj)
  refine ⟨?_, fun hsys => ?_⟩
  · have h3 := hB.2.2.2.1
    simp only [idsOf_sender, show Table.v5.causes = true from rfl, Bool.true_and,
      Bool.or_eq_true] at h3
    rcases h3 with h | h
    · exact Or.inl h
    · right
      split at h
      · rename_i hd
        right
        simp only [Bool.and_eq_true, Bool.or_eq_true] at h
        obtain ⟨hopen, h⟩ := h
        have hopen' : l.state.deployOpen = true := by
          have : (siOf Table.v5 b l.state a).deployOpen = l.state.deployOpen := by
            unfold siOf SignIns.atDeploy; rfl
          rw [← this]; exact hopen
        unfold State.deployOpen at hopen'
        simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', List.any_eq_false,
          beq_iff_eq] at hopen'
        obtain ⟨hline, hnone⟩ := hopen'
        refine ⟨hd, hline, fun it hit hk => hnone it hit hk, ?_⟩
        have hfo : (siOf Table.v5 b l.state a).firstOwner = l.state.firstOwner := by
          unfold siOf SignIns.atDeploy; rfl
        rw [hfo] at h
        rcases h with ⟨hno, hk⟩ | h
        · right
          -- a reached base whose first owner is none has started nothing
          have hn : l.state.started = [] := by
            rcases hnext with ⟨hrb, -⟩ | ⟨hrl, -⟩
            · have hi := firstKeyInv_reached b l hrb
              cases hs : l.state.started with
              | nil => rfl
              | cons i0 rest =>
                exfalso
                have hk0 := hi.1 i0 (by rw [hs]; rfl)
                unfold State.firstOwner at hno
                rw [hline, hs] at hno
                simp [hk0] at hno
            · exfalso
              obtain ⟨n, hn⟩ := Machine.Proofs.Ed4.Reached.aReachedLaneIsALane hrl
              rw [hline] at hn; cases hn
          unfold firstKey at hk
          simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, idsOf_sender] at hk
          obtain ⟨⟨⟨⟨-, hlen⟩, hall⟩, -⟩, -⟩ := hk
          rw [idsOf_starts, madeStarts_length] at hlen
          refine ⟨hn, hlen, fun st hst => ?_⟩
          obtain ⟨st', hst', hk1, hh1⟩ := madeStarts_fwd2 a.id a.starts 0 st hst
          have := hall st' (by rw [idsOf_starts]; exact hst')
          exact ⟨hk1 ▸ this.1, hh1 ▸ this.2⟩
        · left; simpa using h
      · rename_i hd
        left
        refine ⟨by simpa using hd, ?_⟩
        rw [siOf_ways] at h
        simpa using h
  · have h2 := hB.2.2.1
    simp only [idsOf_sender, hsys] at h2
    simp only [bne_self_eq_false, Bool.false_or, Bool.and_eq_true, List.all_eq_true,
      List.isEmpty_iff, idsOf_ends, idsOf_standsOn] at h2
    refine ⟨fun st hst => ?_, h2.1.1⟩
    obtain ⟨st', hst', hk, -⟩ := madeStarts_fwd a.id a.starts 0 st hst
    have := h2.2 st' (by rw [idsOf_starts]; exact hst')
    rw [← hk]
    revert this
    generalize st'.kind = k
    cases k <;> decide
-/

end Machine.Proofs.Ed4.B_Judging2
