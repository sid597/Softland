import Machine.Proofs.Laws.EZCongruence

/-!
# Which key signs (section F of `Machine/Laws.lean`; laws 32, 33)

The judge reads the key an act carries only through `signed`: in `Backed`
on the fixed path, in a voice's payload, and in the start of a person's key.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- The same act, signed with the key `k`. -/
def withKey (a : Act) (k : Option Nat) : Act := { a with sender := { a.sender with key := k } }

theorem payloadOk_key (a : Act) (k : Option Nat) (s : List Item) (e : List Id) (si : SignIns)
    (st : Start) (hk : st.kind ≠ .voice) :
    payloadOk Table.v3 (withKey a k) s e si st = payloadOk Table.v3 a s e si st := by
  unfold payloadOk
  split <;> simp_all <;> rfl

theorem startBacked_key (a : Act) (k : Option Nat) (s : List Item) (e : List Id) (n : Stamp)
    (si : SignIns) (st : Start) (hk : st.kind ≠ .voice) (hk2 : st.kind ≠ .key) :
    startBacked Table.v3 (withKey a k) s e n si st = startBacked Table.v3 a s e n si st := by
  have hp := payloadOk_key a k s e si st hk
  have hst : (Table.v3.entry st.kind).startedBy ≠ .ownKey := by
    cases h : st.kind <;> simp_all <;> decide
  unfold startBacked
  simp only [hp]
  generalize (Table.v3.entry st.kind).startedBy = sb at hst ⊢
  cases sb <;> first | rfl | exact absurd rfl hst

theorem startBacked_sig (a : Act) (k : Option Nat) (s : List Item) (e : List Id) (n : Stamp)
    (si : SignIns) (h : signed (withKey a k) si = signed a si) :
    startBacked Table.v3 (withKey a k) s e n si = startBacked Table.v3 a s e n si := by
  funext st
  unfold startBacked payloadOk
  simp only [h]
  rfl

theorem all_congr' {l : List Start} {f g : Start → Bool} (h : ∀ x ∈ l, f x = g x) :
    l.all f = l.all g := by
  rw [Bool.eq_iff_iff]
  simp only [List.all_eq_true]
  exact ⟨fun h' x hx => (h x hx) ▸ h' x hx, fun h' x hx => (h x hx).symm ▸ h' x hx⟩

/-- Where the act's key signs alike, the verdict is alike. -/
theorem judge_key_sig {base : BaseRecord} {s : State} {a : Act} {k : Option Nat}
    (h : signed (withKey a k) (signInsFor Table.v3 base s a) =
      signed a (signInsFor Table.v3 base s a)) :
    judge Table.v3 base s (withKey a k) = judge Table.v3 base s a := by
  have hB : Backed (withKey a k) s.started s.ended (judgingPoint Table.v3 s (withKey a k))
      (signInsFor Table.v3 base s (withKey a k)) Table.v3 =
      Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
        Table.v3 := by
    show Backed (withKey a k) s.started s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) Table.v3 = _
    unfold Backed
    rw [h, startBacked_sig a k _ _ _ _ h]
    rfl
  rw [judge_eq, judge_eq, hB]
  rfl

/-- On a part or in the base's policy, an act whose places are as the table
says starts no voice and no key, and needs no signature. -/
theorem judge_key_unsigned {base : BaseRecord} {s : State} {a : Act} (k : Option Nat)
    (hp : a.place.isPart = true ∨ a.place = .policy) :
    judge Table.v3 base s (withKey a k) = judge Table.v3 base s a := by
  have hB : Backed (withKey a k) s.started s.ended (judgingPoint Table.v3 s (withKey a k))
      (signInsFor Table.v3 base s (withKey a k)) Table.v3 =
      Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
        Table.v3 := by
    show Backed (withKey a k) s.started s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) Table.v3 = _
    cases hpl : placed Table.v3 a s.started with
    | false =>
      have hpl' : placed Table.v3 (withKey a k) s.started = false := hpl
      simp only [Backed, hpl, hpl', Bool.false_and]
    | true =>
      have hms : mustSign Table.v3 a s.started = false := by
        unfold mustSign
        have : (a.place == .fixed) = false := by
          rcases hp with hp | hp
          · cases h : a.place <;> simp_all [Place.isPart]
          · simp [hp]
        simp [this]
      have hms' : mustSign Table.v3 (withKey a k) s.started = false := hms
      have hst : ∀ st ∈ a.starts,
          startBacked Table.v3 (withKey a k) s.started s.ended (judgingPoint Table.v3 s a)
            (signInsFor Table.v3 base s a) st =
          startBacked Table.v3 a s.started s.ended (judgingPoint Table.v3 s a)
            (signInsFor Table.v3 base s a) st := by
        intro st hst
        have hadm := ((placed_parts hpl).1 st hst).1
        refine startBacked_key a k _ _ _ _ st (fun hv => ?_) (fun hk => ?_)
        · rw [hv] at hadm
          rcases hp with hp | hp
          · cases h : a.place <;> rw [h] at hadm hp <;> simp_all [Place.isPart, Sits.admits] <;>
              cases hadm
          · rw [hp] at hadm; cases hadm
        · rw [hk] at hadm
          rcases hp with hp | hp
          · cases h : a.place <;> rw [h] at hadm hp <;> simp_all [Place.isPart, Sits.admits] <;>
              cases hadm
          · rw [hp] at hadm; cases hadm
      have es : (withKey a k).starts = a.starts := rfl
      unfold Backed
      rw [hms', hms, es, all_congr' hst]
      rfl
  rw [judge_eq, judge_eq, hB]
  rfl

/-- Law 32. -/
theorem anActOnAPartOrThePolicyIsUnsigned : Machine.Laws.anActOnAPartOrThePolicyIsUnsigned := by
  intro base s a k hp
  exact judge_key_unsigned k hp

/-- Law 33. -/
theorem severalKeysAreOneVoice : Machine.Laws.severalKeysAreOneVoice := by
  intro base s a p k k' hw hk hk'
  have h := @judge_key_sig base s (withKey a (some k)) (some k') (by
    have e1 : signInsFor Table.v3 base s (withKey a (some k)) = (policyFor base s a).toSignIns := rfl
    rw [e1]
    simp only [signed, withKey, hw]
    rw [List.contains_iff_mem.2 hk, List.contains_iff_mem.2 hk'])
  exact h.symm

end Machine.Proofs.Laws
