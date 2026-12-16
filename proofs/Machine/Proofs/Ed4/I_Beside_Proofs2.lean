import Machine.Laws.I_Beside
import Machine.Contract
import Machine.Proofs.Ed4.Reached_Proofs
import Machine.Proofs.Ed4.Stuck_Proofs
import Machine.Proofs.Ed4.D_Owners_Part1_Proofs
import Machine.Proofs.Ed4.D_Owners_Part3_Proofs

/-!
# I_Beside, tier 2 (run 5, edition 4, `Frozen: 28c5f962`)

- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (stuck row 15): through the contract
  (`judge_taken_backed`, `judge_taken_live`, `Backed_ends`, `Backed_starts`,
  `endBacked_iff`, `tBacked_iff`, `liveWith_iff`, `startBacked_payloadOk`, `Line.step_state`,
  `take_started`), with the invariant `Inv` of `Stuck_Proofs` (ids differ; the owner state says
  who owns) and one new invariant of a reached state, `VoiceHeld`: every voice hangs on an
  ownership that it shares its holder with (from `payloadOk`'s voice clause, at each step).
-/

namespace Machine.Proofs.Ed4.I_Beside2

open Machine Machine.Contract Machine.Laws

/-! ## A voice is held by the holder of the ownership it hangs on -/

/-- Every voice of the state hangs on a started ownership that has its holder. -/
def VoiceHeld (s : State) : Prop :=
  ∀ v ∈ s.started, v.kind = .voice →
    ∃ o ∈ s.started, v.src = some o.id ∧ o.kind = .ownership ∧ o.holder = v.holder

theorem voiceHeld_empty (ln : LineOf) : VoiceHeld { line := ln } := by
  intro v hv; simp at hv

theorem voiceHeld_step (b : BaseRecord) (l : Line) (a : Act) (h : VoiceHeld l.state) :
    VoiceHeld (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro v hv hk
    rw [take_started] at hv
    rcases List.mem_append.mp hv with hv | hv
    · obtain ⟨o, ho, h1, h2, h3⟩ := h v hv hk
      exact ⟨o, List.mem_append_left _ ho, h1, h2, h3⟩
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hv
      have hk' : st.kind = .voice := hk
      have hsb := Backed_starts (judge_taken_backed hj) st hst
      obtain ⟨c, u, -, -, hsrc, -⟩ :=
        Machine.Proofs.Ed4.D_Owners_Part1.payloadOk_voice hk' (startBacked_payloadOk hsb)
      cases hs : st.src with
      | none => simp [hs] at hsrc
      | some j =>
        cases hfj : find l.state.started j with
        | none => simp [hs, hfj] at hsrc
        | some o =>
          obtain ⟨hom, hoid⟩ := Machine.Proofs.Ed4.Stuck.find_some hfj
          simp only [hs, hfj, Option.bind_some, Option.any_some, Bool.and_eq_true,
            beq_iff_eq] at hsrc
          refine ⟨o, List.mem_append_left _ hom, ?_, hsrc.1.1, hsrc.1.2⟩
          rw [hoid]

theorem voiceHeld_reached : ∀ s, Reached Table.v5 s → VoiceHeld s :=
  Machine.Proofs.Ed4.Reached.reached_of_step (voiceHeld_empty .base)
    (fun n => voiceHeld_empty (.lane n)) voiceHeld_step

/-! ## Small lemmas -/

theorem codeEnders_hv {it : Item} {who : Party} (hk : it.kind = .hold ∨ it.kind = .vault) :
    codeEnders Table.v5 it who = [.holder, .winning] := by
  unfold codeEnders
  rcases hk with hk | hk <;> rw [hk] <;> rfl

/-- A start that is not a voice and meets `payloadOk` holds a body. -/
theorem body_of_payloadOk {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} {ln : LineOf} (hk : st.kind ≠ .voice)
    (h : payloadOk t a started ended si st ln = true) : (bodyOf st).isSome = true := by
  cases hp : st.payload with
  | body bd => simp [bodyOf, hp]
  | names c u =>
    exfalso
    cases hkk : st.kind <;> simp [payloadOk, hkk, hp] at h
    exact hk hkk

/-- Two items of a state whose ids differ, with one id, are one. -/
theorem eq_of_id {L : List Item} (hd : distinct (L.map (·.id)) = true) {x y : Item}
    (hx : x ∈ L) (hy : y ∈ L) (h : x.id = y.id) : x = y := by
  have h1 := Machine.Proofs.Ed4.Stuck.find_of_mem hd hx
  have h2 := Machine.Proofs.Ed4.Stuck.find_of_mem hd hy
  rw [h] at h1
  rw [h1] at h2
  exact Option.some.inj h2

/-- Where the owner state says who owns and ids differ, a seat's id says its person. -/
theorem seat_person {s : State} {x : Id} {os : OwnerState}
    (hos : ownerState s.started = some (x, os)) (hown : s.ownersAsSaid = true)
    (hd : distinct (s.started.map (·.id)) = true) {y z : Seat} (hy : y ∈ os.seats)
    (hz : z ∈ os.seats) (h : y.id = z.id) : y.person = z.person := by
  have H := ((Machine.Proofs.Ed4.Stuck.ownersAsSaid_some hos).mp hown).2
  obtain ⟨i1, hi1, -, hid1, hh1⟩ := H y hy
  obtain ⟨i2, hi2, -, hid2, hh2⟩ := H z hz
  have := eq_of_id hd hi1 hi2 (by rw [hid1, hid2, h])
  subst this
  rw [hh1] at hh2
  exact Party.person.inj hh2

/-! ## Laws 47, 48, 52 -/

/-- **Stuck row 15.** A taken act at a reached line that ends a hold or a vault entry is sent
by its holder, or takes T: every voice it cites stands, names this act's content under the
current owner state, and is held by the person of the seat it hangs on; every start holds a
body; the owners behind the voices win. Contract: yes (`endBacked_iff`, `tBacked_iff`,
`liveWith_iff`), with `Inv` and `VoiceHeld` over reached states. -/
theorem bytesAndAVaultEntryAreErasedByTheirPersonOrByT_holds :
    bytesAndAVaultEntryAreErasedByTheirPersonOrByT := by
  intro b l a e it hnext hj he hf hk
  have hreach : Reached Table.v5 l.state := Machine.Proofs.Ed4.D_Owners_Part1.reached_of_next hnext
  obtain ⟨-, hd, -, -, hown⟩ := Machine.Proofs.Ed4.Stuck.inv_reached _ hreach
  have hvh := voiceHeld_reached _ hreach
  have hB := judge_taken_backed hj
  have hL := judge_taken_live hj
  have heb := Backed_ends hB e (by rw [idsOf_ends]; exact he)
  obtain ⟨it', hf', en, hen, hok⟩ := endBacked_iff.mp heb
  rw [hf] at hf'
  cases hf'
  rw [codeEnders_hv hk] at hen
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hen
  rcases hen with rfl | rfl
  · left
    simp only [enderOk, Bool.and_eq_true, beq_iff_eq] at hok
    rw [hok.1, idsOf_sender]
  · right
    have ht : tBacked Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
        (nowOf Table.v5 l.state a) = true := by
      simpa [enderOk] using hok
    obtain ⟨sid, os, hos, -, hnv, hall, hwin⟩ := tBacked_iff.mp ht
    rw [idsOf_standsOn] at hall hwin
    have hHolds := (Machine.Proofs.Ed4.Stuck.ownersAsSaid_some hos).mp hown
    refine ⟨sid, os, hos, ?_, ?_, ?_⟩
    · -- every cited voice
      intro v hv
      have hv' := hv
      unfold citedVoices at hv'
      rw [List.mem_filter, List.mem_filterMap] at hv'
      obtain ⟨⟨i, hi, hfi⟩, hvk⟩ := hv'
      simp only [beq_iff_eq] at hvk
      obtain ⟨hvm, hvid⟩ := Machine.Proofs.Ed4.Stuck.find_some hfi
      have hPv := List.all_eq_true.mp hall v hv
      -- it stands
      have hst : stands l.state.started l.state.ended v.id = true := by
        rcases (liveWith_iff.mp hL).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi) with h | h
        · simp [hfi] at h
        · simp only [Bool.and_eq_true] at h
          rw [hvid]; exact h.1.1
      refine ⟨hst, ?_⟩
      simp only [Bool.and_eq_true] at hPv
      obtain ⟨hpay, hseat⟩ := hPv
      constructor
      · cases hp : v.payload with
        | body _ => simp [hp] at hpay
        | names c' u =>
          rw [hp] at hpay
          simp only [Bool.and_eq_true, beq_iff_eq,
            Machine.Proofs.Ed4.D_Owners_Part1.v5_voiceKeepsState, if_true] at hpay
          obtain ⟨hc, hu⟩ := hpay
          refine ⟨u, by rw [hc], fun hdie => ?_⟩
          have hvd : Table.v5.voiceDiesWithState = true := rfl
          simpa [hvd, hdie] using hu
      · simp only [Option.any_eq_true, List.any_eq_true, beq_iff_eq] at hseat
        obtain ⟨o, hso, y, hy, hyo⟩ := hseat
        obtain ⟨o', ho'm, ho'src, -, ho'h⟩ := hvh v hvm hvk
        obtain ⟨i2, hi2, -, hid2, hh2⟩ := hHolds.2 y hy
        have hido : o'.id = i2.id := by
          rw [ho'src] at hso
          rw [Option.some.inj hso, hid2, hyo]
        have := eq_of_id hd ho'm hi2 hido
        subst this
        refine ⟨y, hy, by rw [hso, hyo], ?_⟩
        rw [← ho'h, hh2]
    · -- every start holds a body
      intro st hst
      obtain ⟨i, hi⟩ := Machine.Proofs.Ed4.D_Owners_Part1.mem_idsOfId hst
      have hsb := Backed_starts hB _ hi
      have hnk := List.all_eq_true.mp hnv _ hi
      simp only [bne_iff_ne, ne_eq] at hnk
      have hb := body_of_payloadOk (st := { st with id := ⟨a.id, i⟩ }) hnk
        (startBacked_payloadOk hsb)
      cases hp : st.payload <;> simp [bodyOf, hp] at hb ⊢
    · -- the owners behind the voices win
      have hns : bySilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
          (nowOf Table.v5 l.state a) os
          (os.personsOf (((a.standsOn.filterMap (find l.state.started)).filter
            (fun it => it.kind == .voice)).filterMap (·.src))) = false := by
        cases hb : bySilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
            (nowOf Table.v5 l.state a) os
            (os.personsOf (((a.standsOn.filterMap (find l.state.started)).filter
              (fun it => it.kind == .voice)).filterMap (·.src))) with
        | false => rfl
        | true =>
          exfalso
          unfold bySilence at hb
          split at hb
          · simp at hb
          · simp only [Bool.and_eq_true, List.all_eq_true, List.any_eq_true, beq_iff_eq] at hb
            obtain ⟨y, hy, hye, -⟩ := hb.1.1.2 e (by rw [idsOf_ends]; exact he)
            obtain ⟨i2, hi2, ⟨hk2, -⟩, hid2, -⟩ := hHolds.2 y hy
            have hfe := Machine.Proofs.Ed4.Stuck.find_of_mem hd hi2
            rw [hid2, hye, hf] at hfe
            cases hfe
            rcases hk with h | h <;> rw [h] at hk2 <;> cases hk2
      rw [hns, Bool.or_false] at hwin
      refine Machine.Proofs.Ed4.D_Owners_Part3.wins_mono os (fun p hp => ?_) hwin
      unfold OwnerState.personsOf at hp
      rw [List.mem_map] at hp
      obtain ⟨y, hy, rfl⟩ := hp
      rw [List.mem_filter] at hy
      obtain ⟨hy, hyc⟩ := hy
      simp only [List.contains_iff_mem, List.mem_filterMap] at hyc
      obtain ⟨v, hv, hvs⟩ := hyc
      have hfind : (os.seats.find? (fun s => s.id == y.id)).isSome = true :=
        List.find?_isSome.mpr ⟨y, hy, by simp⟩
      obtain ⟨z, hz⟩ := Option.isSome_iff_exists.mp hfind
      have hzm := List.mem_of_find?_eq_some hz
      have hzid : z.id = y.id := by simpa using List.find?_some hz
      unfold votersOf
      rw [List.mem_filterMap]
      refine ⟨v, hv, ?_⟩
      simp only [hos, Option.map_some, Option.getD_some, hvs, Option.bind_some, hz,
        Option.map_some]
      rw [seat_person hos hown hd hzm hy hzid]

end Machine.Proofs.Ed4.I_Beside2
