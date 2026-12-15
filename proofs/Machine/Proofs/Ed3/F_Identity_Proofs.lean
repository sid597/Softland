import Machine.Contract
import Machine.Laws.F_Identity
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# F. Identity: the proofs (run 4, stage 3, step 4, tier 1)

Of the frozen core `af839ec6`, through `Machine.Contract` where it carries a
step (`judge_taken_backed`, `Backed_iff`, `judge_congr_base`,
`idsOf_*`). Every statement proved here is of `Table.v5`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.F_Identity

open Machine Machine.Contract Machine.Laws

/-! ## The act as the gate reads it: what `idsOf` leaves alone -/

theorem madeStarts_map {α : Type} (f : Start → α) (hf : ∀ st (i : Id), f { st with id := i } = f st)
    (x : ActId) : ∀ (n : Nat) (l : List Start), (madeStarts x n l).map f = l.map f := by
  intro n l
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.map_cons, hf, ih]

theorem madeStarts_any (p : Start → Bool) (hf : ∀ st (i : Id), p { st with id := i } = p st)
    (x : ActId) (n : Nat) (l : List Start) : (madeStarts x n l).any p = l.any p := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.any_cons, hf, ih]

theorem madeStarts_filterMap {α : Type} (f : Start → Option α)
    (hf : ∀ st (i : Id), f { st with id := i } = f st)
    (x : ActId) (n : Nat) (l : List Start) : (madeStarts x n l).filterMap f = l.filterMap f := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.filterMap_cons, hf, ih]

theorem madeStarts_length (x : ActId) (n : Nat) (l : List Start) :
    (madeStarts x n l).length = l.length := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih => simp only [madeStarts, List.length_cons, ih]

theorem statesOf_idsOf (t : Table) (a : Act) : statesOf (t.idsOf a) = statesOf a := by
  unfold Table.idsOf
  split
  · unfold statesOf
    exact madeStarts_filterMap _ (fun _ _ => rfl) _ _ _
  · rfl

theorem onKeys_idsOf (t : Table) (a : Act) (started : List Item) :
    onKeys (t.idsOf a) started = onKeys a started := by
  unfold Table.idsOf
  split
  · unfold onKeys
    rw [madeStarts_any (fun x => x.kind == Kind.key) (fun _ _ => rfl)]
  · rfl

theorem mustSign_idsOf (t : Table) (a : Act) (started : List Item) :
    mustSign t (t.idsOf a) started = mustSign t a started := by
  unfold mustSign
  rw [idsOf_place, statesOf_idsOf]

theorem signed_idsOf (t : Table) (a : Act) (si : SignIns) :
    signed (t.idsOf a) si = signed a si := by
  unfold signed
  rw [idsOf_sender]

/-- `v5` reads the base at the point `v3` does. -/
theorem judgingPoint_v5 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = judgingPoint Table.v3 s a := rfl

/-- What the judge asks of a taken act, in the base's sign-ins at its judging
point, which is `policyFor`'s. -/
theorem siOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    siOf Table.v5 b s a = (policyFor b s a).toSignIns := by
  unfold siOf nowOf policyFor
  rw [judgingPoint_idsOf, judgingPoint_v5]
  rfl

theorem keys_of_signed {a : Act} {si : SignIns} (h : signed a si = true) :
    ∃ p k, a.sender.who = .person p ∧ a.sender.key = some k ∧ (p, k) ∈ si.keys := by
  unfold signed at h
  cases hw : a.sender.who with
  | person p =>
    cases hk : a.sender.key with
    | none => simp [hw, hk] at h
    | some k =>
      simp only [hw, hk, List.contains_iff_mem] at h
      exact ⟨p, k, rfl, rfl, h⟩
  | _ => simp [hw] at h

theorem ownerState_none_of_unmade {started : List Item} (h : unmade started = true) :
    ownerState started = none := by
  unfold unmade at h
  simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
    not_or] at h
  unfold ownerState
  have : started.filter (fun it => it.kind == .ownerState) = [] := by
    rw [List.filter_eq_nil_iff]
    intro it hit
    have := (h it hit).2
    simpa using this
  rw [this]
  rfl

/-- Where signatures are on, `mustSign` holds. -/
theorem mustSign_of_on {a : Act} {s : State} (hp : a.place = .fixed)
    (hon : signaturesOn Table.v5 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) :
    mustSign Table.v5 a s.started = true := by
  have hsf : Table.v5.signFixed = true := rfl
  have hla : Table.v5.lanesAreMade = true := rfl
  unfold mustSign
  rcases hon with hon | ⟨hu, os, hos, hsig⟩
  · by_cases hu : unmade s.started = true
    · exfalso
      unfold signaturesOn inBase at hon
      simp [hu, ownerState_none_of_unmade hu, hla] at hon
    · have hu' : unmade s.started = false := by simpa using hu
      unfold signaturesOn inBase at hon
      simp only [hu', hla, Bool.not_false, Bool.and_true, Bool.true_and] at hon
      simp [hsf, hp, hu', hon]
  · have : (statesOf a).any (·.signatures) = true := List.any_eq_true.2 ⟨os, hos, hsig⟩
    simp [hsf, hp, hu, this]

/-- The first conjunct a taken act owes its signing, read at the act as made. -/
theorem taken_signed_where_asked {b : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 b s a = .taken) (hm : mustSign Table.v5 a s.started = true) :
    signed a (policyFor b s a).toSignIns = true := by
  have hB := (Backed_iff.mp (judge_taken_backed hj)).2.2.2.1
  rw [mustSign_idsOf, hm, signed_idsOf, siOf_v5] at hB
  simpa using hB

/-- Law 32. -/
theorem everyActOnTheFixedPathIsSigned : Machine.Laws.everyActOnTheFixedPathIsSigned := by
  intro b l a _ hj hp hon
  have hs := taken_signed_where_asked hj (mustSign_of_on hp hon)
  obtain ⟨p, k, h1, h2, h3⟩ := keys_of_signed hs
  exact ⟨p, k, h1, h2, h3⟩

/-- Law 32 (the C8 clause). -/
theorem anActOnHerKeysIsSigned : Machine.Laws.anActOnHerKeysIsSigned := by
  intro b l a _ hj hk hkey
  have hB := (Backed_iff.mp (judge_taken_backed hj)).2.2.2.2.1
  rw [onKeys_idsOf, signed_idsOf, siOf_v5] at hB
  have hsf : Table.v5.signFixed = true := rfl
  -- after neon: the hypothesis is "not her first key", `firstKey` read as a Prop
  have hne : firstKey (Table.v5.idsOf a) l.state.started l.state.ended = false := by
    cases hf : firstKey (Table.v5.idsOf a) l.state.started l.state.ended with
    | false => rfl
    | true =>
      exfalso
      apply hkey
      unfold firstKey at hf
      rw [idsOf_ends, idsOf_sender, idsOf_place] at hf
      have hs : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl
      rw [hs, madeStarts_length] at hf
      simp only [Bool.and_eq_true, beq_iff_eq, List.isEmpty_iff, Bool.not_eq_true'] at hf
      obtain ⟨⟨⟨⟨he, hl⟩, hall⟩, ho⟩, hh⟩ := hf
      obtain ⟨p, hp⟩ : ∃ p, a.sender.who = .person p := by
        cases hpl : a.place <;> rw [hpl] at ho <;> simp [Place.owner?] at ho
        exact ⟨_, ho.symm⟩
      refine ⟨he, ?_, ho, ?_⟩
      · obtain ⟨st, hst⟩ := List.length_eq_one_iff.mp hl
        rw [hst] at hall
        have h1 := List.all_eq_true.mp hall _ (List.mem_singleton_self _)
        simp only [madeStarts, Bool.and_eq_true, beq_iff_eq] at h1
        exact ⟨st, hst, h1.1, h1.2⟩
      · rintro ⟨it, hit, hk1, hk2, hk3⟩
        have : holdsKey a.sender.who l.state.started l.state.ended = true := by
          unfold holdsKey
          rw [List.any_eq_true]
          refine ⟨it, hit, ?_⟩
          simp [hk1, hk2, hk3, hp, Party.isPerson]
        rw [this] at hh
        exact Bool.noConfusion hh
  rw [hsf, hk] at hB
  simp only [Bool.true_and, Bool.not_true, Bool.false_or, hne, Bool.or_false] at hB
  exact keys_of_signed hB

/-- Laws 32, 58. -/
theorem aRevokedKeyStopsWorkingWithinTheDoorsLag :
    Machine.Laws.aRevokedKeyStopsWorkingWithinTheDoorsLag := by
  intro b l a p k n d _ hrev h1 h2 hw hk hp hon hj
  have hs := taken_signed_where_asked hj (mustSign_of_on hp (Or.inl hon))
  obtain ⟨p', k', h1', h2', h3'⟩ := keys_of_signed hs
  rw [hw] at h1'; cases h1'
  rw [hk] at h2'; cases h2'
  have hjp := stamp_base_le_judgingPoint Table.v3 l.state a
  exact hrev _ (by omega) h3'

/-! ## Which key signs -/

def withKey (a : Act) (k : Option Nat) : Act := { a with sender := { a.sender with key := k } }

theorem idsOf_withKey (a : Act) (k : Option Nat) :
    Table.v5.idsOf (withKey a k) = withKey (Table.v5.idsOf a) k := rfl

theorem startBacked_sig (t : Table) (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent)
    (e : List Id) (n : Stamp) (si : SignIns) (st : Start) (o : List Id) (r : List (Id × Nat))
    (h : signed (withKey a k) si = signed a si) :
    startBacked t (withKey a k) s sn e n si st o r = startBacked t a s sn e n si st o r := by
  unfold startBacked payloadOk
  simp only [h]
  rfl

theorem Backed_key_sig (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent) (e : List Id)
    (n : Stamp) (si : SignIns) (t : Table) (o : List Id) (r : List (Id × Nat))
    (h : signed (withKey a k) si = signed a si) :
    Backed (withKey a k) s sn e n si t o r = Backed a s sn e n si t o r := by
  unfold Backed
  rw [h]
  simp only [startBacked_sig t a k s sn e n si _ o r h]
  rfl

theorem judge_key_sig {b : BaseRecord} {s : State} {a : Act} {k : Option Nat}
    (h : signed (withKey a k) (siOf Table.v5 b s a) = signed a (siOf Table.v5 b s a)) :
    judge Table.v5 b s (withKey a k) = judge Table.v5 b s a := by
  have hB : backedOk Table.v5 b s (withKey a k) = backedOk Table.v5 b s a := by
    unfold backedOk
    rw [idsOf_withKey]
    have : siOf Table.v5 b s (withKey a k) = siOf Table.v5 b s a := rfl
    rw [this]
    exact Backed_key_sig _ _ _ _ _ _ _ _ _ _ (by rw [← signed_idsOf Table.v5 a, ← signed_idsOf Table.v5 (withKey a k)] at h; exact h)
  rw [judge_eq, judge_eq, hB]
  rfl

/-- Law 33. -/
theorem severalKeysAreOneVoice : Machine.Laws.severalKeysAreOneVoice := by
  intro b l a p k k' _ hw hk hk'
  have h := @judge_key_sig b l.state (withKey a (some k)) (some k') (by
    rw [siOf_v5]
    have e : policyFor b l.state (withKey a (some k)) = policyFor b l.state a := rfl
    rw [e]
    simp only [signed, withKey, hw]
    rw [List.contains_iff_mem.2 hk, List.contains_iff_mem.2 hk'])
  exact h.symm

/-! ## What the policy reads of a state (law 7, 56, 60) -/

theorem policyOf_keys (s : State) (p k : Nat) :
    (p, k) ∈ (policyOf s).keys ↔
      ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
        it.payload = .body (.num k) ∧ it.id ∉ s.ended := by
  simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true, beq_iff_eq,
    Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
  constructor
  · rintro ⟨it, ⟨hit, hk, hn⟩, h⟩
    refine ⟨it, hit, hk, ?_, ?_, hn⟩
    · split at h
      · rename_i q _ hh _; cases h; exact hh
      · cases h
    · split at h
      · rename_i q _ _ hnum; cases h
        unfold numOf at hnum
        split at hnum
        · cases hnum; assumption
        · cases hnum
      · cases h
  · rintro ⟨it, hit, hk, hh, hpl, hn⟩
    refine ⟨it, ⟨hit, hk, hn⟩, ?_⟩
    simp [hh, numOf, hpl]

theorem policyOf_ways (s : State) (w : Nat) :
    w ∈ (policyOf s).ways ↔
      ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
        it.id ∉ s.ended := by
  simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true, beq_iff_eq,
    Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
  constructor
  · rintro ⟨it, ⟨hit, hk, hn⟩, h⟩
    refine ⟨it, hit, hk, ?_, hn⟩
    unfold numOf at h
    split at h
    · cases h; assumption
    · cases h
  · rintro ⟨it, hit, hk, hpl, hn⟩
    exact ⟨it, ⟨hit, hk, hn⟩, by simp [numOf, hpl]⟩

theorem policyOf_agents (s : State) (n : AgentId) (p : Nat) :
    (n, p) ∈ (policyOf s).agents ↔
      ∃ it ∈ s.started, it.kind = .agentOf ∧ it.holder = .agent n ∧
        it.place = .person p ∧ it.id ∉ s.ended := by
  simp only [policyOf, List.mem_filterMap, List.mem_filter, Bool.and_eq_true, beq_iff_eq,
    Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not]
  constructor
  · rintro ⟨it, ⟨hit, hk, hn⟩, h⟩
    refine ⟨it, hit, hk, ?_, ?_, hn⟩
    · split at h
      · rename_i q r hh hpl; cases h; exact hh
      · cases h
    · split at h
      · rename_i q r hh hpl; cases h; exact hpl
      · cases h
  · rintro ⟨it, hit, hk, hh, hpl, hn⟩
    exact ⟨it, ⟨hit, hk, hn⟩, by simp [hh, hpl]⟩

theorem baseStep_prefix (t : Table) (x : Line × BaseRecord) (a : Act) :
    x.2 <+: (baseStep t x a).2 := by
  obtain ⟨c, hc⟩ := Machine.Proofs.Ed3.Reached.baseStep_record t x a
  exact ⟨c, hc.symm⟩

/-- The base's record ends in the policy of its line, kept by one step. -/
theorem baseStep_last (t : Table) (hp : t.pointsOnChange = true) (x : Line × BaseRecord) (a : Act)
    (h : x.2.getLast? = some (policyOf x.1.state)) :
    (baseStep t x a).2.getLast? = some (policyOf (baseStep t x a).1.state) := by
  unfold baseStep
  simp only []
  generalize (if t.baseAtOwnPosition = true then
    { a with stamp := { a.stamp with base := x.2.length } } else a) = a'
  generalize hl : x.1.step t x.2 a' = l'
  have hcase : (l' = x.1) ∨
      (∃ v : Verdict, l'.record = x.1.record ++ [⟨t.idsOf a', v, judgingPoint t x.1.state a',
          actRoot a' x.1.state.started (x.2.at (judgingPoint t x.1.state a').base).agents⟩] ∧
        l'.state = (if v == .taken then x.1.state.take (t.idsOf a') (judgingPoint t x.1.state a')
          (actRoot a' x.1.state.started (x.2.at (judgingPoint t x.1.state a').base).agents)
          else x.1.state)) := by
    rw [← hl]
    unfold Line.step
    cases x.1.answer t x.2 a' with
    | judged v => exact Or.inr ⟨v, rfl, rfl⟩
    | again v => exact Or.inl rfl
    | used => exact Or.inl rfl
  simp only [hp, Bool.not_true, Bool.false_or]
  rcases hcase with h1 | ⟨v, hrec, hst⟩
  · simp [h1, h]
  · by_cases hv : v = .taken
    · subst hv
      simp only [hrec, hst, beq_self_eq_true, ite_true, List.length_append, List.length_singleton,
        List.getLast?_append, List.getLast?_singleton, Option.some_or, Option.any_some,
        Bool.and_true, Bool.and_self, bne_iff_ne, ne_eq, Bool.or_eq_true, decide_eq_true_eq]
      generalize policyOf (x.fst.state.take (t.idsOf a') (judgingPoint t x.fst.state a')
        (actRoot a' x.fst.state.started (x.snd.at (judgingPoint t x.fst.state a').base).agents)) = P
      by_cases hq : P = policyOf x.fst.state
      · cases hpl : a'.place <;> simp [hq, h, hpl]
      · simp [hq]
    · have hvb : (v == Verdict.taken) = false := by simpa using hv
      simp [hrec, hst, hvb, h]

theorem whole_base_last (t : Table) (hp : t.pointsOnChange = true) :
    ∀ (h : List Arrival) (w : Whole), w.base.2.getLast? = some (policyOf w.base.1.state) →
      (Whole.run t w h).base.2.getLast? = some (policyOf (Whole.run t w h).base.1.state) := by
  intro h
  induction h with
  | nil => intro w hw; exact hw
  | cons x rest ih =>
    intro w hw
    apply ih (w.step t x)
    cases x with
    | base a => exact baseStep_last t hp w.base a hw
    | lane m a => exact hw

theorem reachedBase_last {t : Table} (hp : t.pointsOnChange = true) {b : BaseRecord} {l : Line}
    (h : ReachedBase t b l) : b.getLast? = some (policyOf l.state) := by
  obtain ⟨w, ⟨d, ns, hs, -, -, rfl⟩, hw⟩ := h
  have := whole_base_last t hp hs (Whole.begin d ns) (by simp [Whole.begin])
  rw [hw] at this
  exact this

theorem madeStarts_mem (x : ActId) (st : Start) :
    ∀ (n : Nat) (l : List Start), st ∈ l → ∃ i, { st with id := i } ∈ madeStarts x n l := by
  intro n l
  induction l generalizing n with
  | nil => intro h; cases h
  | cons s rest ih =>
    intro h
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨_, List.mem_cons_self ..⟩
    · obtain ⟨i, hi⟩ := ih (n + 1) h
      exact ⟨i, List.mem_cons_of_mem _ hi⟩

/-- Laws 5, 7, 30, 32, 56, 60. -/
theorem theBasesRecordIsItsLinesPolicy : Machine.Laws.theBasesRecordIsItsLinesPolicy :=
  ⟨fun _ _ h => reachedBase_last rfl h,
   fun _ l a _ => baseStep_prefix Table.v5 (l, _) a,
   fun s p k _ => policyOf_keys s p k,
   fun s w _ => policyOf_ways s w,
   fun s n p _ => policyOf_agents s n p⟩

end Machine.Proofs.Ed3.F_Identity
