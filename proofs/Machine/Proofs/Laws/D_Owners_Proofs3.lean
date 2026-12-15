import Machine.Proofs.Laws.D_Owners_Proofs

/-!
# D. Owners, third prover (`Machine/Laws/D_Owners.lean`)

Proofs against the frozen core d7a609cc. Proved: `herVoiceIsTakenBack`, with
the invariant it needs (`shaped_reached`: every item of a reached state has
the shape its kind lasts by). No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.DOwners3
open Machine Machine.Proofs

/-! ## Every item of a reached state has the shape its kind lasts by -/

theorem startBacked_shaped {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    (h : startBacked Table.v3 a started sent ended now si st outside = true) :
    (match (Table.v3.entry st.kind).lasts with
     | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
     | .untilReplaced => !st.hangs && st.slot.isSome
     | _ => !st.hangs && st.slot.isNone) = true := by
  simp only [startBacked, Bool.and_eq_true] at h
  exact h.1.1.1.2

theorem startBacked_payloadOk {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    (h : startBacked Table.v3 a started sent ended now si st outside = true) :
    payloadOk Table.v3 a started ended si st = true := by
  simp only [startBacked, Bool.and_eq_true] at h
  exact h.1.2

theorem backed_starts {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id}
    (h : Backed a started sent ended now si t outside = true) :
    ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside = true := by
  simp only [Backed, Bool.and_eq_true, List.all_eq_true] at h
  exact h.1.2

theorem shaped_step (base : BaseRecord) (s : State) (a : Act)
    (hs : ∀ it ∈ s.started, it.shaped = true) :
    ∀ it ∈ (step Table.v3 base s a).1.started, it.shaped = true := by
  by_cases hj : judge Table.v3 base s a = .taken
  · rw [step_taken hj, take_started]
    intro it hit
    rcases List.mem_append.1 hit with h | h
    · exact hs it h
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 h
      have := startBacked_shaped (backed_starts (judge_taken hj).2.1 st hst)
      simp only [Item.shaped]
      revert this
      generalize (Table.v3.entry st.kind).lasts = L
      cases L <;> simp
  · rw [step_refused hj]; exact hs

theorem shaped_reached {base : BaseRecord} {s : State} (hr : Laws.reachedLane base s) :
    ∀ it ∈ s.started, it.shaped = true := by
  obtain ⟨s₀, h, hb, -, rfl⟩ := hr
  refine run_induct (P := fun s => ∀ it ∈ s.started, it.shaped = true)
    (fun s a hs => shaped_step base s a hs) h s₀ ?_
  simp only [State.wellBegun, State.wellMade, Bool.and_eq_true, List.all_eq_true] at hb
  exact hb.1.1.1.1.2

theorem voice_slot {it : Item} (h : it.shaped = true) (hk : it.kind = .voice) :
    it.slot = none := by
  have e : (Table.v3.entry Kind.voice).lasts = .whileSource := by decide
  simp [Item.shaped, hk, e] at h
  exact h.2

theorem not_unmade_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hm := List.mem_of_getLast? hl
    simp only [List.mem_filter, beq_iff_eq] at hm
    simp only [unmade, Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
    exact ⟨it, hm.1, .inr hm.2⟩

/-! ## Law 53: her voice is taken back -/

theorem herVoiceIsTakenBack : Machine.Laws.herVoiceIsTakenBack := by
  intro base s p v a x os hr hos htb hfv hvk hvpl hvh hst hsw hapl hac has hae haso hway hsig
  have hvmem := find_mem hfv
  have hvid := find_id hfv
  have hslot : v.slot = none := voice_slot (shaped_reached hr v hvmem) hvk
  have hcl := hst
  rw [stands_eq_chainLive hfv hslot] at hcl
  have hne : v.id ∉ s.ended := by
    simp [chainLive, hfv] at hcl
    exact hcl.1
  have hin : v.id ∈ s.started.map (·.id) := List.mem_map.2 ⟨v, hvmem, rfl⟩
  have hun := not_unmade_of_ownerState hos
  have hlev : levelAt Table.v3 s (judgingPoint Table.v3 s a) a = 0 := by
    have e : (Table.v3.entry Kind.voice).endLevel = 0 := by decide
    unfold levelAt
    split
    · rfl
    · simp [Act.level, has, hae, endLevel, hfv, hvk, e, maxOf]
  have hsi : (signInsFor Table.v3 base s a) = (policyFor base s a).toSignIns := rfl
  apply judge_taken_iff.2
  refine ⟨⟨?_, ?_, ?_⟩, ?_⟩
  · simp [liveWith, has, hae, haso, hne, distinct]
    exact ⟨v, hvmem, rfl⟩
  · have hpl : placed Table.v3 a s.started = true := by
      simp [placed, has, hae, hfv, hvpl, hapl]
    have hsg : mustSign Table.v3 a s.started = true →
        signed a (signInsFor Table.v3 base s a) = true := by
      intro hm
      have hon : signaturesOn Table.v3 s = true := by
        simp only [mustSign, hun, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
          Bool.or_eq_true] at hm
        simp only [signaturesOn, inBase, hun, Bool.or_eq_true, Bool.and_eq_true]
        rcases hm.2 with h | h
        · exact .inl ⟨h, by simp⟩
        · exact .inr h
      obtain ⟨k, hk, hpk⟩ := hsig hon
      simp [signed, hsw, hk, hsi, hpk]
    have heb : endBacked Table.v3 a s.started s.sent s.ended (judgingPoint Table.v3 s a)
        v.id = true := by
      have e1 : (Table.v3.entry Kind.voice).endedBy = [.holder] := by decide
      have e2 : isPiece Table.v3 Kind.voice = false := by decide
      have e3 : Table.v3.tInCode = true := rfl
      simp [endBacked, hfv, codeEnders, e1, e2, e3, hvk, hvh, hsw, hos, htb]
    have hok : onKeys a s.started = false := by simp [onKeys, hapl]
    have hca : caused Table.v3 a s.started = true := by simp [caused, hac, hsw, Party.isReaction]
    simp only [Backed, hpl, hok, hca, has, hae, haso, heb, Bool.and_eq_true, Bool.or_eq_true,
      Bool.not_eq_true', List.all_nil, List.all_cons, List.filterMap_nil, Bool.and_true,
      Bool.true_and, Bool.and_false, Bool.false_and, Bool.not_false, Bool.not_true]
    have hw : (signInsFor Table.v3 base s a).ways.contains a.sender.verifier = true := by
      simpa [hsi, policyFor] using hway
    have hm : mustSign Table.v3 a s.started = false ∨
        signed a (signInsFor Table.v3 base s a) = true := by
      cases hm : mustSign Table.v3 a s.started
      · exact .inl rfl
      · exact .inr (hsg hm)
    have hw' : a.sender.verifier ∈ (signInsFor Table.v3 base s a).ways := by simpa using hw
    rcases hm with hm | hm <;> simp [hw', hm]
  · rw [hlev]
    have e1 : Table.v3.code.maxAct = 16 := rfl
    have e2 : Table.v3.code.refuseEmpty = true := rfl
    have e3 : Table.v3.code.eachStart = true := rfl
    simp [refuser, has, hae, haso, statesOf, oncePerSlot, e1, e2, e3]
  · simp [hiddenBad, hae, hfv, seesItem, hvh, hsw]

end Machine.Proofs.DOwners3
