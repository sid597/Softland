import Machine.Proofs.Ed4.Stuck_Proofs

/-! # Run 5, stage 3, the stuck tier, tier 2 (opus, max, on Sid's word)

Only: `aStoredRuleCanOnlyRefuse`, `anOwnerActIsJudgedByTheStateItLeaves`,
`aWellMadeStateStaysWellMade`, `aRemovalBySilenceIsTaken`. Tier 1's file
(`Stuck_Proofs.lean`) is imported, never changed. What this file holds is the
part of rows 3 and 5's full positive verdict that is closed: the invariant
that every owner state of a reached state sits on the fixed path in slot
(0, 0) (what `namesOk` and `stands` read of the state an owner act replaces),
and the refusers' half (`refusal … = none`) for an owner act as law 17 says
it. No `sorry`, no `native_decide`, no new axiom. -/

namespace Machine.Proofs.Ed4.Stuck2
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached Machine.Proofs.Ed4.Stuck

/-! ## The ids the gate makes -/

theorem mem_madeStarts {x : ActId} : ∀ {n : Nat} {l : List Start} {st : Start},
    st ∈ madeStarts x n l → ∃ st0 ∈ l, ∃ i, st = { st0 with id := i }
  | _, [], _, h => by simp [madeStarts] at h
  | n, st0 :: rest, st, h => by
    simp only [madeStarts, List.mem_cons] at h
    rcases h with rfl | h
    · exact ⟨st0, by simp, _, rfl⟩
    · obtain ⟨s1, hs1, i, rfl⟩ := mem_madeStarts h
      exact ⟨s1, by simp [hs1], i, rfl⟩

theorem length_madeStarts {x : ActId} : ∀ (n : Nat) (l : List Start),
    (madeStarts x n l).length = l.length
  | _, [] => rfl
  | n, _ :: rest => by simp [madeStarts, length_madeStarts (n + 1) rest]

theorem idsOf_v5 (a : Act) : Table.v5.idsOf a = { a with starts := madeStarts a.id 0 a.starts } :=
  rfl

theorem mem_idsOf_v5 {a : Act} {st : Start} (h : st ∈ (Table.v5.idsOf a).starts) :
    ∃ st0 ∈ a.starts, ∃ i, st = { st0 with id := i } := by
  rw [idsOf_v5] at h; exact mem_madeStarts h

/-! ## Every owner state of a reached state sits on the fixed path, in slot (0, 0)

What an owner act's `namesOk` reads of the state it replaces (its kind, its
place, its slot, that it is the latest of its slot) and what `stands` reads
of the id it stands on. By `reached_of_step`: a taken act's owner state sits
where the act sits (`placed`, the fixed path), and its slot is (0, 0) at the
first seat (`namingOk`'s `birth`) or the slot of the owner state it replaces
(`namesOk`). Contract: yes (`judge_taken_backed`, `judge_taken_live`,
`Backed_placed`, `Backed_starts`, `startBacked_iff`, `liveWith_iff`,
`mem_take_started`, `Line.step_state`). -/

def OwnerSlot (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownerState → it.place = .fixed ∧ it.slot = some (0, 0)

theorem placed_ownerState {a : Act} {started : List Item} (h : placed Table.v5 a started = true)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownerState) : a.place = .fixed := by
  have hs : (Table.v5.entry .ownerState).sits = .fixed := rfl
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at h
  have := h.1 st hst
  rw [hk, hs] at this
  cases hp : a.place <;> simp_all [Sits.admits]

theorem ownerSlot_step (b : BaseRecord) (l : Line) (a : Act) (h : OwnerSlot l.state) :
    OwnerSlot (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk
    · have hB := judge_taken_backed hj
      have hL := judge_taken_live hj
      have hk' : st.kind = .ownerState := by rw [← hts]; exact hk
      have hpf := placed_ownerState (Backed_placed hB) hst hk'
      refine ⟨hpl.trans hpf, ?_⟩
      have hsl : it.slot = st.slot := by rw [← hts]
      rw [hsl]
      have hn := (startBacked_iff.mp (Backed_starts hB st hst)).2.2.1
      have hnaming : (Table.v5.entry .ownerState).naming = .must := rfl
      simp only [namingOk, hk', hnaming, Bool.or_eq_true, Bool.and_eq_true, beq_iff_eq,
        Option.isSome_iff_exists] at hn
      rcases hn with ⟨y, hy⟩ | hs0
      · have hnm := (liveWith_iff.mp hL).2.2.2.2 st hst
        unfold namesOk at hnm
        rw [hy] at hnm
        cases hf : find l.state.started y with
        | none => simp [hf] at hnm
        | some it' =>
          simp only [hf, Bool.and_eq_true, beq_iff_eq] at hnm
          have hmem := (find_some hf).1
          have hk2 : it'.kind = .ownerState := by rw [hnm.1.1.1.1, hk']
          rw [← hnm.1.1.2]
          exact (h it' hmem hk2).2
      · exact hs0.2

theorem ownerSlot_empty (ln : LineOf) : OwnerSlot { line := ln } := by
  intro it hit; simp at hit

theorem ownerSlot_reached : ∀ s, Reached Table.v5 s → OwnerSlot s :=
  reached_of_step (ownerSlot_empty .base) (fun n => ownerSlot_empty (.lane n)) ownerSlot_step

/-! ## The refusers' half of an owner act's verdict

For an owner act as law 17 says it (`anOwnerActAsSaid`), on the fixed path,
within the ceiling, whose owner state meets laws 17 and 18, whose owners are
signed in and hold a key where the judge reads one, in a lane that is not
closed: no refuser objects. Contract: yes (`refuser_none_iff`, `codeObjects`,
`policyObjects`, `closeObjects`, `limitObjects`, `ruleObjects`). The one
hypothesis beyond the statement's, `hbase`, is what `codeObjects` reads where
the line is the base (`openFor … = .base`); see the report. -/

theorem judgingPoint_v5_v3 (s : State) (a : Act) :
    judgingPoint Table.v5 s (Table.v5.idsOf a) = judgingPoint Table.v3 s a := rfl

theorem ownerAct_starts_kinds {s : State} {a : Act} {x : Id} {os' : OwnerState}
    (hact : anOwnerActAsSaid s a x os') :
    ∀ st ∈ (Table.v5.idsOf a).starts, st.kind = .ownerState ∨
      (st.kind = .ownership ∧ st.slot = none) := by
  intro st hst
  obtain ⟨st0, h0, i, rfl⟩ := mem_idsOf_v5 hst
  rcases hact.2.2.2.1 st0 h0 with h | ⟨h1, -, h3, -⟩
  · exact Or.inl h
  · exact Or.inr ⟨h1, h3⟩

theorem filterMap_congr' {α β : Type} {f g : α → Option β} :
    ∀ {l : List α}, (∀ x ∈ l, f x = g x) → l.filterMap f = l.filterMap g
  | [], _ => rfl
  | x :: xs, h => by
    simp only [List.filterMap_cons]
    rw [h x (by simp), filterMap_congr' (fun y hy => h y (by simp [hy]))]

theorem oncePerSlot_ownerAct {s : State} {a : Act} {x : Id} {os' : OwnerState}
    (hact : anOwnerActAsSaid s a x os') : oncePerSlot (Table.v5.idsOf a) = true := by
  unfold oncePerSlot
  rw [idsOf_v5]
  simp only
  rw [madeStarts_filterMap _ (fun _ _ => rfl)]
  have hcongr : a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl))) =
      (a.starts.filter (fun st => st.kind == .ownerState)).filterMap
        (fun st => st.slot.map (fun sl => (st.kind, sl))) := by
    rw [List.filterMap_filter]
    apply filterMap_congr'
    intro st hst
    rcases hact.2.2.2.1 st hst with h | ⟨h1, -, h3, -⟩
    · simp [h]
    · simp [h1, h3]
  rw [hcongr]
  obtain ⟨st1, hst1⟩ := List.length_eq_one_iff.mp hact.2.1
  rw [hst1]
  simp only [decide_eq_true_eq]
  cases h : st1.slot <;> simp [h]

theorem ownership_ok {pol : Policy} {o : Open} {oss : List OwnerState} {st : Start} {p : Nat}
    (hp : st.holder = .person p) (hsi : pol.signedIn.contains p = true)
    (hkey : (o == .base || oss.any (·.signatures)) = true →
      pol.keys.any (fun k => k.1 == p) = true) :
    (st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           (pol.signedIn.contains p || (pol.deployOpen && pol.firstOwner == some (.person p))) &&
             (!(o == .base || oss.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false)) = true := by
  rw [hp]
  simp only [hsi, Bool.true_or, Bool.true_and]
  cases h : (o == .base || oss.any (·.signatures))
  · simp
  · simp [hkey h]

theorem ownerAct_refusal_none {b : BaseRecord} {l : Line} {a : Act} {x : Id} {os' : OwnerState}
    (hopen : openOf l.state ≠ .closed)
    (hmax : a.starts.length + a.ends.length + a.standsOn.length ≤ Table.v5.code.maxAct)
    (hact : anOwnerActAsSaid l.state a x os') (hplace : a.place = .fixed)
    (hmeets : os'.meetsLaws17And18 = true)
    (hown : ∀ st ∈ a.starts, st.kind = .ownership →
      ∃ p, st.holder = .person p ∧ p ∈ (policyFor b l.state a).signedIn ∧
        ((inBase Table.v5 l.state.started = true ∨ os'.signatures = true) →
          ∃ k, (p, k) ∈ (policyFor b l.state a).keys))
    (hbase : openFor Table.v5 l.state = .base → inBase Table.v5 l.state.started = true) :
    refusal Table.v5 b l.state a = none := by
  have hkinds := ownerAct_starts_kinds hact
  have hstates : statesOf (Table.v5.idsOf a) = [os'] := by rw [statesOf_idsOf]; exact hact.1
  have hpol : (polOf Table.v5 b l.state a).signedIn = (policyFor b l.state a).signedIn := rfl
  have hkeys : (polOf Table.v5 b l.state a).keys = (policyFor b l.state a).keys := rfl
  have hne : a.starts ≠ [] := by
    obtain ⟨i, hi⟩ := hact.2.2.1
    exact List.ne_nil_of_mem hi
  unfold refusal
  rw [refuser_none_iff]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · -- the code
    unfold codeObjects
    have hc : Table.v5.code.eachStart = true := rfl
    have hr : Table.v5.code.refuseEmpty = true := rfl
    simp only [hc, if_true, hstates, Bool.or_eq_false_iff]
    refine ⟨⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩, ?_⟩
    · rw [idsOf_v5]; simp only [length_madeStarts]; exact decide_eq_false (by omega)
    · rw [idsOf_v5, hr]
      cases hs : a.starts with
      | nil => exact absurd hs hne
      | cons s0 rest => simp [madeStarts]
    · rw [oncePerSlot_ownerAct hact]; rfl
    · have hl : lawfulState Table.v5.code os' = true := by
        have hp : Table.v5.code.perPerson = true := rfl
        simpa [lawfulState, OwnerState.meetsLaws17And18, hp] using hmeets
      simp [hl]
    · simp only [Bool.not_eq_false', List.all_eq_true]
      intro st hst
      by_cases hk : st.kind = .ownership
      · obtain ⟨st0, h0, i, rfl⟩ := mem_idsOf_v5 hst
        obtain ⟨p, hp, hsi, hkey⟩ := hown st0 h0 hk
        have hsi' : (polOf Table.v5 b l.state a).signedIn.contains p = true := by
          rw [hpol]; simpa using hsi
        refine ownership_ok (st := { st0 with id := i }) hp hsi' ?_
        intro hneed
        have : inBase Table.v5 l.state.started = true ∨ os'.signatures = true := by
          simp only [Bool.or_eq_true, beq_iff_eq, List.any_cons, List.any_nil, Bool.or_false]
            at hneed
          rcases hneed with h | h
          · exact Or.inl (hbase h)
          · exact Or.inr h
        obtain ⟨k, hk2⟩ := hkey this
        exact List.any_eq_true.mpr ⟨(p, k), by rw [hkeys]; exact hk2, by simp⟩
      · simp [hk]
  · -- the base's policy on making a lane
    unfold policyObjects
    have : (Table.v5.idsOf a).starts.any (fun st => st.kind == .lane) = false := by
      rw [List.any_eq_false]
      intro st hst
      rcases hkinds st hst with h | ⟨h, -⟩ <;> simp [h]
    simp [this]
  · -- close
    unfold closeObjects openFor
    split
    · simp
    · cases h : openOf l.state <;> simp_all
  · -- a limit
    unfold limitObjects
    have : (Table.v5.idsOf a).place = .fixed := by rw [idsOf_v5]; exact hplace
    simp [this]
  · -- a rule
    unfold ruleObjects
    have : (Table.v5.idsOf a).starts.any (fun st => st.kind == .row &&
        ((viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rules.any
            (fun r => r.objects Table.v5.code.rulesBySee st
              (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rows) ||
          (polOf Table.v5 b l.state a).globalRules.any (fun r =>
            r.objects Table.v5.code.rulesBySee st
              (if Table.v5.code.globalByAct then none else
                (viewOf Table.v5 l.state (Table.v5.idsOf a) (polOf Table.v5 b l.state a).agents).rows))))
        = false := by
      rw [List.any_eq_false]
      intro st hst
      rcases hkinds st hst with h | ⟨h, -⟩ <;> simp [h]
    simp [this]

end Machine.Proofs.Ed4.Stuck2
