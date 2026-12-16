import Machine.Laws.T_NonEscalation
import Machine.Contract

/-!
# T. Non-escalation (`Machine/Laws/T_NonEscalation.lean`), run 4, tier 1

`nonEscalation` is not closed (see the report): part 1 needs the record to hold,
for every voice in the state, a taken act of its owner that started it (an
invariant of the whole record that no lemma of the contract gives), and part 5
needs the clock's items (`answers`, `openChallengesBy`) followed through a step.
What is here are two clauses of it that the contract carries, each proved of
the judge for `Table.v5` and stated of the next act at any line (a stronger form
than `nextActAt`): part 2 (a key a taken act starts is its sender's, a person)
and the first clause of part 3 (a hand a taken act starts goes to a person).
Both go through the contract.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.T_NonEscalation
open Machine Machine.Contract

/-- Made ids change only the ids of the starts: each start of `a` has one in
`Table.v5.idsOf a` with the same kind, holder and payload. -/
theorem madeStarts_mem (x : ActId) :
    ∀ (i : Nat) (l : List Start) (st : Start), st ∈ l →
      ∃ st' ∈ madeStarts x i l, st'.kind = st.kind ∧ st'.holder = st.holder ∧
        st'.payload = st.payload
  | _, [], _, h => by cases h
  | i, s :: rest, st, h => by
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨{ st with id := ⟨x, i⟩ }, List.mem_cons_self .., rfl, rfl, rfl⟩
    · obtain ⟨st', hm, e⟩ := madeStarts_mem x (i + 1) rest st h
      exact ⟨st', List.mem_cons_of_mem _ hm, e⟩

theorem idsOf_starts_mem (a : Act) (st : Start) (h : st ∈ a.starts) :
    ∃ st' ∈ (Table.v5.idsOf a).starts, st'.kind = st.kind ∧ st'.holder = st.holder ∧
      st'.payload = st.payload := by
  have : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl
  rw [this]
  exact madeStarts_mem a.id 0 a.starts st h

/-- Law 32's neighbour, part 2: a key that a taken act starts is for its own
sender, who is a person. Through the contract (`judge_taken_backed`,
`Backed_starts`, `startBacked_starterOk`). -/
theorem keys_of_taken {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) :
    ∀ st ∈ a.starts, st.kind = .key →
      st.holder = a.sender.who ∧ st.holder.isPerson = true := by
  intro st hst hk
  obtain ⟨st', hst', ek, eh, -⟩ := idsOf_starts_mem a st hst
  have hb := Backed_starts (judge_taken_backed hj) st' hst'
  have h2 := startBacked_starterOk hb
  unfold starterOk at h2
  rw [ek, hk] at h2
  have e1 : codeStarter Table.v5 .key (Table.v5.entry .key).startedBy = .ownKey := rfl
  dsimp only at h2
  simp only [e1, Bool.and_eq_true] at h2
  rw [eh] at h2
  revert h2
  cases hh : st.holder with
  | person p =>
    intro h2
    simp only [Bool.and_eq_true, beq_iff_eq] at h2
    rw [idsOf_sender] at h2
    exact ⟨h2.1.symm, rfl⟩
  | _ => intro h2; cases h2

/-- Part 3, its first clause: a hand of a piece of the policy that a taken act
starts goes to a person (law 22). From `payloadOk`'s `.hand` row. -/
theorem handsToPersons_of_taken {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) :
    ∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true := by
  intro st hst hk
  obtain ⟨st', hst', ek, eh, -⟩ := idsOf_starts_mem a st hst
  have hb := Backed_starts (judge_taken_backed hj) st' hst'
  have hp := startBacked_payloadOk hb
  unfold payloadOk at hp
  rw [ek, hk] at hp
  rw [← eh]
  revert hp
  cases st'.payload with
  | body b =>
    cases b with
    | piece k => simp only [Bool.and_eq_true]; exact fun h => h.2
    | _ => intro h; cases h
  | _ => intro h; cases h

end Machine.Proofs.Ed3.T_NonEscalation
