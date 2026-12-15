import Machine.Laws.T_NonEscalation
import Machine.Proofs.Grounding
import Machine.LawsPairs.T_NonEscalation

/-!
# T. Non-escalation (`Machine/Laws/T_NonEscalation.lean`)

`nonEscalation`, as mended after neon (part 4 of rights only, part 1 on
`takesTHere`, part 3 on hands and lent hands, part 5 of reached lines), is
false on the frozen core d7a609cc, and is proved false here
(`nonEscalation_false`), through part 3. A well-begun state may hold a hand
of a piece of the policy held by an agent: `State.wellBegun` asks nothing of a
hand's holder. Agent 9 changes the global rules standing on it, with no voice;
the core takes the change (`.winningOrHanded`: the sender stands on a hand of
the piece), and part 3 asks the hand it stands on to be held by a person. No
history is run: the line is the begun state itself, beside the base `b3Ag`.

The case before neon (`.lent` of a piece in part 4) no longer breaks it: part 4
now covers a lend of a right only.

Beside it, part 2 (keys) and the first clause of part 3 (a taken hand goes to
a person) are proved as theorems of their own.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.TNonEscalation
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs Machine.Laws

/-- A hand of the global rules, held by agent 9, in the begun state. -/
def agHand : Item :=
  { id := 660, kind := .hand, holder := .agent 9, payload := .body (.piece .globalRule),
    place := .policy }

/-- `aBase3` with that hand. -/
def agBase : State := { aBase3 with started := aBase3.started ++ [agHand] }

/-- Agent 9 changes the global rules, standing on its hand, with no voice. -/
def agSet : Act :=
  { id := own (agent 9) 663, sender := agent 9, place := .policy,
    starts := [{ id := 663, kind := .globalRule, holder := .agent 9,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := [660] }

theorem agBegun : agBase.wellBegun = true := by decide

theorem agDefaults : voicesAtTheirDefaults (run .v3 b3Ag agBase []).state = true := by decide

theorem agTaken : (run .v3 b3Ag agBase []).answer .v3 b3Ag agSet = .judged .taken := by decide

theorem agStandsOn : standsOnPieceOf (run .v3 b3Ag agBase []).state agSet .globalRule = true := by
  decide

theorem agStood : stood agSet (run .v3 b3Ag agBase []).state.started = [agHand] := by decide

/-- Part 3, against a hand held by an agent in the begun state: false. -/
theorem nonEscalation_false : ¬ Machine.Laws.nonEscalation := by
  intro h
  obtain ⟨h1, -⟩ := h agBase agBegun
  obtain ⟨hp, -⟩ := h1 b3Ag [] agSet agDefaults
  obtain ⟨-, -, ⟨-, -, h3⟩, -⟩ := hp agTaken
  obtain ⟨g, hg, -, -, hk⟩ := h3 .globalRule agStandsOn
  rw [agStood] at hg
  simp only [List.mem_singleton] at hg
  subst hg
  rcases hk with ⟨-, hp⟩ | ⟨hl, -⟩
  · cases hp
  · cases hl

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

/-- Part 3, its first clause: a hand of a piece of the policy that a taken act
starts goes to a person (law 22). From `payloadOk`'s `.hand` row. -/
theorem nonEscalation_handsToPersons :
    inEveryLine (fun base l a => l.answer Table.v3 base a = .judged .taken →
      ∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true) := by
  have key : ∀ {base : BaseRecord} {s : State} {a : Act}, judge Table.v3 base s a = .taken →
      ∀ st ∈ a.starts, st.kind = .hand → st.holder.isPerson = true := by
    intro base s a hj st hst hk
    have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
    unfold startBacked at hb
    simp only [Bool.and_eq_true] at hb
    have hp := hb.1.2
    unfold payloadOk at hp
    rw [hk] at hp
    revert hp
    cases st.payload with
    | body b =>
      cases b with
      | piece k => simp only [Bool.and_eq_true]; exact fun h => h.2
      | _ => intro h; cases h
    | _ => intro h; cases h
  intro s _
  exact ⟨fun base h a ha => key (answer_taken ha), fun h a ha => key (answer_taken ha)⟩

end Machine.Proofs.TNonEscalation
