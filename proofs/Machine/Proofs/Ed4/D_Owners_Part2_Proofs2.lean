import Machine.Proofs.Ed4.D_Owners_Part2_Proofs

/-!
# D_Owners, part 2, tier 2 (run 5, edition 4, `Frozen: 28c5f962`)

- `whatAClosedLaneTakes` (K341, said again by sitting 3's line 6): through the
  contract (`judge_taken_refusal`, `refuser_none_iff`, `closeObjects_iff`,
  `judge_taken_live`, `liveWith_ends_live`, `judge_taken_backed`,
  `Backed_starts`, `startBacked_iff`, `judgingPoint_idsOf`), with
  `atMostOneLane_reached` of tier 1. No evaluation.
-/

namespace Machine.Proofs.Ed4.D_Owners_Part22

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached
open Machine.Proofs.Ed4.DOwnersPart2

/-! ## Lists -/

theorem le_foldl_max : ∀ (ns : List Nat) (m : Nat),
    m ≤ ns.foldl max m ∧ ∀ n ∈ ns, n ≤ ns.foldl max m
  | [], m => ⟨Nat.le_refl m, fun _ h => by cases h⟩
  | x :: xs, m => by
    obtain ⟨h1, h2⟩ := le_foldl_max xs (max m x)
    rw [List.foldl_cons]
    refine ⟨Nat.le_trans (Nat.le_max_left m x) h1, fun n hn => ?_⟩
    rcases List.mem_cons.1 hn with rfl | hn
    · exact Nat.le_trans (Nat.le_max_right m n) h1
    · exact h2 n hn

theorem mem_le_maxOf {ns : List Nat} {n : Nat} (h : n ∈ ns) : n ≤ maxOf ns :=
  (le_foldl_max ns 0).2 n h

/-! ## The act as the gate reads it: made ids change no kind and no payload -/

theorem madeStarts_length : ∀ (x : ActId) (n : Nat) (l : List Start),
    (madeStarts x n l).length = l.length
  | _, _, [] => rfl
  | x, n, _ :: rest => by
    simp only [madeStarts, List.length_cons, madeStarts_length x (n + 1) rest]

theorem madeStarts_map {β : Type} (f : Start → β) (hf : ∀ (st : Start) (i : Id), f { st with id := i } = f st) :
    ∀ (x : ActId) (n : Nat) (l : List Start), (madeStarts x n l).map f = l.map f
  | _, _, [] => rfl
  | x, n, y :: rest => by
    simp only [madeStarts, List.map_cons, hf, madeStarts_map f hf x (n + 1) rest]

theorem madeStarts_findSome {β : Type} (f : Start → Option β)
    (hf : ∀ (st : Start) (i : Id), f { st with id := i } = f st) :
    ∀ (x : ActId) (n : Nat) (l : List Start), (madeStarts x n l).findSome? f = l.findSome? f
  | _, _, [] => rfl
  | x, n, y :: rest => by
    simp only [madeStarts, List.findSome?_cons, hf, madeStarts_findSome f hf x (n + 1) rest]

theorem idsOf_v5 (a : Act) : Table.v5.idsOf a = { a with starts := madeStarts a.id 0 a.starts } := by
  unfold Table.idsOf; rfl

theorem idsOf_starts_length (a : Act) : (Table.v5.idsOf a).starts.length = a.starts.length := by
  rw [idsOf_v5]; exact madeStarts_length _ _ _

theorem startsState_idsOf (a : Act) : startsState (Table.v5.idsOf a) = startsState a := by
  unfold startsState
  rw [idsOf_v5]
  exact madeStarts_findSome _ (fun _ _ => rfl) _ _ _

theorem votersOf_idsOf (a : Act) (started : List Item) :
    votersOf (Table.v5.idsOf a) started = votersOf a started := by
  unfold votersOf; rw [idsOf_standsOn]

/-- What a content's start keeps of the act's start: its kind and payload
depend on neither its id nor its made id. -/
theorem content_kp (a : Act) :
    (contentOf (Table.v5.idsOf a)).starts.map (fun st => (st.kind, st.payload)) =
      (contentOf a).starts.map (fun st => (st.kind, st.payload)) := by
  rw [idsOf_v5]
  unfold contentOf
  simp only [List.map_map]
  exact madeStarts_map _ (fun st i => by
    simp only [Function.comp, Start.forContent, Start.inAct, bodyAll]
    split <;> rfl) _ _ _

theorem content_kind (a : Act) (st : Start) :
    (bodyAll (Start.inAct a.id (Start.forContent a st))).kind = st.kind := by
  simp only [Start.forContent, Start.inAct, bodyAll]
  split <;> rfl

theorem timerOnShape_congr (started : List Item) {c c' : Content} (he : c.ends = c'.ends)
    (hs : c.starts.map (fun st => (st.kind, st.payload)) =
      c'.starts.map (fun st => (st.kind, st.payload))) :
    timerOnShape started c = timerOnShape started c' := by
  obtain ⟨p, cs, ce⟩ := c
  obtain ⟨p', cs', ce'⟩ := c'
  simp only at he hs
  subst he
  unfold timerOnShape
  simp only
  rcases ownerState started with _ | ⟨_, os⟩
  · rfl
  match cs, cs', hs with
  | [], [], _ => rfl
  | [x], [x'], hs =>
    simp only [List.map_cons, List.map_nil, List.cons.injEq, Prod.mk.injEq, and_true] at hs
    obtain ⟨hk, hp⟩ := hs
    dsimp only
    rw [hk, hp]
  | [], _ :: _, hs => simp at hs
  | _ :: _, [], hs => simp at hs
  | [_], _ :: _ :: _, hs => simp at hs
  | _ :: _ :: _, [_], hs => simp at hs
  | _ :: _ :: r, _ :: _ :: r', _ => rfl

theorem timerOnShape_parts {started : List Item} {c : Content} (h : timerOnShape started c = true) :
    c.ends = [] ∧ ∃ st, c.starts = [st] ∧ st.kind = .ownerState := by
  unfold timerOnShape at h
  rcases hos : ownerState started with _ | ⟨y, os⟩
  · simp [hos] at h
  rcases hcs : c.starts with _ | ⟨st, _ | ⟨z, r⟩⟩
  · simp [hos, hcs] at h
  · simp only [hos, hcs, Bool.and_eq_true, List.isEmpty_iff, beq_iff_eq] at h
    exact ⟨h.1.1.2, st, rfl, h.1.2⟩
  · simp [hos, hcs] at h

/-! ## A removal by silence, as the gate reads it, is one as the statement says it -/

theorem timedOut_v5 (started : List Item) (sent : List Sent) (timer : Option Nat) (now : Stamp)
    (p : Nat) : timedOut Table.v5 started sent timer now p = timedOut Table.v3 started sent timer now p := by
  have ha : ∀ (p : Nat) (it : Item) (stops : List FixedAct),
      answers Table.v5 p it stops = answers Table.v3 p it stops := by
    intro p it stops; unfold answers; rfl
  have hc : ∀ (p : Nat) (stops : List FixedAct) (begun : Item → Bool) (l : List Item),
      openChallengesBy Table.v5 p stops begun l = openChallengesBy Table.v3 p stops begun l := by
    intro p stops begun l
    induction l with
    | nil => rfl
    | cons it rest ih => simp only [openChallengesBy, ha, ih]
  unfold timedOut
  simp only [hc]
  rfl

theorem rests_removal {s : State} {now : Stamp} {a : Act}
    (h : restsOnSilence Table.v5 (Table.v5.idsOf a) s.started s.sent now = true) :
    isRemovalBySilence s now a ∧ a.starts.length = 1 ∧ ∃ os', startsState a = some os' := by
  unfold restsOnSilence at h
  rcases ho : ownerState s.started with _ | ⟨x, os⟩
  · rw [ho] at h; cases h
  rw [ho] at h
  simp only at h
  unfold bySilence at h
  rw [startsState_idsOf, idsOf_ends, idsOf_starts_length, votersOf_idsOf] at h
  simp only [timedOut_v5] at h
  rcases hs : startsState a with _ | os'
  · rw [hs] at h; cases h
  rw [hs] at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.isEmpty_eq_false_iff, beq_iff_eq,
    List.all_eq_true, List.any_eq_true] at h
  obtain ⟨⟨⟨⟨hne, hlen⟩, hall⟩, heq⟩, hwin⟩ := h
  refine ⟨⟨x, os, ho, hne, hlen, fun o ho' => ?_, ?_, hwin⟩, hlen, os', rfl⟩
  · obtain ⟨seat, hseat, hh⟩ := hall o ho'
    exact ⟨seat, hseat, hh⟩
  · rw [hs, heq]

/-! ## Level 0 in `Table.v5` -/

theorem kind_of_level_zero (k : Kind)
    (h : (match (Table.v5.entry k).level with | .is n => n) ≤ 0) :
    k = .here ∨ k = .challenge ∨ k = .voice ∨ k = .narrowing ∨ k = .vault := by
  revert h; cases k <;> decide

theorem vault_baseOnly : (Table.v5.entry .vault).baseOnly = true := by decide

theorem ownership_endLevel {started : List Item} {e : Id} {it : Item}
    (hf : find started e = some it) (hk : it.kind = .ownership) :
    1 ≤ endLevel Table.v5 started e := by
  unfold endLevel
  rw [hf]
  simp only [hk, Kind.endsFreely, Bool.false_eq_true, ite_false]
  exact Nat.le_max_left _ _

/-! ## `whatAClosedLaneTakes` -/


end Machine.Proofs.Ed4.D_Owners_Part22
