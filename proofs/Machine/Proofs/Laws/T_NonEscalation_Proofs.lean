import Machine.Laws.T_NonEscalation
import Machine.Proofs.Grounding

/-!
# T. Non-escalation (`Machine/Laws/T_NonEscalation.lean`)

`nonEscalation` is false on the frozen core d7a609cc, and is proved false here
(`nonEscalation_false`): part 4 asks every taken `.lent` start to carry a
right (`st.payload = .body (.right r)`), and the core takes the lend of a hand
of a piece of the policy to the sender's own agent (law 22), which starts a
`.lent` item whose payload is the piece (`payloadOk`, `.lent, .body (.piece _)`).
The case is the base, run on `pieceLendPre` of `Proofs/Grounding.lean`.

Beside it, part 2 (keys) is proved as a theorem of its own.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.TNonEscalation
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs Machine.Laws

theorem begunBase : aBase3.wellBegun = true := by decide

theorem lendDefaults :
    voicesAtTheirDefaults (runBase .v3 aBase3 pieceLendPre).1.state = true := by decide

theorem lendTaken :
    (runBase .v3 aBase3 pieceLendPre).1.answer .v3 (runBase .v3 aBase3 pieceLendPre).2
      (f008LendHand.atBasePoint (runBase .v3 aBase3 pieceLendPre).2.length) =
        .judged .taken := by decide

/-- Law 24 (part 4), against law 22: false. D, who holds the hand of the cap
(`handTo 660`), lends it to her agent 9; the lend is taken, and the item it
starts is `.lent` with a piece for its payload, not a right. -/
theorem nonEscalation_false : ¬ Machine.Laws.nonEscalation := by
  intro h
  obtain ⟨h1, -⟩ := h
  have := (h1 aBase3 begunBase).2 pieceLendPre f008LendHand lendDefaults lendTaken
  obtain ⟨-, -, -, h4⟩ := this
  have hst : ∀ st ∈ f008LendHand.starts,
      st ∈ (f008LendHand.atBasePoint (runBase .v3 aBase3 pieceLendPre).2.length).starts :=
    fun st h => h
  obtain ⟨it, q, r, -, -, -, -, -, hp, -⟩ :=
    h4 (f008LendHand.starts.head (by decide)) (hst _ (List.head_mem _)) (Or.inr rfl)
  cases hp

/-- Part 2: a key that a taken act starts is for its own sender, who is a
person. -/
theorem nonEscalation_keys :
    inEveryLine (fun base l a => l.answer Table.v3 base a = .judged .taken →
      ∀ st ∈ a.starts, st.kind = .key →
        st.holder = a.sender.who ∧ st.holder.isPerson = true) := by
  have key : ∀ {base : BaseRecord} {s : State} {a : Act}, judge Table.v3 base s a = .taken →
      ∀ st ∈ a.starts, st.kind = .key →
        st.holder = a.sender.who ∧ st.holder.isPerson = true := by
    intro base s a hj st hst hk
    have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
    have e1 : codeStarter Table.v3 .key (Table.v3.entry .key).startedBy = .ownKey := rfl
    unfold startBacked at hb
    rw [hk] at hb
    simp only [e1] at hb
    simp only [Bool.and_eq_true] at hb
    have h2 := hb.2
    revert h2
    cases hh : st.holder with
    | person p =>
      intro h2
      simp only [Bool.and_eq_true, beq_iff_eq] at h2
      exact ⟨h2.1.symm, rfl⟩
    | _ => intro h2; cases h2
  intro s _
  exact ⟨fun base h a ha => key (answer_taken ha), fun h a ha => key (answer_taken ha)⟩

end Machine.Proofs.TNonEscalation
