import Machine.Laws.A_Record
import Machine.Pairs
import Machine.LawsPairs.Fixtures

/-!
# Section A (the record, laws 1 to 4): proofs against the frozen core

Proved here: `everyJudgedActIsKept`, `theStateIsAFoldOfTheTakenActs`,
`aTakenActWritesOnlyAtItsOnePlace`, `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`,
`aVerdictReadsTheBaseAtItsJudgingPoint`.
Proved false: `aResendChangesNothing` (`aResendChangesNothing_false`: the
frozen core's `Act.sent` keeps the key, so `hereA` signed again with key 99,
the same signed digest, is answered `.used`).
-/

namespace Machine.Proofs.Laws.AR
open Machine

/-! ## A step of a line -/

/-- A step leaves the line as it was, or adds one entry for the act. -/
theorem step_cases (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.step t base a = l ∨ ∃ v : Verdict, l.step t base a =
      { state := if v == .taken then
            l.state.take a (judgingPoint t l.state a)
              (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)
          else l.state,
        record := l.record ++ [⟨a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] } := by
  unfold Line.step
  cases l.answer t base a with
  | judged v => exact .inr ⟨v, rfl⟩
  | again v => exact .inl rfl
  | used => exact .inl rfl

theorem run_snoc (t : Table) (base : BaseRecord) (s : State) (h : List Act) (a : Act) :
    run t base s (h ++ [a]) = (run t base s h).step t base a := by
  unfold run; rw [List.foldl_append]; rfl

theorem held_step {t : Table} {base : BaseRecord} {l : Line} {a : Act} {i : ActId} {j : Judged}
    (h : l.held i = some j) : (l.step t base a).held i = some j := by
  rcases step_cases t base l a with e | ⟨v, e⟩
  · rw [e]; exact h
  · rw [e]
    unfold Line.held at h ⊢
    simp [List.find?_append, h]

theorem held_after {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) : ((l.step t base a).held a.id).isSome := by
  cases hh : l.held a.id with
  | some j => rw [held_step hh]; rfl
  | none =>
    have hans : ∃ v, l.answer t base a = .judged v := by
      unfold Line.answer
      simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
      split
      · exact ⟨_, rfl⟩
      · exact ⟨_, rfl⟩
    obtain ⟨v, hv⟩ := hans
    unfold Line.held at hh ⊢
    unfold Line.step
    rw [hv]
    simp [List.find?_append, hh, hok]

theorem held_foldl {t : Table} {base : BaseRecord} {i : ActId} {j : Judged} :
    ∀ (h : List Act) (l : Line), l.held i = some j → (h.foldl (Line.step t base) l).held i = some j
  | [], _, hl => hl
  | a :: h, l, hl => held_foldl h _ (held_step hl)

theorem held_of_mem {t : Table} {base : BaseRecord} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) :
    ∀ (h : List Act) (l : Line), a ∈ h → ((h.foldl (Line.step t base) l).held a.id).isSome
  | [], _, hm => by cases hm
  | x :: h, l, hm => by
    rcases List.mem_cons.1 hm with rfl | hm
    · obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 (held_after (l := l) (base := base) ht hok)
      rw [List.foldl_cons, held_foldl h _ hj]; rfl
    · exact held_of_mem ht hok h _ hm

theorem judge_taken_placed {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) : placed t a s.started = true := by
  unfold judge at h
  by_cases h1 : (!liveWith t.staleInLive a s.started s.ended
      (if t.lanesAreMade then draftStanding (base.at (judgingPoint t s a).base) s a else []) ||
      (t.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)))) = true
  · simp only [h1, if_true] at h; cases h
  · simp only [h1, Bool.false_eq_true, if_false] at h
    by_cases h2 : (!Backed a s.started s.sent s.ended (judgingPoint t s a)
        (base.at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
        (if t.lanesAreMade then draftStanding (base.at (judgingPoint t s a).base) s a else [])) = true
    · simp only [h2, if_true] at h; cases h
    · simp only [h2, Bool.false_eq_true, if_false] at h
      have hb : Backed a s.started s.sent s.ended (judgingPoint t s a)
        (base.at (if t.signInAtJudging then (judgingPoint t s a).base else a.stamp.base)).toSignIns t
        (if t.lanesAreMade then draftStanding (base.at (judgingPoint t s a).base) s a else []) = true := by
        simpa using h2
      unfold Backed at hb
      simp only [Bool.and_eq_true] at hb
      exact hb.1.1.1.1.1.1.1

/-- An entry whose act's id is not its sender's own is never held. -/
theorem held_append_bad (l : Line) (x : Judged) (hx : x.act.idOk = false) (i : ActId) :
    ({ state := l.state, record := l.record ++ [x] } : Line).held i = l.held i := by
  unfold Line.held
  simp [List.find?_append, hx]

/-- The answer reads only the state and what the line holds. -/
theorem answer_congr (t : Table) (base : BaseRecord) {l₁ l₂ : Line} (a : Act)
    (hs : l₁.state = l₂.state) (hh : ∀ i, l₁.held i = l₂.held i) :
    l₁.answer t base a = l₂.answer t base a := by
  unfold Line.answer Line.causeOk
  simp only [hs, hh]

/-- "I am here" signed again with another key. -/
def hereA99 : Act := { Machine.LawsPairs.hereA with
  sender := { Machine.LawsPairs.hereA.sender with key := some 99 } }

end Machine.Proofs.Laws.AR

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AR

/-- Laws 2, 54. -/
theorem everyJudgedActIsKept : Machine.Laws.everyJudgedActIsKept := by
  intro t base l a
  refine ⟨fun v h => ?_, fun h => ?_, fun ht hok hh => ?_, fun h => ?_, fun v h hv => ?_,
    fun ht h => ?_, fun b ht hb => ?_⟩
  · unfold Line.step; rw [h]
  · unfold Line.answer
    rcases h with h | ⟨hok, hh, hc⟩
    · simp [h]
    · by_cases ht : t.idsOnce = true
      · simp [ht, hok, hh, hc]
      · simp [ht]
  · unfold Line.step Line.answer
    obtain ⟨j, hj⟩ := Option.ne_none_iff_exists'.1 hh
    simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hj]
    by_cases hs : (j.act.sent == a.sent) = true <;> simp [hs]
  · unfold Line.answer
    by_cases ht : t.idsOnce = true
    · rcases h with h | h | h
      · simp [ht] at h
      · simp [ht, h]
      · by_cases hok : a.idOk = true
        · simp only [ht, hok, h, Bool.not_true, Bool.false_eq_true, ite_false]
          split <;> exact ⟨_, rfl⟩
        · simp [ht, hok]
    · simp [ht]
  · unfold Line.step; rw [h]
    simp [hv]
  · unfold Line.answer
    rcases h with hb | ⟨hh, hc, hr, hco⟩
    · exact ⟨.code, by simp [ht, hb]⟩
    · by_cases hok : a.idOk = true
      · exact ⟨.code, by simp [ht, hok, hh, hc, hr, hco]⟩
      · exact ⟨.code, by simp [ht, hok]⟩
  · have hans : l.answer t base b = .judged (.refused .code) := by
      simp [Line.answer, ht, hb]
    have hstep : l.step t base b = { state := l.state, record := l.record ++
        [⟨b, .refused .code, judgingPoint t l.state b,
          actRoot b l.state.started (base.at (judgingPoint t l.state b).base).agents⟩] } := by
      unfold Line.step; rw [hans]; rfl
    rw [hstep]
    exact answer_congr t base a rfl (held_append_bad l _ hb)

/-- Laws 1, 2, 4. -/
theorem theStateIsAFoldOfTheTakenActs : Machine.Laws.theStateIsAFoldOfTheTakenActs := by
  intro t base s h
  refine ⟨?_, ?_⟩
  · let F : Line → State := fun l =>
      (l.record.filter (fun j => j.verdict == .taken)).foldl
        (fun st j => st.take j.act j.point j.root) s
    suffices key : (run t base s h).state = F (run t base s h) from key
    unfold run
    generalize hl : (⟨s, []⟩ : Line) = l0
    have h0 : l0.state = F l0 := by rw [← hl]; rfl
    clear hl
    induction h generalizing l0 with
    | nil => exact h0
    | cons a h ih =>
      rw [List.foldl_cons]
      refine ih _ ?_
      rcases step_cases t base l0 a with e | ⟨v, e⟩
      · rw [e]; exact h0
      · rw [e]
        simp only [F, List.filter_append, List.foldl_append]
        cases v with
        | taken =>
          simp only [List.filter_cons, List.filter_nil, beq_self_eq_true, ite_true,
            List.foldl_cons, List.foldl_nil]
          have := h0
          simp only [F] at this
          rw [← this]
        | refused w =>
          simp only [List.filter_cons, List.filter_nil, List.foldl_nil, List.append_nil]
          simp only [reduceCtorEq, beq_iff_eq, ite_false, Bool.false_eq_true, List.foldl_nil,
            List.append_nil]
          exact h0
  · have key : ∀ r : List Act, run t base s (((run t base s r.reverse).record.map (·.act))) =
        run t base s r.reverse := by
      intro r
      induction r with
      | nil => rfl
      | cons a r ih =>
        rw [List.reverse_cons, run_snoc]
        rcases step_cases t base (run t base s r.reverse) a with e | ⟨v, e⟩
        · rw [e]; exact ih
        · rw [e]
          simp only [List.map_append, List.map_cons, List.map_nil]
          rw [run_snoc, ih, e]
    simpa using key h.reverse

theorem reachedOf_take_self (s : State) (a : Act) (now : Stamp) (root : Party) :
    reachedOf (s.take a now root) a.place = now.later (reachedOf s a.place) := by
  simp [reachedOf, State.take]

theorem reachedOf_take_ne (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (h : pl ≠ a.place) : reachedOf (s.take a now root) pl = reachedOf s pl := by
  have h' : ¬ (a.place = pl) := fun e => h e.symm
  have : (s.reached.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl) =
      s.reached.find? (fun r => r.1 == pl) := by
    rw [List.find?_filter]
    congr 1
    funext r
    by_cases hr : r.1 = pl
    · simp [hr, h]
    · simp [hr]
  simp [reachedOf, State.take, h', this]

theorem sits_not_anywhere (t : Table) (ht : t = Table.v3 ∨ t = Table.page) (k : Kind) :
    (t.entry k).sits ≠ .anywhere := by
  rcases ht with rfl | rfl <;> cases k <;> decide

/-- Laws 7, 57. -/
theorem aTakenActWritesOnlyAtItsOnePlace : Machine.Laws.aTakenActWritesOnlyAtItsOnePlace := by
  intro t base s a
  refine ⟨fun hb ht => ?_, fun hv ht => ?_, fun hn => ?_⟩
  · have hv : judge t base s a = .taken := ht
    have hjp : judgingPoint t s a = a.stamp.later (reachedOf s a.place) := by
      simp [judgingPoint, hb]
    have hst : step t base s a = (s.take a (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents), .taken) := by
      simp [step, hv]
    rw [hst]
    have hself : (judgingPoint t s a).later (reachedOf s a.place) = judgingPoint t s a := by
      rw [hjp]; simp only [Stamp.later, Stamp.mk.injEq]; omega
    refine ⟨⟨_, rfl, ?_, ?_⟩, ?_, ?_⟩
    · simp only [State.take, List.map_map]
      exact (List.map_congr_left (fun x _ => rfl)).trans (List.map_id _)
    · intro it hit
      obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
      exact ⟨rfl, rfl⟩
    · rw [reachedOf_take_self, hself]
    · intro pl hpl; exact reachedOf_take_ne _ _ _ _ _ hpl
  · have hv' : judge t base s a = .taken := ht
    have hst : step t base s a = (s.take a (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents), .taken) := by
      simp [step, hv']
    rw [hst]
    refine ⟨rfl, fun e he it hit => ?_⟩
    have hp := judge_taken_placed hv'
    unfold placed at hp
    simp only [Bool.and_eq_true] at hp
    have := List.all_eq_true.1 hp.2 e he
    rw [hit] at this
    simp only [Option.any_some, Bool.or_eq_true, beq_iff_eq] at this
    rcases this with h | h
    · exact absurd h (sits_not_anywhere t hv it.kind)
    · exact h
  · have : judge t base s a ≠ .taken := hn
    simp [step, this]

/-- Law 7. -/
theorem anActIsJudgedAtTheLaterOfItsStampAndItsPlace :
    Machine.Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace := by
  intro base s a st
  refine ⟨by simp [judgingPoint, Table.v3], fun hp => ?_, fun base' hb => ?_, fun r hr => ?_⟩
  · unfold judge
    rw [hp]
    rfl
  · unfold judge
    have hs : Table.v3.signInAtJudging = true := rfl
    simp only [hs, if_true, hb]
  · have hbl : Table.v3.blindAtOwnStamp = false := rfl
    have hj : judgingPoint Table.v3 { s with reached := r } a = judgingPoint Table.v3 s a := by
      unfold judgingPoint
      simp only [hbl, Bool.false_and, Bool.false_eq_true, if_false, hr]
    unfold judge
    rw [hj]
    rfl

/-- Laws 3, 7, 30, 32. -/
theorem aVerdictReadsTheBaseAtItsJudgingPoint :
    Machine.Laws.aVerdictReadsTheBaseAtItsJudgingPoint := by
  intro base base' s a h
  unfold judge
  have e : ∀ b : BaseRecord, (b.at (judgingPoint Table.v3 s a).base) = b.at (judgingPoint .v3 s a).base := fun _ => rfl
  unfold policyFor at h
  have hs : Table.v3.signInAtJudging = true := rfl
  simp only [hs, if_true, h]

/-- Laws 4, 42, 54: false on the frozen core. `hereA`, taken on `lane3s`, sent
again signed with key 99: the signed digest is the same, but `Act.sent` keeps
the key, so the line answers `.used`, not `.again`. -/
theorem aResendChangesNothing_false : ¬ Machine.Laws.aResendChangesNothing := by
  intro H
  have key : (match (run .v3 [Machine.Pairs.pol0] Machine.Pairs.lane3s
      [Machine.LawsPairs.hereA]).held Machine.LawsPairs.hereA.id with
    | some j => ((run .v3 [Machine.Pairs.pol0] Machine.Pairs.lane3s
          [Machine.LawsPairs.hereA]).answer .v3 [Machine.Pairs.pol0] hereA99 ==
        (if Machine.Laws.Act.signedDigest j.act == Machine.Laws.Act.signedDigest hereA99
          then Answer.again j.verdict else Answer.used))
    | none => false) = false := by decide
  obtain ⟨-, j, hj, hans⟩ := H .v3 [Machine.Pairs.pol0] Machine.Pairs.lane3s
    [Machine.LawsPairs.hereA] Machine.LawsPairs.hereA hereA99 rfl (by decide)
    (List.mem_singleton_self _) rfl (by decide)
  rw [hj] at key
  simp only at key
  rw [hans] at key
  simp at key

end Machine.Proofs.Laws
