import Machine.Proofs.Ed4.G_PartsReading_Proofs
import Machine.Proofs.Ed4.A_Record_Proofs
import Machine.LawsPairs.G_PartsReading

/-!
# G_PartsReading after neon (run 5, stage 4)

Frozen core `28c5f962`. `replacesNamesARowOfItsCellAndNeedsSee` in its new
words (the named see also stands): the earlier proof, mended, through the
contract. `anActHasOnePlace`: see `R5/sections/G_PartsReading-prove-after-neon.md`.
-/

namespace Machine.Proofs.Ed4.G_PartsReading3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.G_PartsReading

/-- Law 39 (after neon, W9). -/
theorem replacesNamesARowOfItsCellAndNeedsSee :
    Machine.Laws.replacesNamesARowOfItsCellAndNeedsSee := by
  intro b l a _ hj st hst hk x hx
  obtain ⟨j, hj'⟩ := madeStarts_mem a.id a.starts 0 st hst
  have hst' : ({ st with id := ⟨a.id, j⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [v5_starts]; exact hj'
  have hlive := liveWith_iff.1 (judge_taken_live hj)
  have hno := hlive.2.2.2.2 _ hst'
  have hsb := Backed_starts (judge_taken_backed hj) _ hst'
  have hnaming := (startBacked_iff.1 hsb).2.2.1
  unfold namingOk at hnaming
  simp only [hk, he_naming] at hnaming
  have hsee : ((stood (Table.v5.idsOf a) l.state.started).any (fun it =>
      (rightNow l.state.started it (Table.v5.idsOf a).place).any seesPart)) = true := by
    simpa [hx] using hnaming
  obtain ⟨it, hit, hs⟩ := List.any_eq_true.1 hsee
  rw [stood_idsOf] at hit
  obtain ⟨him, hfind, hon, hh⟩ := mem_stood hit
  refine ⟨?_, ?_⟩
  · unfold namesOk at hno
    simp only [hx] at hno
    cases hf : find l.state.started x with
    | none => rw [hf] at hno; simp at hno
    | some y =>
      rw [hf] at hno
      simp only [Bool.and_eq_true, beq_iff_eq] at hno
      obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := hno
      exact ⟨y, rfl, h1.trans hk, h2.trans (idsOf_place _ _), h3⟩
  · rw [idsOf_place] at hs
    refine ⟨?_, ?_⟩
    · unfold maySee
      refine List.any_eq_true.2 ⟨it, him, ?_⟩
      simp only [Bool.and_eq_true]
      exact ⟨⟨heldBy_holder hh, hs⟩, stands_of_taken hj hon hfind⟩
    · cases hr : rightNow l.state.started it a.place with
      | none => rw [hr] at hs; simp at hs
      | some q =>
        rw [hr] at hs
        exact ⟨it.id, hon, it, q, hfind, stands_of_taken hj hon hfind, hh, hr,
          by simpa using hs⟩

/-- Law 57, second clause: a step moves no other place's clock (the earlier
proof's second half). -/
theorem anActHasOnePlace_2 : ∀ (b : BaseRecord) (l : Line) (a : Act) (pl : Place),
    nextActAt Table.v5 b l a → pl ≠ a.place →
    reachedOf (l.step Table.v5 b a).state pl = reachedOf l.state pl := by
  intro b l a pl _ hne
  rcases Line.step_state Table.v5 b l a with h | ⟨_, h⟩
  · rw [h]
  · rw [h]
    exact reachedOf_take _ _ _ _ _ (by rw [idsOf_place]; exact hne)

/-- Law 57, third clause: the point kept for a judged act is the later of its
stamp and its place's clock, or its own stamp. Proved of every line. -/
theorem anActHasOnePlace_3 : ∀ (b : BaseRecord) (l : Line) (a : Act) (j : Judged),
    nextActAt Table.v5 b l a → (l.step Table.v5 b a).record = l.record ++ [j] →
    j.point = a.stamp.later (reachedOf l.state a.place) ∨ j.point = a.stamp := by
  intro b l a j _ hrec
  rcases A_Record.step_cases Table.v5 b l a with h | ⟨v, h⟩
  · rw [h] at hrec
    have := congrArg List.length hrec
    simp at this
  · rw [h] at hrec
    have hj := List.append_cancel_left hrec
    simp only [List.cons.injEq, and_true] at hj
    subst hj
    dsimp only
    unfold judgingPoint
    split
    · exact Or.inr rfl
    · exact Or.inl rfl

end Machine.Proofs.Ed4.G_PartsReading3
