import Softland.M1.Proofs.Reads
import Softland.M1.Design

/-!
# M1 proofs: seven sentences of the theory, for every history

RUN 2, 11 December 2026. The sentences of `Softland.Theory` that rest on the
shape of M1's step and on no rule of who may what, proved of `design c` for
every code `c` (so of `d0` and `d1`), for every history from inside. Each
theorem is named after its sentence. What each rests on is printed at the end.

No `sorry`, no `native_decide`, no axiom of ours; no library beyond Lean's own.
-/
namespace Softland.M1
open Softland.Theory

theorem recordOf_step (c : Code) (s : St) (a : Act) (L : Layer) :
    recordOf (step c s a) L = recordOf s L ++ (if L = a.line then [a] else []) := by
  unfold recordOf
  rw [step_line]
  split <;> simp

theorem recordGrows (c : Code) : (design c).RecordGrows := by
  intro s _ a _ L
  exact ⟨_, recordOf_step c s a L⟩

theorem everyActKept (c : Code) : (design c).EveryActKept := by
  intro s _ a _
  refine ⟨?_, ?_⟩
  · show recordOf (step c s a) a.line = recordOf s a.line ++ [a]
    rw [recordOf_step]; simp
  · intro L hL
    show recordOf (step c s a) L = recordOf s L
    rw [recordOf_step]; simp [hL]

theorem namesOnlyEarlier (c : Code) : (design c).NamesOnlyEarlier := by
  intro s _ a _ hh b hb
  change judge c s a = true at hh
  change b ∈ a.named at hb
  change b ∈ recordOf s b.line
  have key : onLine s b = true := by
    simp only [judge, Bool.and_eq_true] at hh
    obtain ⟨⟨_, _⟩, hr⟩ := hh
    cases a with
    | voice w L v i => cases v <;> simp_all [Act.named, judgeRule]
    | replyCode w L q b' i =>
      simp only [Act.named, List.mem_cons, List.not_mem_nil, or_false] at hb
      simp only [judgeRule, Bool.and_eq_true] at hr
      rcases hb with rfl | rfl
      · exact hr.1.1.1.1.2
      · exact hr.1.2
    | _ => simp_all [Act.named, judgeRule]
  unfold onLine at key
  unfold recordOf
  simp at key ⊢
  obtain ⟨e, he, rfl⟩ := key
  exact ⟨e, he, rfl⟩

theorem onlyWithStanding (c : Code) (L : Layer) : (design c).OnlyWithStanding L := by
  intro s _ a _ x hx
  change mayB s a.who .change L x = true
  have hne : saysB (step c s a) L x ≠ saysB s L x := fun e => hx (by
    show saysOf (saysB (step c s a) L x) = saysOf (saysB s L x)
    rw [e])
  obtain ⟨w, ch, i, rfl, hj, e, he, rfl⟩ := says_step_of_ne c s a L x hne
  simp only [judge, judgeRule, Bool.and_eq_true, List.all_eq_true] at hj
  exact (hj.2.1.2 e he).1
theorem pointsKeep (c : Code) : (design c).PointsKeep := by
  refine ⟨?_, ?_⟩
  · intro s hs L
    have hI := (inv_of_reach c hs).1
    funext x
    show saysOf (saidAtB s L (recordOf s L).length x) = saysOf (saysB s L x)
    unfold saidAtB saysB recordOf
    rw [List.length_map, List.take_length, ← hI L]
  · intro s _ a _ L n hn
    funext x
    show saysOf (saidAtB (step c s a) L n x) = saysOf (saidAtB s L n x)
    unfold saidAtB
    have hn' : n ≤ (s.get L).line.length := by simpa [recordOf] using hn
    rw [step_line, List.take_append_of_le_length hn']

theorem refusedChangesNothing (c : Code) : (design c).RefusedChangesNothing := by
  intro s hs a _ hj
  change ¬ judge c s a = true at hj
  have hI := inv_of_reach c hs
  have hst := step_refused c s a (by simpa using hj)
  have hk : Keeps offLine s (step c s a) := by
    rw [hst]; exact Keeps.modify _ _ _ (fun _ => rfl)
  have hh : (step c s a).here = s.here := by rw [hst]; rfl
  have hl : ∀ B, ∃ rest, ((step c s a).get B).line = (s.get B).line ++ rest :=
    fun B => ⟨_, step_line c s a B⟩
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro L; funext x
    show saysOf (saysB s L x) = saysOf (saysB (step c s a) L x)
    rw [saysB_of_keeps hk]
  · intro L; funext x
    show saysOf (readsB s L x) = saysOf (readsB (step c s a) L x)
    rw [readsB_of_keeps hk hl hI.2.1]
  · intro L
    show (s.get L).below.map (·.1) = ((step c s a).get L).below.map (·.1)
    rw [(keeps_fields hk L).2.2.2.1]
  · intro L B
    show stayOf (s.get L) B = stayOf ((step c s a).get L) B
    simp only [stayOf, (keeps_fields hk L).2.2.2.1]
  · intro p dd L x
    show mayB s p _ L x = true ↔ mayB (step c s a) p _ L x = true
    rw [mayB_of_keeps hk]
  · intro p dd L x q
    show cameFromB s p _ L x q = true ↔ cameFromB (step c s a) p _ L x q = true
    rw [cameFromB_of_keeps hk]
  · intro p dd L x q
    show lentB s p _ L x q = true ↔ lentB (step c s a) p _ L x q = true
    rw [lentB_of_keeps hk]
  · intro p L
    show holdsB s p L = true ↔ holdsB (step c s a) p L = true
    rw [holdsB_of_keeps hk]
  · intro L
    show (s.get L).number = ((step c s a).get L).number
    rw [(keeps_fields hk L).2.2.1]
  · intro p L
    show answersForB s p L = true ↔ answersForB (step c s a) p L = true
    rw [answersForB_of_keeps hk hh]
  · intro L x; exact Iff.rfl
  · intro p
    show hereB s p = true ↔ hereB (step c s a) p = true
    simp only [hereB, hh]
theorem actsChangeOnlyTheirLayer (c : Code) : (design c).ActsChangeOnlyTheirLayer := by
  intro s hs a _ L hL
  change L ≠ a.line at hL
  have hI := inv_of_reach c hs
  have hg := step_get_ne c s a hL
  have hground : L = .ground → (step c s a).get .ground = s.get .ground := by
    intro e; subst e; exact hg
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro x
    show saysOf (saysB (step c s a) L x) = saysOf (saysB s L x)
    simp only [saysB, hg]
  · intro p dd x
    show mayB (step c s a) p _ L x = true ↔ mayB s p _ L x = true
    simp only [mayB, hg]
  · intro p dd x q
    show cameFromB (step c s a) p _ L x q = true ↔ cameFromB s p _ L x q = true
    by_cases he : L = .ground
    · subst he; simp only [cameFromB, holdsB, hg]
    · simp [cameFromB, he, hg]
  · intro p dd x q
    show lentB (step c s a) p _ L x q = true ↔ lentB s p _ L x q = true
    simp only [lentB, hg]
  · show ((step c s a).get L).below.map (·.1) = (s.get L).below.map (·.1)
    rw [hg]
  · intro B
    show stayOf ((step c s a).get L) B = stayOf (s.get L) B
    rw [hg]
  · intro p
    show holdsB (step c s a) p L = true ↔ holdsB s p L = true
    simp only [holdsB, hg]
  · show ((step c s a).get L).number = (s.get L).number
    rw [hg]
  · intro p
    show answersForB (step c s a) p L = true ↔ answersForB s p L = true
    have hr : answersRule (step c s a) p L = answersRule s p L := by
      cases L <;> simp only [answersRule, maySomeB, holdsB, agentAnswerers, hg]
    by_cases he : L = .ground
    · subst he
      simp only [answersForB, hr, bne_self_eq_false, Bool.false_or]
      cases hrule : answersRule s p .ground
      · simp
      · have h1 := here_of_answersRule_ground hI.2.2.2 hrule
        have h2 : hereB (step c s a) p = true := by
          rcases (hereB_iff s p).mp h1 with hb | hb
          · simp [hereB, hb]
          · simp [hereB, here_step c s a p hb]
        simp [h1, h2]
    · simp [answersForB, hr, he]
end Softland.M1

#print axioms Softland.M1.recordGrows
#print axioms Softland.M1.everyActKept
#print axioms Softland.M1.namesOnlyEarlier
#print axioms Softland.M1.onlyWithStanding
#print axioms Softland.M1.pointsKeep
#print axioms Softland.M1.refusedChangesNothing
#print axioms Softland.M1.actsChangeOnlyTheirLayer
