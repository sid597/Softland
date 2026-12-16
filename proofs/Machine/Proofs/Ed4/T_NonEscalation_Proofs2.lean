import Machine.Laws.T_NonEscalation
import Machine.Contract

/-!
# T. Non-escalation (`Machine/Laws/T_NonEscalation.lean`), run 5, tier 2, on `Frozen: 28c5f962`

`nonEscalation` is **not closed** (see `R5/sections/T_NonEscalation-prove2.md`).
What is here is part 4's first clause, proved of the judge of `Table.v5` and
stated of any state (stronger than `nextActAt`): a give, or a lend of a right
(not of a hand, not of the right to make lanes), that a taken act starts comes
from a live item its sender holds, gives no more than her right there now,
asks the right to give of anyone but herself and her own agent as the base
keeps it, and a give to everyone comes from her own ownership. Through the
contract (`judge_taken_backed`, `Backed_starts`, `startBacked_starterOk`,
`judge_taken_live`, `liveWith_iff`, `judgingPoint_idsOf`). Tier 1's
`keys_of_taken` (part 2) and `handsToPersons_of_taken` (part 3, first clause)
are in `T_NonEscalation_Proofs.lean`. Nothing below says `nonEscalation`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.T_NonEscalation2
open Machine Machine.Contract Machine.Laws

/-- Made ids change only a start's id. -/
theorem madeStarts_mem_with (x : ActId) :
    ∀ (i : Nat) (l : List Start) (st : Start), st ∈ l →
      ∃ j, { st with id := j } ∈ madeStarts x i l
  | _, [], _, h => by cases h
  | i, s :: rest, st, h => by
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨⟨x, i⟩, List.mem_cons_self ..⟩
    · obtain ⟨j, hm⟩ := madeStarts_mem_with x (i + 1) rest st h
      exact ⟨j, List.mem_cons_of_mem _ hm⟩

theorem idsOf_starts_with (a : Act) (st : Start) (h : st ∈ a.starts) :
    ∃ j, { st with id := j } ∈ (Table.v5.idsOf a).starts :=
  madeStarts_mem_with a.id 0 a.starts st h

theorem stood_idsOf (a : Act) (started : List Item) :
    stood (Table.v5.idsOf a) started = stood a started := by
  simp only [stood, idsOf_standsOn, idsOf_sender]

/-- An item found among what the act stands on and its sender holds. -/
theorem of_stood_find {a : Act} {started : List Item} {i : Id} {it : Item}
    (h : (stood a started).find? (fun x => x.id == i) = some it) :
    it ∈ started ∧ it.id = i ∧ it.heldBy a.sender.who = true ∧ i ∈ a.standsOn ∧
      find started i = some it := by
  have hm := List.mem_of_find?_eq_some h
  have hi := List.find?_some h
  simp only [beq_iff_eq] at hi
  unfold stood at hm
  rw [List.mem_filter, List.mem_filterMap] at hm
  obtain ⟨⟨j, hj, hf⟩, hh⟩ := hm
  have hj' := List.find?_some (by unfold find at hf; exact hf)
  simp only [beq_iff_eq] at hj'
  have e : j = i := hj'.symm.trans hi
  subst e
  exact ⟨List.mem_of_find?_eq_some (by unfold find at hf; exact hf), hi, hh, hj, hf⟩

/-- An id a taken act stands on, found in the state, stands (`liveWith`). -/
theorem stands_of_taken {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 base s a = .taken) {i : Id} {it : Item}
    (hi : i ∈ a.standsOn) (hf : find s.started i = some it) :
    stands s.started s.ended i = true := by
  have hl := (liveWith_iff.mp (judge_taken_live hj)).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi)
  rw [hf] at hl
  simp only [Option.isNone_some, Bool.and_false, Bool.false_eq_true, false_or,
    Bool.and_eq_true] at hl
  exact hl.1.1

/-- The agents the judge reads (its sign-ins at the judging point) are the
statement's (`policyFor`). -/
theorem siOf_agents (b : BaseRecord) (s : State) (a : Act) :
    (siOf Table.v5 b s a).agents = (policyFor b s a).agents := by
  unfold siOf nowOf policyFor
  rw [judgingPoint_idsOf]
  rfl

/-- Part 4, its first clause (law 24, D6): what a taken give or lend of a right
passes on. -/
theorem passes_of_taken {b : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 b s a = .taken) :
    ∀ st ∈ a.starts, (st.kind = .given ∨ (st.kind = .lent ∧ (∀ k, st.payload ≠ .body (.piece k)) ∧
          st.payload ≠ .body .none)) →
        ∃ it q r, it ∈ s.started ∧ st.src = some it.id ∧ it.heldBy a.sender.who = true ∧
          stands s.started s.ended it.id = true ∧
          rightNow s.started it a.place = some q ∧
          st.payload = .body (.right r) ∧ r.within q = true ∧
          (st.holder ≠ a.sender.who → toHerOwnAgent b s a st = false → q.give = true) ∧
          (st.kind = .given → st.holder = .everyone →
            it.kind = .ownership ∧ it.holder = a.sender.who) := by
  intro st hst hk
  obtain ⟨j, hst'⟩ := idsOf_starts_with a st hst
  have h2 := startBacked_starterOk (Backed_starts (judge_taken_backed hj) _ hst')
  unfold starterOk at h2
  rw [stood_idsOf, idsOf_place, idsOf_sender] at h2
  dsimp only at h2
  -- the item she gives or lends from
  cases hI : (st.src.bind fun i => (stood a s.started).find? (fun x => x.id == i)) with
  | none =>
    rw [hI] at h2
    rcases hk with hk | ⟨hk, hpc, hpn⟩
    · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .give := by
        rw [hk]; rfl
      rw [e] at h2; dsimp only at h2; split at h2 <;> simp_all
    · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
        rw [hk]; rfl
      rw [e] at h2; dsimp only at h2; split at h2 <;> simp_all
  | some it =>
    rw [hI] at h2
    obtain ⟨i, hsrc, hfind⟩ := Option.bind_eq_some_iff.mp hI
    obtain ⟨hmem, hid, hheld, hsOn, hf⟩ := of_stood_find hfind
    have hstands := stands_of_taken hj hsOn hf
    subst hid
    cases hR : rightNow s.started it a.place with
    | none =>
      rcases hk with hk | ⟨hk, hpc, hpn⟩
      · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .give := by
          rw [hk]; rfl
        rw [e] at h2; dsimp only [Option.bind] at h2; rw [hR] at h2; split at h2 <;> simp_all
      · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
          rw [hk]; rfl
        rw [e] at h2; dsimp only [Option.bind] at h2; rw [hR] at h2; split at h2 <;> simp_all
    | some q =>
      rcases hk with hk | ⟨hk, hpc, hpn⟩
      · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .give := by
          rw [hk]; rfl
        rw [e] at h2; dsimp only [Option.bind] at h2; rw [hR] at h2
        split at h2
        · rename_i n r it' s' hh hp hit hq
          cases hit; cases hq
          simp only [Bool.and_eq_true] at h2
          exact ⟨it, q, r, hmem, hsrc, hheld, hstands, hR, hp, h2.1.1.2, fun _ _ => h2.1.1.1.2,
            fun _ he => by rw [hh] at he; cases he⟩
        · rename_i r it' s' hh hp hit hq
          cases hit; cases hq
          simp only [Bool.and_eq_true, beq_iff_eq] at h2
          exact ⟨it, q, r, hmem, hsrc, hheld, hstands, hR, hp, h2.1.2, fun _ _ => h2.1.1.2,
            fun _ _ => ⟨h2.1.1.1.1, h2.1.1.1.2⟩⟩
        · simp at h2
      · have e : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
          rw [hk]; rfl
        rw [e] at h2; dsimp only [Option.bind] at h2; rw [hR] at h2
        split at h2
        · rename_i r it' s' hp hit hq
          cases hit; cases hq
          simp only [Bool.and_eq_true] at h2
          refine ⟨it, q, r, hmem, hsrc, hheld, hstands, hR, hp, h2.1.1.2, ?_, fun hg => ?_⟩
          · intro hne hown
            have hm := h2.1.2
            unfold toHerOwnAgent at hown
            rw [← siOf_agents] at hown
            revert hm hown
            cases st.holder with
            | person n => simp only [Bool.and_eq_true]; exact fun _ h => h.1
            | agent n =>
              cases a.sender.who with
              | person p => intro h h'; simp_all
              | _ => simp
            | reaction n => exact fun _ h => h
            | system => simp
            | everyone => simp
          · rw [hk] at hg; cases hg
        · simp_all
        · simp_all
        · simp at h2

end Machine.Proofs.Ed4.T_NonEscalation2
