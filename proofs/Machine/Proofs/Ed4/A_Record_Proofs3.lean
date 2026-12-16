import Machine.Proofs.Ed4.A_Record_Proofs

/-!
# A_Record after neon (run 5, stage 4): the two statements whose words changed

Frozen core `28c5f962`. `everyJudgedActIsKept` (clause 2 now reads the core's
own cause test whole) and `aVerdictReadsOnlyThePersonsItNames`
(`Policy.sameByLaw3` with `Act.readsItsMakersByLaw3`). Both are the earlier
proofs of `A_Record_Proofs.lean`, taken out of it and mended here; both go
through the contract's `judge_eq` and the earlier file's congruences.
-/

namespace Machine.Proofs.Ed4.A_Record3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.A_Record

/-- Laws 2, 54 (after neon, W1). -/
theorem everyJudgedActIsKept : Machine.Laws.everyJudgedActIsKept := by
  intro t base l a
  refine ⟨fun v h => ?_, fun h => ?_, fun ht hok hh => ?_, fun h => ?_, fun v h hv => ?_,
    fun ht h => ?_, fun b ht hb => ?_⟩
  · unfold Line.step; rw [h]
  · rcases h with h | ⟨hok, hh, hlane, hc⟩
    · unfold Line.answer; simp [h]
    · cases ht : t.idsOnce
      · unfold Line.answer; simp [ht]
      · unfold Line.answer
        simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
        rcases h1 : a.id.lane? with _ | x
        · rcases hc with hc | hc | hc <;> simp [h1, hc]
        · have hl := hlane x h1
          unfold ownLaneOf at hl
          rcases h2 : l.state.line with _ | _ | n
          · simp only [h2] at hl
            rcases h3 : l.laneOf with _ | y
            · rcases hc with hc | hc | hc <;> simp [h1, h2, h3, hc]
            · have := hl y h3
              subst this
              rcases hc with hc | hc | hc <;> simp [h1, h2, h3, hc]
          · simp only [h2] at hl
            have := hl _ rfl
            subst this
            rcases hc with hc | hc | hc <;> simp [h1, h2, hc]
          · simp only [h2] at hl
            have := hl _ rfl
            subst this
            rcases hc with hc | hc | hc <;> simp [h1, h2, hc]
  · unfold Line.step Line.answer
    obtain ⟨j, hj⟩ := Option.ne_none_iff_exists'.1 hh
    simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hj]
    by_cases hs : ((t.idsOf j.act).sent == (t.idsOf a).sent) = true <;> simp [hs]
  · cases ht : t.idsOnce
    · unfold Line.answer; simp [ht]
    · rcases h with h | h | h
      · simp [ht] at h
      · unfold Line.answer; simp [ht, h]
      · cases hok : a.idOk
        · unfold Line.answer; simp [ht, hok]
        · unfold Line.answer
          simp only [ht, hok, h, Bool.not_true, Bool.false_eq_true, ite_false]
          exact ite_exists_judged ⟨_, rfl⟩ (ite_exists_judged ⟨_, rfl⟩ ⟨_, rfl⟩)
  · unfold Line.step; rw [h]
    simp [hv]
  · unfold Line.answer
    rcases h with hb | ⟨hh, x, y, hx, hy, hne⟩ | ⟨hh, hc, hr, hco⟩
    · exact ⟨.code, by simp [ht, hb]⟩
    · by_cases hok : a.idOk = true
      · refine ⟨.code, ?_⟩
        unfold ownLaneOf at hy
        rcases h2 : l.state.line with _ | _ | n
        · simp only [h2] at hy
          simp [ht, hok, hh, hx, h2, hy, hne]
        · simp only [h2] at hy
          cases hy
          simp [ht, hok, hh, hx, h2, hne]
        · simp only [h2] at hy
          cases hy
          simp [ht, hok, hh, hx, h2, hne]
      · exact ⟨.code, by simp [ht, hok]⟩
    · by_cases hok : a.idOk = true
      · refine ⟨.code, ?_⟩
        simp only [ht, hok, hh, hc, hr, hco, Bool.not_true, Bool.false_eq_true, ite_false,
          Bool.not_false, Bool.and_true, ite_true, Bool.true_and]
        split <;> simp
      · exact ⟨.code, by simp [ht, hok]⟩
  · have hans : l.answer t base b = .judged (.refused .code) := by
      simp [Line.answer, ht, hb]
    have hstep : l.step t base b = { state := l.state, record := l.record ++
        [⟨t.idsOf b, .refused .code, judgingPoint t l.state b,
          actRoot b l.state.started (base.at (judgingPoint t l.state b).base).agents⟩] } := by
      unfold Line.step; rw [hans]; rfl
    rw [hstep]
    have hb' : (t.idsOf b).idOk = false := by rw [idsOf_idOk]; exact hb
    exact answer_congr t base a rfl (held_append_bad l _ hb') (laneOf_append_bad l _ hb')

/-! ## Law 3 (after neon, W2) -/

theorem readsItsMakersByLaw3_idsOf (s : State) (a : Act) :
    Act.readsItsMakersByLaw3 s (Table.v5.idsOf a) = Act.readsItsMakersByLaw3 s a := by
  unfold Act.readsItsMakersByLaw3
  rw [idsOf_place, idsOf_sender]

theorem sameByLaw3_idsOf {s : State} {a : Act} {x y : Policy} (h : Policy.sameByLaw3 s a x y) :
    Policy.sameByLaw3 s (Table.v5.idsOf a) x y := by
  unfold Policy.sameByLaw3 at h ⊢
  rw [persons_idsOf, agentsNamed_idsOf, idsOf_place, idsOf_sender, readsItsMakersByLaw3_idsOf]
  exact h

/-- The draft's pairs read the sender's rights to make lanes only where
`readsItsMakersByLaw3` names them: an agent in a lane whose first owner state
is its own. -/
theorem draft_congr3 {pol pol' : Policy} {s : State} {a : Act}
    (h : Act.readsItsMakersByLaw3 s a = true →
      pol.makers.filter (fun m => m.2.1 == a.sender.who) =
        pol'.makers.filter (fun m => m.2.1 == a.sender.who)) :
    draftPairs pol s a = draftPairs pol' s a := by
  unfold draftPairs
  split
  · rename_i first x os n h1 h2 hw
    cases hb : (first.holder == Party.agent n)
    · simp
    have hr : Act.readsItsMakersByLaw3 s a = true := by
      unfold Act.readsItsMakersByLaw3
      rw [h1, hw]
      simp [Party.isPerson, hb]
    have hm := h hr
    rw [hw] at hm
    have e : ∀ l : List (Id × Party × Nat),
        l.filter (fun m => m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2)) =
          (l.filter (fun m => m.2.1 == .agent n)).filter
            (fun m => os.seats.any (fun seat => seat.person == m.2.2)) := by
      intro l
      rw [List.filter_filter]
      congr 1
      funext m
      exact Bool.and_comm _ _
    simp only [e, hm]
  · rfl

theorem judge_reads (base base' : BaseRecord) (s : State) (a : Act)
    (h : Policy.sameByLaw3 s (Table.v5.idsOf a) (polOf Table.v5 base s a)
      (polOf Table.v5 base' s a)) :
    judge Table.v5 base s a = judge Table.v5 base' s a := by
  have hdo : (polOf Table.v5 base s a).deployOpen = (polOf Table.v5 base' s a).deployOpen := rfl
  have hfo : (polOf Table.v5 base s a).firstOwner = (polOf Table.v5 base' s a).firstOwner := rfl
  have hr : rootsOf Table.v5 base s a = rootsOf Table.v5 base' s a := by
    unfold rootsOf
    simp only [show Table.v5.lanesAreMade = true from rfl, ↓reduceIte]
    exact draft_congr3 h.2.2.2.2.2.2.2
  rw [judge_eq, judge_eq]
  simp only [refusedLive, backedOk, refusal, outsideOf]
  simp only [hr, siOf_eq_pol v5_signIn]
  generalize rootsOf Table.v5 base' s a = roots
  generalize polOf Table.v5 base s a = pol at h hdo hfo ⊢
  generalize polOf Table.v5 base' s a = pol' at h hdo hfo ⊢
  generalize nowOf Table.v5 s a = now
  generalize Table.v5.idsOf a = A at h ⊢
  unfold Policy.sameByLaw3 at h
  obtain ⟨hw, hml, hcap, hg, hlb, hps, hag, -⟩ := h
  have hagc : ∀ n p, n ∈ Act.agentsNamed A →
      pol.agents.contains (n, p) = pol'.agents.contains (n, p) :=
    fun n p hn => contains_of_filter' (hag n hn) (by simp)
  have hagW : ∀ n, A.sender.who = .agent n →
      pol.agents.find? (·.1 == n) = pol'.agents.find? (·.1 == n) :=
    fun n hn => find_of_filter (hag n (named_sender hn))
  have hview : viewOf Table.v5 s A pol.agents = viewOf Table.v5 s A pol'.agents :=
    viewOf_congr (actRoot_congr hag)
  have hstart : ∀ st ∈ A.starts,
      (st.kind = .voice ∨ codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownKey →
        signed A pol.toSignIns = signed A pol'.toSignIns) →
      startBacked Table.v5 A s.started s.sent s.ended now pol.toSignIns st (roots.map (·.1)) roots
          s.line =
        startBacked Table.v5 A s.started s.sent s.ended now pol'.toSignIns st (roots.map (·.1))
          roots s.line :=
    fun st hst hs => startBacked_congr hagW hml hdo hfo
      (fun n p hh => hagc n p (named_holder hst hh)) hs
  by_cases hpart : A.place.isPart = true
  · -- an act on a part reads no person
    obtain ⟨n, hn⟩ : ∃ n, A.place = .part n := by
      cases hq : A.place with
      | part n => exact ⟨n, rfl⟩
      | _ => rw [hq] at hpart; cases hpart
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line := by
      refine backed_congr hw hdo hfo fun hp => ⟨fun hm => ?_, fun hm => ?_, fun st hst => hstart st hst ?_⟩
      · simp [mustSign, hn] at hm
      · simp [onKeys, hn] at hm
      · intro hk
        rcases hk with hk | hk
        · have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).1] at this
          cases this
        · have := (placed_part hp hst).2 (v5_ownKey _ hk)
          rw [hn] at this
          cases this
    rw [hB]
    cases hb : Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1))
        roots s.line
    · simp
    · have hp := Backed_placed hb
      have hno : ∀ st ∈ A.starts, st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
        intro st hst
        constructor
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.1] at this
          cases this
        · intro hk
          have := (placed_part hp hst).1 (by rw [hk]; decide) (by rw [hk]; decide)
          rw [hk, hn, (v5_sits_part n).2.2] at this
          cases this
      have hown : ∀ (q : Policy) o os, A.starts.all (ownOk q o os) = true := by
        intro q o os
        rw [List.all_eq_true]
        intro st hst
        simp [ownOk, (hno st hst).1]
      have hlane : A.starts.any (fun st => st.kind == .lane) = false := by
        rw [Bool.eq_false_iff]
        intro hl
        obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hl
        exact (hno st hst).2 (by simpa using hk)
      rw [refuser_eqW, refuser_eqW, hview, hcap, hg, hown pol, hown pol', hlane]
      simp only [Bool.and_false, Bool.false_and]
  · -- any other act reads the persons it names
    have hin : ∀ p, p ∈ A.persons → p ∈ (if A.place.isPart then [] else A.persons) := by
      intro p hp; simp [hpart, hp]
    have hsig : signed A pol.toSignIns = signed A pol'.toSignIns := by
      unfold signed
      cases hwho : A.sender.who with
      | person p =>
        cases hkey : A.sender.key with
        | none => rfl
        | some k =>
          exact contains_of_filter' (hps p (hin p (mem_persons_sender hwho))).2.1 (by simp)
      | _ => rfl
    have hB : Backed A s.started s.sent s.ended now pol.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line =
        Backed A s.started s.sent s.ended now pol'.toSignIns Table.v5 (roots.map (·.1)) roots
          s.line :=
      backed_congr hw hdo hfo fun _ => ⟨fun _ => hsig, fun _ => hsig,
        fun st hst => hstart st hst fun _ => hsig⟩
    have hA : ∀ o os, A.starts.all (ownOk pol o os) = A.starts.all (ownOk pol' o os) := by
      intro o os
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun st hst => ?_
      by_cases hk : st.kind = .ownership
      · cases hh : st.holder with
        | person p =>
          obtain ⟨h1, h2, -⟩ := hps p (hin p (mem_persons_owner hst hk hh))
          simp only [ownOk, hk, hh, h1, hdo, hfo]
          rw [any_of_filter' (q := fun (k : Nat × Nat) => k.1 == p) (fun x hx => hx) h2]
        | _ => simp [ownOk, hk, hh]
      · simp [ownOk, hk]
    have hM : mayMake pol A = mayMake pol' A := by
      unfold mayMake
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun os hos => ?_
      rw [List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun x hx => ?_
      obtain ⟨h1, -, h3⟩ := hps x.person (hin _ (mem_persons_seat hos hx))
      have hs1 : (pol.makers.map (·.2)).contains (A.sender.who, x.person) =
          (pol'.makers.map (·.2)).contains (A.sender.who, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      have hs2 : (pol.makers.map (·.2)).contains (.person x.person, x.person) =
          (pol'.makers.map (·.2)).contains (.person x.person, x.person) :=
        mapContains_of_filter (fun m hm => by simp [hm]) h3
      rw [hs1, hs2, h1, hlb]
      cases hwho : A.sender.who with
      | agent n =>
        dsimp only
        rw [hagc n x.person (named_sender hwho)]
      | _ => rfl
    rw [hB, refuser_eqW, refuser_eqW, hview, hcap, hg, hA, hM]

/-- Laws 3, 7, 30, 32, 55, 60 (after neon, W2). Proved of every state: the
reached-lane hypothesis is not used. -/
theorem aVerdictReadsOnlyThePersonsItNames :
    Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro b₀ base base' l a _ h
  have hp : ∀ b, polOf Table.v5 b l.state a = (policyFor b l.state a).atDeploy l.state := by
    intro b; unfold polOf nowOf policyFor; rw [judgingPoint_idsOf, jp_v3_v5]
  have h' : Policy.sameByLaw3 l.state a (polOf Table.v5 base l.state a)
      (polOf Table.v5 base' l.state a) := by
    rw [hp, hp]; exact h
  exact judge_reads base base' l.state a (sameByLaw3_idsOf h')

end Machine.Proofs.Ed4.A_Record3
