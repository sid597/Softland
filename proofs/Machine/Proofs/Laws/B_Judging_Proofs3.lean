import Machine.Laws.B_Judging
import Machine.Proofs.Laws.B_Judging_Proofs2

/-!
# Section B (judging): third file, against the frozen core

Proved: `nobodyElseUsesHerIds` (law 54). An act that is answered again or
gets the word that its id is used passed `idOk` (its id's sender is its
sender), and `Line.held` finds only a record entry whose act also passed
`idOk` under the same id: so both senders are the id's sender.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.BJudging3
open Machine Machine.Laws

/-- What `Line.answer` says, when it is not a judgment: the act passed `idOk`
and the line holds its id. -/
theorem answer_held {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer Table.v3 base a = .used ∨ ∃ v, l.answer Table.v3 base a = .again v) :
    a.idOk = true ∧ ∃ j, l.held a.id = some j := by
  unfold Line.answer at h
  simp only [show Table.v3.idsOnce = true from rfl, Bool.not_true, Bool.false_eq_true,
    ite_false] at h
  cases hi : a.idOk with
  | false => simp [hi] at h
  | true =>
    refine ⟨rfl, ?_⟩
    cases hh : l.held a.id with
    | some j => exact ⟨j, rfl⟩
    | none =>
      simp only [hi, hh, Bool.not_true, Bool.false_eq_true, ite_false] at h
      split at h <;> simp at h

/-- Law 54. "The gate checks the sender's half, so nobody else can use her ids." -/
theorem nobodyElseUsesHerIds : Machine.Laws.nobodyElseUsesHerIds := by
  intro base l a h
  obtain ⟨hok, j, hj⟩ := answer_held h
  unfold Line.held at hj
  have hmem := List.mem_of_find?_eq_some hj
  have hp := List.find?_some hj
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  obtain ⟨hid, hjok⟩ := hp
  refine ⟨j, hmem, hid, ?_⟩
  unfold Act.idOk at hok hjok
  simp only [Bool.and_eq_true, beq_iff_eq] at hok hjok
  rw [← hjok.1, ← hok.1, hid]

end Machine.Proofs.BJudging3
