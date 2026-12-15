import Machine.Laws.D_Owners
import Machine.LawsPairs.Fixtures
import Machine.Proofs.Mend
import Machine.Proofs.ThirdPass

/-!
# D. Owners, first half (`Machine/Laws/D_Owners.lean`, lines 17 to 256)

Proofs against the frozen core d7a609cc. Proved: `onlyAPersonIsAnOwner`,
`everyWeightIsAtLeastOne`, `theOwnerStateIsWhatTheActSays`,
`onlyAnOwnerActChangesTheOwnerState`, `onlyItsOwnerTakesAVoiceBack`.
Proved false (`_false`): `aWellMadeStateStaysWellMade`,
`aLimitAppliesOnlyToWritesAndGives`, `aVoiceIsItsOwnersOwnAct`,
`aVoiceIsUsedUpByTheActItLetsThrough`. The concrete facts are by
`decide +kernel`. No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.DOwners1
open Machine Machine.Pairs Machine.LawsPairs Machine.Proofs

theorem inBase_openFor {s : State} (h : inBase Table.v3 s.started = true) :
    openFor Table.v3 s = .base := by
  have hl : Table.v3.lanesAreMade = true := rfl
  simp only [inBase, hl, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true'] at h
  obtain ⟨h1, h2⟩ := h
  simp only [openFor, hl, Bool.true_and, h2, Bool.false_eq_true, ite_false, openOf]
  have : s.started.find? (fun it => it.kind == .lane) = none := by
    rw [List.find?_eq_none]
    intro it hit hk
    unfold isBase at h1
    have : s.started.any (fun it => it.kind == .lane) = true := List.any_eq_true.2 ⟨it, hit, hk⟩
    simp [this] at h1
  rw [this]

theorem everyWeightIsAtLeastOne : Machine.Laws.everyWeightIsAtLeastOne := by
  intro t ht s hs
  have ht' : t ∈ Two := by simpa [Two] using ht
  refine everyOwnerState_of_starts (fun base s a hj st hst hk os hp => ?_) hs
  have h := start_lawful ht' hj hst hk hp
  simp only [lawfulState, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  exact h.1.1.1.2

theorem onlyAPersonIsAnOwner : Machine.Laws.onlyAPersonIsAnOwner := by
  intro base s a hj st hst hk
  have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.2.1
  unfold addsOwners at h
  rw [List.all_eq_true] at h
  have h := h st hst
  simp only [hk, bne_self_eq_false, Bool.false_or] at h
  cases hh : st.holder with
  | person p =>
    rw [hh] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', List.contains_iff_mem,
      List.any_eq_true, beq_iff_eq] at h
    refine ⟨p, rfl, h.1, fun hc => ?_⟩
    rcases h.2 with h2 | ⟨k, hkm, hk1⟩
    · exfalso
      simp only [checkedStates] at h2
      rcases hc with hc | ⟨os, hos, hsig⟩
      · have hb := inBase_openFor hc
        simp [hb] at h2
      · have hE : Table.v3.code.eachStart = true := rfl
        simp only [hE, ite_true, Bool.or_eq_false_iff, List.any_eq_false] at h2
        exact h2.2 os hos (by simpa using hsig)
    · exact ⟨k.2, by rw [← hk1]; exact hkm⟩
  | _ => rw [hh] at h; cases h

theorem onlyItsOwnerTakesAVoiceBack : Machine.Laws.onlyItsOwnerTakesAVoiceBack := by
  intro base s a e it x os hos hl hj he hf hk
  have hb := (backed_parts (judge_taken hj).2.1).2.2 e he
  unfold endBacked at hb
  rw [hf] at hb
  simp only at hb
  have hc : codeEnders Table.v3 it a.sender.who = [.holder] := by
    simp [codeEnders, hk]
    decide
  rw [hc] at hb
  simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.and_eq_true, beq_iff_eq] at hb
  exact hb.1


theorem ownerStart_payload {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .ownerState) : ∃ os, st.payload = .body (.owners os) := by
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have hp := (startBacked_parts hb).2
  unfold payloadOk at hp
  rw [hk] at hp
  rcases hpl : st.payload with b | ⟨c, u⟩
  · rw [hpl] at hp
    cases b <;> first | exact ⟨_, rfl⟩ | (simp at hp)
  · rw [hpl] at hp; simp at hp

theorem onlyAnOwnerActChangesTheOwnerState : Machine.Laws.onlyAnOwnerActChangesTheOwnerState := by
  refine ⟨?_, ?_⟩
  · intro t base s a h
    by_cases hj : judge t base s a = .taken
    · have : (newItems a (judgingPoint t s a) (actRoot a s.started (base.at (judgingPoint t s a).base).agents)).filter (fun it => it.kind == .ownerState) = [] := by
        rw [List.filter_eq_nil_iff]
        intro it hit
        obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
        simp [h st hst]
      rw [step_taken hj, ownerState_eq, ownerState_eq, take_started, List.filter_append, this,
        List.append_nil]
    · rw [step_refused hj]
  · intro base s a hj hne
    by_cases hex : ∃ st ∈ a.starts, st.kind = .ownerState
    · obtain ⟨st, hst, hk⟩ := hex
      obtain ⟨os, hos⟩ := ownerStart_payload hj hst hk
      by_cases hu : unmade s.started = true
      · exact .inl hu
      · right
        have hu' : unmade s.started = false := by simpa using hu
        have hm : makes Table.v3 a s.started = false := by simp [makes, hu']
        have hs : (startsState a).isSome = true := by
          unfold startsState
          rw [List.findSome?_isSome_iff]
          exact ⟨st, hst, by simp [hk, hos]⟩
        obtain ⟨x, os0, ho, hx, -⟩ := owner_act_stands v3_mem hj hs hm
        refine ⟨?_, x, os0, ho, hx⟩
        simp only [takesT, hm, Bool.not_false, Bool.and_true, Bool.or_eq_true, List.any_eq_true,
          Bool.and_eq_true]
        exact .inl (.inl ⟨st, hst, by simp [hk]⟩)
    · exfalso
      apply hne
      have hex' : ∀ st ∈ a.starts, st.kind ≠ .ownerState := fun st hst hk => hex ⟨st, hst, hk⟩
      have : (newItems a (judgingPoint Table.v3 s a) (actRoot a s.started (base.at (judgingPoint Table.v3 s a).base).agents)).filter (fun it => it.kind == .ownerState) = [] := by
        rw [List.filter_eq_nil_iff]
        intro it hit
        obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hit
        simp [hex' st hst]
      rw [step_taken hj, ownerState_eq, ownerState_eq, take_started, List.filter_append, this,
        List.append_nil]


theorem length_filterMap_owner : ∀ (l : List Start),
    (∀ st ∈ l, st.kind = .ownerState → ∃ os, st.payload = .body (.owners os)) →
    (l.filterMap (fun st => if st.kind == .ownerState then
      (match st.payload with | .body (.owners os) => some os | _ => none) else none)).length =
    (l.filter (fun st => st.kind == .ownerState)).length
  | [], _ => rfl
  | st :: l, h => by
    have ih := length_filterMap_owner l (fun x hx => h x (List.mem_cons_of_mem _ hx))
    by_cases hk : st.kind = .ownerState
    · obtain ⟨os, hos⟩ := h st (List.mem_cons_self ..) hk
      simp [List.filterMap_cons, List.filter_cons, hk, hos]
      simpa using ih
    · simp [List.filterMap_cons, List.filter_cons, hk]
      simpa using ih

theorem ownerFilter_newItems (a : Act) (now : Stamp) (root : Party) :
    (newItems a now root).filter (fun it => it.kind == .ownerState) =
      (a.starts.filter (fun st => st.kind == .ownerState)).map (fun st =>
        { st with place := a.place, stamp := now, root := root,
                  giver := if isPermission st.kind then some a.sender.who else none,
                  givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                  lentFrom := if isPermission st.kind && st.hangs then st.src else none }) := by
  unfold newItems
  rw [List.filter_map]
  rfl

theorem theOwnerStateIsWhatTheActSays : Machine.Laws.theOwnerStateIsWhatTheActSays := by
  intro base s a os' hj hst
  have hall : ∀ st ∈ a.starts, st.kind = .ownerState → ∃ os, st.payload = .body (.owners os) :=
    fun st h1 h2 => ownerStart_payload hj h1 h2
  have hlen := length_filterMap_owner a.starts hall
  have hs1 : (a.starts.filter (fun st => st.kind == .ownerState)).length = 1 := by
    rw [← hlen]; exact congrArg List.length hst
  obtain ⟨st, hst1⟩ := List.length_eq_one_iff.1 hs1
  have hmem : st ∈ a.starts.filter (fun st => st.kind == .ownerState) := by rw [hst1]; simp
  obtain ⟨hm1, hm2⟩ := List.mem_filter.1 hmem
  have hk : st.kind = .ownerState := by simpa using hm2
  obtain ⟨os, hos⟩ := hall st hm1 hk
  have hos' : os = os' := by
    have : os ∈ statesOf a := by
      unfold statesOf
      exact List.mem_filterMap.2 ⟨st, hm1, by simp [hk, hos]⟩
    rw [hst] at this
    simpa using this
  subst hos'
  refine ⟨st.id, ?_⟩
  rw [step_taken hj, ownerState_eq, take_started, List.filter_append, ownerFilter_newItems, hst1]
  simp [stateOfItem, hos, hk]

def oddItem : Item :=
  { id := 950, kind := .ownerState, holder := .system, payload := .body .none,
    slot := some (0, 0), place := .fixed }
def sOdd : State := { lane3 with started := lane3.started ++ [oddItem] }

theorem aVoiceIsItsOwnersOwnAct_false : ¬ Machine.Laws.aVoiceIsItsOwnersOwnAct := fun h => by
  obtain ⟨x, os, ho, -⟩ := h b0 sOdd (voice 351 1 101 (cl []) (some 100)) (by decide +kernel)
    _ (List.Mem.head _) rfl
  have : ownerState sOdd.started = none := by decide +kernel
  rw [this] at ho
  cases ho


theorem aVoiceIsUsedUpByTheActItLetsThrough_false :
    ¬ Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough := fun h =>
  absurd (h b0 lane3 (voice 351 1 101 (cl []) (some 100)) (voice 352 2 102 (cl []) (some 100)) []
    (by decide +kernel) (by decide +kernel) (Or.inl (by decide)) (by decide +kernel))
    (by decide +kernel)

def nar : Act :=
  { id := own (me 4) 380, sender := me 4, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301 }] }
def hLim : List Act := [g1, control 340 (me 1) 101 5 .limit (.num 0)]

theorem aLimitAppliesOnlyToWritesAndGives_false : ¬ Laws.aLimitAppliesOnlyToWritesAndGives := fun h =>
  absurd (h b0 (stateOf hLim) nar (by decide +kernel)).2 (by decide +kernel)

def bAg : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def lendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
def hHand : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [lendHand]

theorem aWellMadeStateStaysWellMade_false : ¬ Laws.aWellMadeStateStaysWellMade := fun h =>
  absurd ((h aBase3 (by decide +kernel)).1 bAg hHand) (by decide +kernel)
end Machine.Proofs.DOwners1
