import Machine.Laws.F_Identity
import Machine.Proofs.Laws.F_Identity_Proofs2
import Machine.Proofs.Laws.A_Record_Proofs4
import Machine.Proofs.Laws.B_Judging_Proofs2

/-!
# F. Identity (`Machine/Laws/F_Identity.lean`), the third try

Against the frozen core d7a609cc.

* `theBasesRecordIsItsLinesPolicy`: the first part is the third component of
  section B's invariant `Inv` over `runBase` (`BJudging2.inv_runBase`: the
  start stays placed and sound, and the base's record ends with `policyOf` of
  the line's state). `placedStart` gives B's `BaseStart`. The other four
  parts are `theBasesRecord_parts2to5`.
* `anActOnAPartOrThePolicyIsUnsigned`: the key is read only by `signed`, in
  four places of `Backed`. `mustSign` is off under the hypothesis; the
  `onKeys` clause is off; a start by `.ownKey` is a key in a person's record,
  so `onKeys` would hold; a voice's source is an ownership, which in a
  reached state sits on the fixed path (section A's `NoOwnPart`, carried here
  over `runBase` from a placed start), so the act is on the fixed path, the
  base's signatures are off there, the line is unmade and has no owner state,
  and `voiceKeepsState` refuses the voice whatever key it carries.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity4
open Machine Machine.Proofs Machine.Proofs.FIdentity Machine.Proofs.Laws.AR4

/-! ### `theBasesRecordIsItsLinesPolicy` -/

theorem baseStart_of_placed {s : State} (h : Machine.Laws.placedStart s = true) :
    Machine.Laws.BaseStart s := by
  intro it hit hk
  have h1 := (List.all_eq_true.1 h it hit)
  simp only [Bool.and_eq_true] at h1
  have h2 := h1.1.1
  have hin : (it.kind.inThePolicy || it.kind.inAPersonsRecord || it.kind == .agentOf ||
      it.kind == .keyLeave) = true := by
    revert hk; cases it.kind <;> decide
  rw [hin] at h2
  simp only [Bool.not_true, Bool.false_or, Bool.or_eq_true, beq_iff_eq] at h2
  rcases h2 with h2 | h2
  · exact .inl h2
  · right
    cases hp : it.place with
    | person p => exact ⟨p, rfl⟩
    | _ => rw [hp] at h2; simp [Place.owner?] at h2

/-- Laws 5, 30, 32, 56, 60. -/
theorem theBasesRecordIsItsLinesPolicy : Machine.Laws.theBasesRecordIsItsLinesPolicy :=
  ⟨fun s h hp hs => (BJudging2.inv_runBase (baseStart_of_placed hp) hs h).2.2,
    theBasesRecord_parts2to5⟩

/-! ### `anActOnAPartOrThePolicyIsUnsigned` -/

theorem placed_noOwnPart {s : State} (h : Machine.Laws.placedStart s = true) : NoOwnPart s := by
  intro it hit hk
  have h1 := (List.all_eq_true.1 h it hit)
  simp only [Bool.and_eq_true] at h1
  have h2 := h1.1.2
  rw [hk] at h2
  simpa [Kind.onFixedPath] using h2

theorem runBase_noOwnPart {s₀ : State} (h0 : NoOwnPart s₀) (h : List Act) :
    NoOwnPart (runBase Table.v3 s₀ h).1.state := by
  unfold runBase
  suffices ∀ x : Line × BaseRecord, NoOwnPart x.1.state →
      NoOwnPart (h.foldl (baseStep Table.v3) x).1.state from this _ h0
  induction h with
  | nil => exact fun x hx => hx
  | cons a h ih => exact fun x hx => ih _ (by unfold baseStep; exact lineStep_inv hx)

theorem reached_noOwnPart {s : State} (h : Machine.Laws.ReachedState s) : NoOwnPart s := by
  rcases h.2 with ⟨b₀, hh, rfl⟩ | ⟨s₀, hh, hp, rfl⟩
  · exact run_inv b₀ hh
  · exact runBase_noOwnPart (placed_noOwnPart hp) hh

theorem v3_keeps : Table.v3.voiceKeepsState = true := rfl
theorem v3_voice_sits : (Table.v3.entry .voice).sits = .fixed := by decide
theorem ownKey_key (k : Kind) (h : codeStarter Table.v3 k (Table.v3.entry k).startedBy = .ownKey) :
    k = .key := by
  revert h; cases k <;> decide

theorem mustSign_false {s : State} {a : Act}
    (h : ¬ (a.place = .fixed ∧ (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)))) :
    mustSign Table.v3 a s.started = false := by
  cases hm : mustSign Table.v3 a s.started with
  | false => rfl
  | true =>
    exfalso; apply h
    unfold mustSign at hm
    have hsf : Table.v3.signFixed = true := rfl
    simp only [hsf, Bool.true_and, Bool.and_eq_true, beq_iff_eq] at hm
    obtain ⟨⟨hp, -⟩, hif⟩ := hm
    refine ⟨hp, ?_⟩
    by_cases hu : unmade s.started = true
    · rw [if_pos hu] at hif
      obtain ⟨os, hos, hs⟩ := List.any_eq_true.1 hif
      exact .inr ⟨hu, os, hos, hs⟩
    · rw [if_neg hu] at hif
      left
      have hu' : unmade s.started = false := by simpa using hu
      have hla : Table.v3.lanesAreMade = true := rfl
      unfold signaturesOn inBase
      simp only [hu', hla, Bool.and_false, Bool.not_false, Bool.and_true]
      exact hif

theorem bool_aux (x y z v s1 s2 : Bool) (h : y = true → z = true → v = false) :
    (x && y && z && (!v || s1)) = (x && y && z && (!v || s2)) := by
  cases x <;> cases y <;> cases z <;> cases v <;> simp_all

theorem payloadOk_key {a : Act} {k : Option Nat} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start}
    (hv : st.kind = .voice → ∀ c under, st.payload = .names c under →
      (st.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st.holder &&
          (a.standsOn.contains it.id || voiceLentBy a started st)) = true →
      (!Table.v3.voiceKeepsState ||
        under.any (fun u => (find started u).any (fun x => x.kind == .ownerState))) = true →
      voiceSigned Table.v3 started c = false) :
    payloadOk Table.v3 (withKey a k) started ended si st = payloadOk Table.v3 a started ended si st := by
  unfold payloadOk
  cases hp : st.payload with
  | body b => cases st.kind <;> cases b <;> rfl
  | names c under =>
    cases hk : st.kind <;> try rfl
    exact bool_aux _ _ _ _ _ _ (hv hk c under hp)

theorem startBacked_key {a : Act} {k : Option Nat} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    (hpay : payloadOk Table.v3 (withKey a k) started ended si st =
      payloadOk Table.v3 a started ended si st)
    (hown : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy ≠ .ownKey) :
    startBacked Table.v3 (withKey a k) started sent ended now si st outside =
      startBacked Table.v3 a started sent ended now si st outside := by
  unfold startBacked
  simp only []
  rw [hpay]
  cases hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy <;> try rfl
  exact absurd hc hown

theorem backed_key {a : Act} {k : Option Nat} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {outside : List Id}
    (hm : mustSign Table.v3 a started = false) (ho : onKeys a started = false)
    (hs : placed Table.v3 a started = true → ∀ st ∈ a.starts,
      startBacked Table.v3 (withKey a k) started sent ended now si st outside =
        startBacked Table.v3 a started sent ended now si st outside) :
    Backed (withKey a k) started sent ended now si Table.v3 outside =
      Backed a started sent ended now si Table.v3 outside := by
  have hm' : mustSign Table.v3 (withKey a k) started = false := hm
  have ho' : onKeys (withKey a k) started = false := ho
  have hp' : placed Table.v3 (withKey a k) started = placed Table.v3 a started := rfl
  unfold Backed
  rw [hm, hm', ho, ho', hp']
  cases hp : placed Table.v3 a started
  · rfl
  · have e4 : (withKey a k).starts.all (fun st =>
          startBacked Table.v3 (withKey a k) started sent ended now si st outside) =
        a.starts.all (fun st => startBacked Table.v3 a started sent ended now si st outside) := by
      show a.starts.all _ = _
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      exact forall₂_congr fun st hst => by rw [hs hp st hst]
    rw [e4]
    try rfl

theorem voiceSigned_false {s : State} {a : Act} (hi : NoOwnPart s)
    (hnot : ¬ (a.place = .fixed ∧ (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true))))
    (hpl : placed Table.v3 a s.started = true) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .voice) (c : Content) (under : Option Id)
    (hsrc : (st.src.bind (find s.started)).any (fun it =>
        it.kind == .ownership && it.holder == st.holder &&
          (a.standsOn.contains it.id || voiceLentBy a s.started st)) = true)
    (hkeep : (!Table.v3.voiceKeepsState ||
        under.any (fun u => (find s.started u).any (fun x => x.kind == .ownerState))) = true) :
    voiceSigned Table.v3 s.started c = false := by
  -- the voice's source is an ownership, which sits on the fixed path
  obtain ⟨it, hj, hko⟩ := (Option.any_eq_true _ _).1 hsrc
  cases hsi : st.src with
  | none => rw [hsi] at hj; cases hj
  | some i =>
  rw [hsi, Option.bind_some] at hj
  have hmem : it ∈ s.started := List.mem_of_find?_eq_some (by unfold find at hj; exact hj)
  simp only [Bool.and_eq_true, beq_iff_eq] at hko
  have hfix : it.place = .fixed := hi it hmem hko.1.1
  have hpf : a.place = .fixed := by
    have h1 := (placed_start hpl hst).1
    rw [hk, v3_voice_sits] at h1
    simp only [Bool.or_eq_true, Bool.and_eq_true] at h1
    rcases h1 with h1 | ⟨-, h1⟩
    · cases hq : a.place <;> simp_all [Sits.admits]
    · rw [hsi] at h1
      simp only [Option.any_some, hj, beq_iff_eq] at h1
      rw [← h1, hfix]
  have hoff : ¬ (signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) :=
    fun h => hnot ⟨hpf, h⟩
  have hon : signaturesOn Table.v3 s = false := by
    cases h : signaturesOn Table.v3 s
    · rfl
    · exact absurd (.inl h) hoff
  unfold signaturesOn inBase at hon
  have hla : Table.v3.lanesAreMade = true := rfl
  simp only [hla, Bool.true_and, Bool.or_eq_false_iff, Bool.and_eq_false_iff,
    Bool.not_eq_false'] at hon
  obtain ⟨hb, hos⟩ := hon
  unfold voiceSigned
  cases hib : isBase s.started
  · simp [hos]
  · rcases hb with hb | hu
    · rw [hib] at hb; cases hb
    · exfalso
      rw [v3_keeps] at hkeep
      simp only [Bool.not_true, Bool.false_or] at hkeep
      obtain ⟨u, -, hu2⟩ := (Option.any_eq_true _ _).1 hkeep
      obtain ⟨x, hx, hxk⟩ := (Option.any_eq_true _ _).1 hu2
      have hxm : x ∈ s.started := List.mem_of_find?_eq_some (by unfold find at hx; exact hx)
      unfold unmade at hu
      simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
        not_or] at hu
      exact (hu x hxm).2 (by simpa using hxk)

/-- Law 32. -/
theorem anActOnAPartOrThePolicyIsUnsigned : Machine.Laws.anActOnAPartOrThePolicyIsUnsigned := by
  intro base s a k hR hnot hok
  have hi := reached_noOwnPart hR
  show judge Table.v3 base s (withKey a k) = judge Table.v3 base s a
  have hB : Backed (withKey a k) s.started s.sent s.ended (judgingPoint Table.v3 s (withKey a k))
      (signInsFor Table.v3 base s (withKey a k)) Table.v3 (outsideOf Table.v3 base s (withKey a k)) =
      Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
        Table.v3 (outsideOf Table.v3 base s a) := by
    show Backed (withKey a k) s.started s.sent s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) Table.v3 (outsideOf Table.v3 base s a) = _
    refine backed_key (mustSign_false hnot) hok (fun hpl st hst => startBacked_key ?_ ?_)
    · exact payloadOk_key (fun hk c under _ hsrc hkeep =>
        voiceSigned_false hi hnot hpl hst hk c under hsrc hkeep)
    · intro hc
      have hkey := ownKey_key _ hc
      have hsits : (Table.v3.entry st.kind).sits = .person := by rw [hkey]; decide
      have h2 := (placed_start hpl hst).2
      rw [hsits] at h2
      simp only [bne_self_eq_false, Bool.false_or, beq_iff_eq] at h2
      have hon : onKeys a s.started = true := by
        unfold onKeys
        cases hq : a.place with
        | person p =>
          simp only [Bool.true_and, Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
          exact .inl ⟨st, hst, hkey⟩
        | _ => rw [hq] at h2; simp [Place.owner?] at h2
      rw [hon] at hok; cases hok
  rw [judge_eq, judge_eq, hB]
  rfl

end Machine.Proofs.FIdentity4
