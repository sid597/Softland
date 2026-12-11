import Softland.M1.Proofs.Invariants

/-!
# M1 proofs: the answers that read no line's end

RUN 2, 11 December 2026. Two states whose layers differ only in their lines,
each line of the second beginning with the first's (`Keeps offLine s t` and a
prefix), give the same answer to every question of the design but the lines
and what is heard: what a layer says, who may what and whence, who holds and
answers, and, where every stay is on its line (`StaysOnLine`), what a read
gives. This is the half of `RefusedChangesNothing` that is not the frame.
And what I12 gives the sentences here: whoever answers for G by the verdict's
rule is here (`here_of_answersRule_ground`).

No library is used beyond Lean's own.
-/

namespace Softland.M1

/-- A layer without its line. -/
def offLine (ls : LS) : LS := { ls with line := [] }

theorem keeps_fields {s t : St} (h : Keeps offLine s t) (M : Layer) :
    (t.get M).says = (s.get M).says ∧ (t.get M).holders = (s.get M).holders ∧
    (t.get M).number = (s.get M).number ∧ (t.get M).below = (s.get M).below ∧
    (t.get M).closed = (s.get M).closed ∧ (t.get M).seers = (s.get M).seers ∧
    (t.get M).grants = (s.get M).grants ∧ (t.get M).answerers = (s.get M).answerers := by
  have e := h M
  have h1 := congrArg LS.says e
  have h2 := congrArg LS.holders e
  have h3 := congrArg LS.number e
  have h4 := congrArg LS.below e
  have h5 := congrArg LS.closed e
  have h6 := congrArg LS.seers e
  have h7 := congrArg LS.grants e
  have h8 := congrArg LS.answerers e
  exact ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩

section OffLine
variable {s t : St} (h : Keeps offLine s t)
include h

theorem mayB_of_keeps (p : Party) (dd : D) (L : Layer) (x : Thing) : mayB t p dd L x = mayB s p dd L x := by
  obtain ⟨-, h2, -, -, h5, h6, h7, -⟩ := keeps_fields h L
  simp only [mayB, startMayLS, beforeStartLS, h2, h5, h6, h7]

theorem maySomeB_of_keeps (p : Party) (dd : D) (L : Layer) : maySomeB t p dd L = maySomeB s p dd L := by
  obtain ⟨-, h2, -, -, h5, h6, h7, -⟩ := keeps_fields h L
  simp only [maySomeB, startMayLS, beforeStartLS, h2, h5, h6, h7]

theorem holdsB_of_keeps (p : Party) (L : Layer) : holdsB t p L = holdsB s p L := by
  simp only [holdsB, (keeps_fields h L).2.1]

theorem cameFromB_of_keeps (p : Party) (dd : D) (L : Layer) (x : Thing) (q : Party) :
    cameFromB t p dd L x q = cameFromB s p dd L x q := by
  simp only [cameFromB, (keeps_fields h L).2.2.2.2.2.2.1, holdsB_of_keeps h]

theorem lentB_of_keeps (p : Party) (dd : D) (L : Layer) (x : Thing) (q : Party) :
    lentB t p dd L x q = lentB s p dd L x q := by
  simp only [lentB, (keeps_fields h L).2.2.2.2.2.2.1]

theorem answersRule_of_keeps (p : Party) (L : Layer) : answersRule t p L = answersRule s p L := by
  obtain ⟨-, -, -, -, -, -, h7, h8⟩ := keeps_fields h L
  cases L <;> simp only [answersRule, maySomeB_of_keeps h, holdsB_of_keeps h, agentAnswerers, h7, h8]

theorem answersForB_of_keeps (hh : t.here = s.here) (p : Party) (L : Layer) :
    answersForB t p L = answersForB s p L := by
  simp only [answersForB, answersRule_of_keeps h, hereB, hh]

theorem saysB_of_keeps (L : Layer) (x : Thing) : saysB t L x = saysB s L x := by
  simp only [saysB, (keeps_fields h L).1]

end OffLine

/-- What a stay reads of a line that has only grown. -/
theorem saidAtB_of_prefix {s t : St} (B : Layer) (n : Nat) (x : Thing)
    (hl : ∃ rest, (t.get B).line = (s.get B).line ++ rest) (hn : n ≤ (s.get B).line.length) :
    saidAtB t B n x = saidAtB s B n x := by
  obtain ⟨rest, hr⟩ := hl
  unfold saidAtB
  rw [hr, List.take_append_of_le_length hn]

theorem beneath_of_keeps {s t : St} (h : Keeps offLine s t)
    (hl : ∀ B, ∃ rest, (t.get B).line = (s.get B).line ++ rest) (hs : StaysOnLine s)
    (L : Layer) (hs' : ∀ B n, (B, some n) ∈ (s.get L).below → n ≤ (s.get B).line.length)
    (holders : List Party) (x : Thing) :
    ∀ bl, (∀ e ∈ bl, e ∈ (s.get L).below) → beneath t holders x bl = beneath s holders x bl
  | [], _ => rfl
  | (B, o) :: rest, hb => by
    simp only [beneath]
    rw [beneath_of_keeps h hl hs L hs' holders x rest (fun e he => hb e (by simp [he]))]
    simp only [mayB_of_keeps h]
    cases o with
    | none => simp only [saysB_of_keeps h]
    | some n =>
      dsimp only
      rw [saidAtB_of_prefix B n x (hl B) (hs' B n (hb _ (by simp)))]

theorem readsB_of_keeps {s t : St} (h : Keeps offLine s t)
    (hl : ∀ B, ∃ rest, (t.get B).line = (s.get B).line ++ rest) (hs : StaysOnLine s)
    (L : Layer) (x : Thing) : readsB t L x = readsB s L x := by
  obtain ⟨h1, h2, -, h4, -⟩ := keeps_fields h L
  simp only [readsB, saysB_of_keeps h, h1, h2, h4]
  rw [beneath_of_keeps h hl hs L (hs L) _ x _ (fun e he => he)]

/-- **I12, as far as the sentences here need it.** Whoever answers for G by the rule
that the verdict on a reply reads is here: an agent always, a person because she
holds G or was given a "may" in it. -/
theorem here_of_answersRule_ground {s : St} (hP : PresentHere s) {p : Party}
    (h : answersRule s p .ground = true) : hereB s p = true := by
  simp only [answersRule, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at h
  obtain ⟨hk, hm⟩ := h
  rcases hk with hk | hk
  · have hp : p.isPerson = true := by simp [Party.isPerson, hk]
    have hpr : Present (s.get .ground) p := by
      simp only [maySomeB, startMayLS, beforeStartLS, seeRule, Bool.or_eq_true, Bool.and_eq_true,
        beq_iff_eq, List.any_eq_true] at hm
      rcases hm with (((hm | hm) | hm) | hm) | ⟨g, hg, hto, -⟩
      · exact Or.inl (by simpa using hm)
      · simp at hm
      · simp at hm
      · simp at hm
      · exact Or.inr ⟨g, hg, hto⟩
    simp [hereB, hP _ p hp hpr]
  · simp [hereB, Party.borrows, hk]

end Softland.M1
