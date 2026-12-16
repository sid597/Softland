import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.F_Identity
import Machine.LawsPairs.F_Identity
import Machine.Proofs.Ed4.Reached_Proofs

/-!
# F_Identity, run 5, stage 3, tier 1 (sonnet)

Proofs of the statements of `Machine/Laws/F_Identity.lean` of the frozen core
`28c5f962` (edition 4). Copied from run 4's `Ed3/F_Identity_Proofs{,2,3}.lean`
and mended where the core moved: the deploy's lock and first owner
(`SignIns.atDeploy`), `mustSign` and `Backed` reading which line it is
(`ln`), the empty base (`Whole.empty`). Through the contract
(`judge_taken_backed`, `Backed_iff`, `Backed_starts`, `Backed_ends`,
`Backed_placed`, `startBacked_*`, `judge_taken_live`, `Line.step_state`,
`mem_take_started`, `take_started`) and `Reached.reached_of_step`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.F_Identity

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached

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

theorem mustSign_idsOf (t : Table) (a : Act) (started : List Item) (ln : LineOf) :
    mustSign t (t.idsOf a) started ln = mustSign t a started ln := by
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
point, which is `policyFor`'s (edition 4: with the deploy's lock and first
owner set from the state, which no key reads). -/
theorem siOf_keys (b : BaseRecord) (s : State) (a : Act) :
    (siOf Table.v5 b s a).keys = (policyFor b s a).keys := by
  unfold siOf nowOf policyFor
  rw [judgingPoint_idsOf, judgingPoint_v5]
  rfl

theorem signed_congr {a : Act} {si si' : SignIns} (h : si.keys = si'.keys) :
    signed a si = signed a si' := by
  unfold signed; rw [h]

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

theorem ownerState_some_item {started : List Item} {x : Id × OwnerState}
    (h : ownerState started = some x) : ∃ it ∈ started, it.kind = .ownerState := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => rw [hl] at h; cases h
  | some it =>
    have hm := List.mem_of_getLast? hl
    rw [List.mem_filter] at hm
    exact ⟨it, hm.1, by simpa using hm.2⟩

theorem unmade_false_of_ownerState {started : List Item} {ln : LineOf} {x : Id × OwnerState}
    (h : ownerState started = some x) : unmade started ln = false := by
  obtain ⟨it, hit, hk⟩ := ownerState_some_item h
  have : started.any (fun it => it.kind == .lane || it.kind == .ownerState) = true :=
    List.any_eq_true.2 ⟨it, hit, by simp [hk]⟩
  cases ln <;> simp [unmade, this]

/-- Where signatures are on, `mustSign` holds. -/
theorem mustSign_of_on {a : Act} {s : State} (hp : a.place = .fixed)
    (hon : signaturesAreOnAt s = true ∨
      (unmade s.started s.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) :
    mustSign Table.v5 a s.started s.line = true := by
  have hsf : Table.v5.signFixed = true := rfl
  unfold mustSign
  rcases hon with hon | ⟨hu, os, hos, hsig⟩
  · unfold signaturesAreOnAt at hon
    simp only [Bool.or_eq_true, beq_iff_eq] at hon
    rcases hon with hb | ho
    · rw [hb]; simp [hsf, hp, unmade, isBase]
    · cases hh : ownerState s.started with
      | none => rw [hh] at ho; simp at ho
      | some x =>
        have hu := unmade_false_of_ownerState (ln := s.line) hh
        rw [hh] at ho
        simp only [Option.any_some] at ho
        simp [hsf, hp, hu, hh, ho]
  · have : (statesOf a).any (·.signatures) = true := List.any_eq_true.2 ⟨os, hos, hsig⟩
    simp [hsf, hp, hu, this]

/-- The first conjunct a taken act owes its signing, read at the act as made. -/
theorem taken_signed_where_asked {b : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 b s a = .taken) (hm : mustSign Table.v5 a s.started s.line = true) :
    signed a (siOf Table.v5 b s a) = true := by
  have hB := (Backed_iff.mp (judge_taken_backed hj)).2.2.2.2.1
  rw [mustSign_idsOf, hm, signed_idsOf] at hB
  simpa using hB

/-- Law 32. -/
theorem everyActOnTheFixedPathIsSigned : Machine.Laws.everyActOnTheFixedPathIsSigned := by
  intro b l a _ hj hp hon
  have hs := taken_signed_where_asked hj (mustSign_of_on hp hon)
  obtain ⟨p, k, h1, h2, h3⟩ := keys_of_signed hs
  rw [siOf_keys] at h3
  exact ⟨p, k, h1, h2, h3⟩

/-- Law 32 (the C8 clause). -/
theorem anActOnHerKeysIsSigned : Machine.Laws.anActOnHerKeysIsSigned := by
  intro b l a _ hj hk hkey
  have hB := (Backed_iff.mp (judge_taken_backed hj)).2.2.2.2.2.1
  rw [onKeys_idsOf, signed_idsOf] at hB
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
  obtain ⟨p, k, h1, h2, h3⟩ := keys_of_signed hB
  rw [siOf_keys] at h3
  exact ⟨p, k, h1, h2, h3⟩

/- Taken out after neon (run 5, stage 4): the statement's words changed
(`R5/sections/F_Identity-after-neon.md`); mended in `F_Identity_Proofs3.lean`.
/-- Laws 32, 58. -/
theorem aRevokedKeyStopsWorkingWithinTheDoorsLag :
    Machine.Laws.aRevokedKeyStopsWorkingWithinTheDoorsLag := by
  intro b l a p k n d _ hrev h1 h2 hw hk hp hon hj
  have hs := taken_signed_where_asked hj (mustSign_of_on hp (Or.inl hon))
  obtain ⟨p', k', h1', h2', h3'⟩ := keys_of_signed hs
  rw [siOf_keys] at h3'
  rw [hw] at h1'; cases h1'
  rw [hk] at h2'; cases h2'
  have hjp := stamp_base_le_judgingPoint Table.v3 l.state a
  exact hrev _ (by omega) h3'
-/

/-! ## Which key signs -/

def withKey (a : Act) (k : Option Nat) : Act := { a with sender := { a.sender with key := k } }

theorem idsOf_withKey (a : Act) (k : Option Nat) :
    Table.v5.idsOf (withKey a k) = withKey (Table.v5.idsOf a) k := rfl

theorem startBacked_sig (t : Table) (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent)
    (e : List Id) (n : Stamp) (si : SignIns) (st : Start) (o : List Id) (r : List (Id × Nat))
    (ln : LineOf)
    (h : signed (withKey a k) si = signed a si) :
    startBacked t (withKey a k) s sn e n si st o r ln = startBacked t a s sn e n si st o r ln := by
  unfold startBacked payloadOk
  simp only [h]
  rfl

theorem Backed_key_sig (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent) (e : List Id)
    (n : Stamp) (si : SignIns) (t : Table) (o : List Id) (r : List (Id × Nat)) (ln : LineOf)
    (h : signed (withKey a k) si = signed a si) :
    Backed (withKey a k) s sn e n si t o r ln = Backed a s sn e n si t o r ln := by
  unfold Backed
  rw [h]
  simp only [startBacked_sig t a k s sn e n si _ o r ln h]
  rfl

theorem judge_key_sig {b : BaseRecord} {s : State} {a : Act} {k : Option Nat}
    (h : signed (withKey a k) (siOf Table.v5 b s a) = signed a (siOf Table.v5 b s a)) :
    judge Table.v5 b s (withKey a k) = judge Table.v5 b s a := by
  have hB : backedOk Table.v5 b s (withKey a k) = backedOk Table.v5 b s a := by
    unfold backedOk
    rw [idsOf_withKey]
    have : siOf Table.v5 b s (withKey a k) = siOf Table.v5 b s a := rfl
    rw [this]
    exact Backed_key_sig _ _ _ _ _ _ _ _ _ _ _
      (by rw [← signed_idsOf Table.v5 a, ← signed_idsOf Table.v5 (withKey a k)] at h; exact h)
  rw [judge_eq, judge_eq, hB]
  rfl

/-- Law 33. -/
theorem severalKeysAreOneVoice : Machine.Laws.severalKeysAreOneVoice := by
  intro b l a p k k' _ hw hk hk'
  have h := @judge_key_sig b l.state (withKey a (some k)) (some k') (by
    have e : policyFor b l.state (withKey a (some k)) = policyFor b l.state a := rfl
    have e1 := signed_congr (a := withKey (withKey a (some k)) (some k'))
      (si := siOf Table.v5 b l.state (withKey a (some k))) (si' := (policyFor b l.state a).toSignIns)
      (by rw [siOf_keys, e])
    have e2 := signed_congr (a := withKey a (some k))
      (si := siOf Table.v5 b l.state (withKey a (some k))) (si' := (policyFor b l.state a).toSignIns)
      (by rw [siOf_keys, e])
    rw [e1, e2]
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
  obtain ⟨c, hc⟩ := baseStep_record t x a
  exact ⟨c, hc.symm⟩

/-- The base's record ends in the policy of its line, kept by one step. -/
theorem baseStep_last (t : Table) (hp : t.pointsOnChange = true) (x : Line × BaseRecord) (a : Act)
    (h : x.2.getLast? = some (policyOf x.1.state)) :
    (baseStep t x a).2.getLast? = some (policyOf (baseStep t x a).1.state) := by
  unfold baseStep
  simp only []
  generalize (if t.baseAtOwnPosition = true then
    { a with stamp := { a.stamp with base := x.2.length - 1 } } else a) = a'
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
  obtain ⟨w, ⟨ns, hs, -, rfl⟩, hw⟩ := h
  have := whole_base_last t hp hs (Whole.empty t ns) (by simp [Whole.empty])
  rw [hw] at this
  exact this

/-- Laws 5, 7, 30, 32, 56, 60. -/
theorem theBasesRecordIsItsLinesPolicy : Machine.Laws.theBasesRecordIsItsLinesPolicy :=
  ⟨fun _ _ h => reachedBase_last rfl h,
   fun _ l a _ => baseStep_prefix Table.v5 (l, _) a,
   fun s p k _ => policyOf_keys s p k,
   fun s w _ => policyOf_ways s w,
   fun s n p _ => policyOf_agents s n p⟩

/-! ## What a taken act's starts are -/

theorem siOf_agents (b : BaseRecord) (s : State) (a : Act) :
    (siOf Table.v5 b s a).agents = (policyFor b s a).agents := by
  unfold siOf nowOf policyFor
  rw [judgingPoint_idsOf, judgingPoint_v5]
  rfl

theorem idsOf_v5_starts (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem stood_idsOf (t : Table) (a : Act) (s : List Item) : stood (t.idsOf a) s = stood a s := by
  unfold stood; rw [idsOf_standsOn, idsOf_sender]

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

/-- A start of a taken act, as the gate made its id, is backed. -/
theorem taken_start {b : BaseRecord} {s : State} {a : Act} (hj : judge Table.v5 b s a = .taken)
    {st : Start} (hst : st ∈ a.starts) :
    ∃ i, ({ st with id := i } : Start) ∈ (Table.v5.idsOf a).starts ∧
      startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
        (siOf Table.v5 b s a) { st with id := i } (outsideOf Table.v5 b s a)
        (rootsOf Table.v5 b s a) s.line = true := by
  obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
  rw [← idsOf_v5_starts] at hi
  exact ⟨i, hi, Backed_starts (judge_taken_backed hj) _ hi⟩

theorem nextActAt_reached {b : BaseRecord} {l : Line} {a : Act} (h : nextActAt Table.v5 b l a) :
    Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

theorem owner_person {pl : Place} {p : Nat} (h : pl.owner? = some (.person p)) : pl = .person p := by
  cases pl <;> simp_all [Place.owner?]

/-! ## Law 56: only a person adds a key for herself -/

theorem madeStarts_filter_length (p : Start → Bool) (hf : ∀ st (i : Id), p { st with id := i } = p st)
    (x : ActId) (n : Nat) (l : List Start) :
    ((madeStarts x n l).filter p).length = (l.filter p).length := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih =>
    simp only [madeStarts, List.filter_cons, hf]
    split <;> simp [ih]

theorem onlyAPersonAddsAKeyForHerself : Machine.Laws.onlyAPersonAddsAKeyForHerself := by
  intro b l a _ hj st hst hk
  obtain ⟨i, hi, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hpl := Backed_placed (judge_taken_backed hj)
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .ownKey := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownKey
    rw [hk]; rfl
  simp only [starterOk, hc] at hso
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hpl
  have hp1 := (hpl.1 _ hi).2
  have hs : (Table.v5.entry Kind.key).sits = .person := rfl
  have hfk : Table.v5.firstKeyEver = true := rfl
  simp only [hk, hs, idsOf_place, idsOf_sender] at hp1
  cases hh : st.holder with
  | person p =>
    simp only [hh] at hso hp1
    simp only [Bool.and_eq_true, beq_iff_eq, idsOf_sender] at hso
    obtain ⟨hw, hso⟩ := hso
    have hpp : a.place = .person p := by
      apply owner_person; simpa using hp1
    refine ⟨p, rfl, hw, hpp, ?_⟩
    rw [signed_idsOf, hfk] at hso
    rcases Bool.or_eq_true_iff.mp hso with hsg | hsg
    · obtain ⟨p', k, hw', hk', hm⟩ := keys_of_signed hsg
      rw [hw] at hw'; cases hw'
      rw [siOf_keys] at hm
      exact Or.inl ⟨k, hk', hm⟩
    · right
      simp only [Bool.and_eq_true, Bool.true_or, Bool.or_eq_true, Bool.not_eq_true',
        List.any_eq_false, beq_iff_eq, not_and] at hsg
      -- after neon: the one-key count of `.ownKey`'s unsigned roads
      refine ⟨?_, ?_⟩
      · have h0 := hsg.1
        rw [idsOf_v5_starts, madeStarts_filter_length _ (fun _ _ => rfl)] at h0
        exact h0
      rcases hsg.2 with h1 | ⟨h1, h2⟩
      · left
        rintro ⟨it, hit, hk1, hh1⟩
        exact absurd hh1 (by simpa [hk1] using h1 it hit)
      · right
        refine ⟨?_, h2⟩
        rintro ⟨it, hit, hk1, hh1, he⟩
        have := h1 it hit ⟨hk1, hh1⟩
        simp_all
  | _ => simp [hh] at hso

/-! ## Law 60: an agent is one person's -/

/-- What a backed start of whose agent an agent is holds, under `Table.v5`:
its holder is an agent whose id is made from the sender, in her own record. -/
theorem agentOf_start {b : BaseRecord} {s : State} {a : Act} {st : Start}
    (hsb : startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) st (outsideOf Table.v5 b s a) (rootsOf Table.v5 b s a) s.line = true)
    (hk : st.kind = .agentOf) :
    ∃ n, st.holder = .agent n ∧ a.sender.who = .person n.person ∧ a.place = .person n.person := by
  have hso := startBacked_starterOk hsb
  have hpo := startBacked_payloadOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownRecord := by
    rw [hk]; rfl
  simp only [starterOk, hc, idsOf_place, idsOf_sender] at hso
  have hmi : Table.v5.madeIds = true := rfl
  unfold payloadOk at hpo
  rw [hk] at hpo
  split at hpo <;> try simp_all
  cases hh : st.holder with
  | agent n =>
    rw [hh] at hpo
    simp only [idsOf_sender, beq_iff_eq] at hpo
    rw [hpo] at hso
    exact ⟨n, rfl, hpo, owner_person (by simpa using hso)⟩
  | _ => rw [hh] at hpo; simp at hpo

/-- In a reached state, a record of whose agent an agent is sits in the record
of the person its id is made from. -/
def AgentsHome (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .agentOf → ∀ n, it.holder = .agent n → it.place = .person n.person

theorem agentsHome_step (b : BaseRecord) (l : Line) (a : Act) (h : AgentsHome l.state) :
    AgentsHome (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk n hn
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk n hn
    · rw [hpl, idsOf_place]
      have hsb := Backed_starts (judge_taken_backed hj) st hst
      subst hts
      obtain ⟨m, hm, -, hp⟩ := agentOf_start hsb hk
      have hmn : Party.agent m = Party.agent n := hm.symm.trans hn
      injection hmn with hmn
      subst hmn
      exact hp

theorem agentsHome : ∀ s, Reached Table.v5 s → AgentsHome s :=
  reached_of_step (fun it hit => by simp at hit) (fun _ it hit => by simp at hit) agentsHome_step

/-- Laws 40, 43, 55, 60. -/
theorem anAgentIsOnePersonsAgent : Machine.Laws.anAgentIsOnePersonsAgent := by
  intro s n p q hr hp hq
  have hh := agentsHome s hr
  obtain ⟨it, hit, hk, hn, hpl, -⟩ := (policyOf_agents s n p).mp hp
  obtain ⟨it', hit', hk', hn', hpl', -⟩ := (policyOf_agents s n q).mp hq
  have e1 := hh it hit hk n hn
  have e2 := hh it' hit' hk' n hn'
  rw [hpl] at e1
  rw [hpl'] at e2
  injection e1 with e1
  injection e2 with e2
  exact ⟨e1.trans e2.symm, e1⟩

/-! ## Ids differ in a reached state (law 54) -/

theorem distinct_iff_nodup {l : List Id} : distinct l = true ↔ l.Nodup := by
  induction l with
  | nil => simp [distinct]
  | cons x xs ih => simp [distinct, ih, List.nodup_cons]

def IdsDiffer (s : State) : Prop := (s.started.map (·.id)).Nodup

theorem idsDiffer_step (b : BaseRecord) (l : Line) (a : Act) (h : IdsDiffer l.state) :
    IdsDiffer (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    have hl := judge_taken_live hj
    have hnew := liveWith_starts_new hl
    have hd := distinct_iff_nodup.mp (liveWith_distinct hl)
    unfold IdsDiffer
    rw [take_started]
    simp only [List.map_append, List.map_map, Function.comp_def]
    rw [List.nodup_append]
    refine ⟨h, hd, ?_⟩
    intro x hx y hy hxy
    subst hxy
    obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hy
    have := hnew st hst
    exact absurd hx (by simpa using this)

theorem idsDiffer : ∀ s, Reached Table.v5 s → IdsDiffer s :=
  reached_of_step (by simp [IdsDiffer]) (fun _ => by simp [IdsDiffer]) idsDiffer_step

theorem find_of_nodup :
    ∀ (l : List Item) (it : Item), (l.map (·.id)).Nodup → it ∈ l → find l it.id = some it
  | [], _, _, h => by cases h
  | x :: xs, it, hn, hm => by
    rw [List.map_cons, List.nodup_cons] at hn
    unfold find
    rw [List.find?_cons]
    rcases List.mem_cons.mp hm with rfl | hm
    · simp
    · have hne : (x.id == it.id) = false := by
        simp only [beq_eq_false_iff_ne, ne_eq]
        intro h; exact hn.1 (List.mem_map.mpr ⟨it, hm, h.symm⟩)
      rw [hne]
      exact find_of_nodup xs it hn.2 hm

/-- Law 60. -/
theorem onlyAPersonSaysWhoseAgentIsHers : Machine.Laws.onlyAPersonSaysWhoseAgentIsHers := by
  intro b l a hn hj
  refine ⟨?_, ?_⟩
  · intro st hst hk
    obtain ⟨i, -, hsb⟩ := taken_start hj hst
    obtain ⟨n, hh, hw, hp⟩ := agentOf_start hsb hk
    exact ⟨n.person, n.value, hw, hp, hh⟩
  · intro it hit he hk
    have hnd := idsDiffer l.state (nextActAt_reached hn)
    have hf := find_of_nodup _ _ hnd hit
    have heb := Backed_ends (judge_taken_backed hj) it.id (by rw [idsOf_ends]; exact he)
    unfold endBacked at heb
    rw [hf] at heb
    dsimp only at heb
    have hce : codeEnders Table.v5 it (Table.v5.idsOf a).sender.who = [.recordOwner] := by
      unfold codeEnders; rw [hk]; rfl
    rw [hce] at heb
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.and_eq_true, beq_iff_eq,
      idsOf_place, idsOf_sender] at heb
    obtain ⟨h1, h2⟩ := heb
    cases hpl : a.place with
    | person p =>
      rw [hpl] at h1 h2
      simp only [Place.owner?, Option.some.injEq] at h1
      exact ⟨p, h2, h1.symm⟩
    | _ => rw [hpl] at h1; simp [Place.owner?] at h1

/-! ## Laws 24, 60: a lend to an agent not hers -/

theorem aLendToAnAgentNotHersNeedsTheRightToGive :
    Machine.Laws.aLendToAnAgentNotHersNeedsTheRightToGive := by
  intro b l a st n _ hj hst hk hh hnot
  obtain ⟨i, -, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .lend := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend
    rw [hk]; rfl
  simp only [starterOk, hc, hh, stood_idsOf, idsOf_place, idsOf_sender] at hso
  split at hso
  case h_1 r it s hpay hsrc hright =>
    simp only [Bool.and_eq_true, Bool.or_eq_true] at hso
    obtain ⟨⟨⟨hev, -⟩, hg⟩, -⟩ := hso
    have hgive : s.give = true := by
      rcases hg with hg | hg
      · exact hg
      · cases hw : a.sender.who with
        | person p =>
          rw [hw] at hg
          simp only [siOf_agents, List.contains_iff_mem, decide_eq_true_eq] at hg
          exact absurd hg (hnot p hw)
        | _ => rw [hw] at hg; simp at hg
    have hright' : rightNow l.state.started it a.place = some s := by simpa [hsrc] using hright
    obtain ⟨j, hj1, hj2⟩ := Option.bind_eq_some_iff.mp hsrc
    have hidj : it.id = j := by simpa using List.find?_some hj2
    have hmem := List.mem_of_find?_eq_some hj2
    unfold stood at hmem
    rw [List.mem_filter, List.mem_filterMap] at hmem
    obtain ⟨⟨j', hj', hfj⟩, hho⟩ := hmem
    unfold find at hfj
    have hin : it ∈ l.state.started := List.mem_of_find?_eq_some hfj
    have hidj' : it.id = j' := by simpa using List.find?_some hfj
    have hne : it.holder != .everyone := by simpa using hev
    have hhold : it.holder = a.sender.who := by
      simp only [Item.heldBy, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true] at hho
      rcases hho with h | ⟨h, -⟩
      · exact h
      · simp [h] at hne
    exact ⟨r, hpay, it, hin, by rw [hj1, hidj], by rw [hidj']; exact hj', hhold,
      s, hright', hgive⟩
  case h_4 => simp at hso
  all_goals
    exfalso
    cases hw : a.sender.who with
    | person p =>
      simp only [hw, Bool.and_eq_true, siOf_agents, List.contains_iff_mem, decide_eq_true_eq] at hso
      exact hnot p hw hso.1.2
    | _ => simp [hw] at hso

/-! ## Law 56, 57: where each kind sits -/

theorem line_cases {b : BaseRecord} {l : Line} {a : Act} (h : nextActAt Table.v5 b l a) :
    l.state.line = .base ∨ ∃ n, l.state.line = .lane n := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact Or.inl (aReachedBaseSaysItIsTheBase h)
  · exact Or.inr (aReachedLaneIsALane h)

/-- Where each kind sits in `Table.v5`. -/
def sitsOf : Kind → Sits
  | .row | .given | .lent | .release | .hold | .rule | .limit | .setting | .narrowing => .part
  | .ownership | .ownerState | .lane | .voice | .challenge | .here => .fixed
  | .globalRule | .signInWay | .cap | .lendMax | .lanesBy | .hand
  | .lanesPace | .doorDistances => .policy
  | .key | .maker | .vault | .agentOf | .keyLeave => .person

theorem sits_v5 (k : Kind) : (Table.v5.entry k).sits = sitsOf k := by cases k <;> rfl

/-- Which kinds `Table.v5` starts only in the base. -/
def baseOnlyOf : Kind → Bool
  | .globalRule | .signInWay | .cap | .lendMax | .lanesBy | .hand
  | .lanesPace | .doorDistances
  | .key | .maker | .vault | .agentOf | .keyLeave => true
  | _ => false

theorem baseOnly_v5 (k : Kind) : (Table.v5.entry k).baseOnly = baseOnlyOf k := by
  cases k <;> rfl

theorem src_at {started : List Item} {src : Option Id} {pl : Place}
    (h : src.any (fun j => (find started j).any (·.place == pl)) = true) :
    ∃ it ∈ started, src = some it.id ∧ it.place = pl := by
  cases src with
  | none => simp at h
  | some j =>
    simp only [Option.any_some] at h
    cases hf : find started j with
    | none => rw [hf] at h; simp at h
    | some x =>
      rw [hf] at h
      simp only [Option.any_some, beq_iff_eq] at h
      unfold find at hf
      have hm := List.mem_of_find?_eq_some hf
      have hp := List.find?_some hf
      simp only [beq_iff_eq] at hp
      exact ⟨x, hm, by rw [hp], h⟩

/-- A lend or a release of a right is on a part: off a part `rightOn` gives
none, so the starter `.lend` finds no right to lend from. -/
theorem lend_right_on_part {b : BaseRecord} {s : State} {a : Act} {st : Start}
    (hsb : startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) st (outsideOf Table.v5 b s a) (rootsOf Table.v5 b s a) s.line = true)
    (hk : st.kind = .lent ∨ st.kind = .release) (hr : ∃ r, st.payload = .body (.right r)) :
    ∃ n, a.place = .part n := by
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
    rcases hk with hk | hk <;> rw [hk] <;> rfl
  obtain ⟨r, hr⟩ := hr
  cases hpl : a.place with
  | part n => exact ⟨n, rfl⟩
  | _ =>
    exfalso
    simp only [starterOk, hc, hr, idsOf_place, hpl, rightNow, rightOn, Option.map_none,
      Option.bind_fun_none] at hso
    split at hso <;> simp_all

theorem part_of_admits {k : Kind} {pl : Place} (hs : sitsOf k = .part)
    (h : (sitsOf k).admits pl = true) : ∃ n, pl = .part n := by
  rw [hs] at h; cases pl <;> simp [Sits.admits] at h ⊢

theorem release_right {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {ln : LineOf} {st : Start} (hk : st.kind = .release)
    (h : payloadOk t a started ended si st ln = true) :
    ∃ r, st.payload = .body (.right r) := by
  unfold payloadOk at h
  rw [hk] at h
  revert h
  generalize st.payload = py
  cases py with
  | body bd => cases bd <;> simp
  | names c u => simp

theorem ite_true_cases {c : Prop} [Decidable c] {x y : Bool}
    (h : (if c then x else y) = true) : (c ∧ x = true) ∨ (¬ c ∧ y = true) := by
  by_cases hc : c
  · exact Or.inl ⟨hc, by rw [if_pos hc] at h; exact h⟩
  · exact Or.inr ⟨hc, by rw [if_neg hc] at h; exact h⟩

/-- Laws 17, 22, 24, 25, 34, 56, 57, 60, as the mender after neon left it, with
"started only in the base" read from which line it is (D1, D2). -/
theorem everyKindSitsWhereTheTableSays : Machine.Laws.everyKindSitsWhereTheTableSays := by
  intro b l a hn hj st hst
  obtain ⟨i, hi, hsb⟩ := taken_start hj hst
  have hpl := Backed_placed (judge_taken_backed hj)
  unfold placed at hpl
  simp only [Bool.and_eq_true, List.all_eq_true] at hpl
  have hp := hpl.1 _ hi
  simp only [Bool.and_eq_true, idsOf_place, idsOf_sender, sits_v5] at hp
  obtain ⟨⟨hA, hN⟩, hC⟩ := hp
  have hbase := (startBacked_iff.mp hsb).1
  rw [baseOnly_v5] at hbase
  have hshape := shapeOk_iff.mp (startBacked_shapeOk hsb)
  have hpay := startBacked_payloadOk hsb
  have hlr := fun hk hr => lend_right_on_part (st := { st with id := i }) hsb hk hr
  try dsimp only at hbase
  try dsimp only at hshape
  try dsimp only at hpay
  try dsimp only at hlr
  -- what a start that is neither a lend nor a release asks: its kind's place
  have hadm : st.kind ≠ .lent → st.kind ≠ .release → (sitsOf st.kind).admits a.place = true := by
    intro h1 h2
    rcases ite_true_cases hA with ⟨hc, -⟩ | ⟨-, hA⟩
    · simp [h1] at hc
    · simpa [h1, h2] using hA
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- on a part
    intro h
    rcases h with ⟨hon, hnl⟩ | hn | ⟨hl, hr⟩
    · by_cases hrel : st.kind = .release
      · exact hlr (Or.inr hrel) (release_right (a := Table.v5.idsOf a) hrel hpay)
      · have hs : sitsOf st.kind = .part := by
          revert hon; cases st.kind <;> simp [Kind.onAPart, sitsOf]
        exact part_of_admits hs (hadm hnl hrel)
    · exact part_of_admits (by rw [hn]; rfl) (hadm (by rw [hn]; decide) (by rw [hn]; decide))
    · exact hlr (Or.inl hl) hr
  · -- a lend that carries no right: where its source sits
    intro hl hnr
    rcases ite_true_cases hA with ⟨-, hA⟩ | ⟨hc, -⟩
    · exact src_at hA
    · exfalso; apply hc
      cases hpy : st.payload with
      | body bd => cases bd <;> first | exact absurd hpy (hnr _) | simp [hl, hpy]
      | names c u => simp [hl, hpy]
  · -- a narrowing: where the permission it narrows sits (B13)
    intro hn
    simp [hn] at hN
    exact src_at hN
  · -- the fixed path
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.onFixedPath] at h)
      (by intro e; rw [e] at h; simp [Kind.onFixedPath] at h)
    revert h hadm'
    cases st.kind <;> cases a.place <;> simp [Kind.onFixedPath, sitsOf, Sits.admits]
  · -- the policy
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.inThePolicy] at h)
      (by intro e; rw [e] at h; simp [Kind.inThePolicy] at h)
    revert h hadm'
    cases st.kind <;> cases a.place <;> simp [Kind.inThePolicy, sitsOf, Sits.admits]
  · -- a person's record: her own
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h)
      (by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h)
    have hna : st.kind ≠ .agentOf := by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h
    have hsp : sitsOf st.kind = .person := by
      revert h; cases st.kind <;> simp [Kind.inAPersonsRecord, sitsOf]
    rw [hsp] at hadm' hC
    simp [hna] at hC
    cases hq : a.place <;> rw [hq] at hadm' hC <;> simp [Sits.admits, Place.owner?] at hadm' hC
    exact ⟨_, rfl, hC.symm⟩
  · -- whose agent an agent is
    intro h
    have hadm' := hadm (by rw [h]; decide) (by rw [h]; decide)
    rw [h] at hadm'
    cases hq : a.place <;> rw [hq] at hadm' <;> simp [sitsOf, Sits.admits] at hadm'
    exact ⟨_, rfl⟩
  · -- the owners' leave: in the record of the person it is for
    intro h
    have hadm' := hadm (by rw [h]; decide) (by rw [h]; decide)
    rw [h] at hadm' hC
    cases hq : a.place <;> rw [hq] at hadm' hC <;> simp [sitsOf, Sits.admits, Place.owner?] at hadm' hC
    exact ⟨_, rfl, hC.symm⟩
  · -- started only in the base: the line says it is the base
    intro h
    have hb : baseOnlyOf st.kind = true := by
      revert h; cases st.kind <;> simp [Kind.inThePolicy, Kind.inAPersonsRecord, baseOnlyOf]
    simp only [hb, Bool.not_true, Bool.false_or] at hbase
    unfold inBase at hbase
    rcases line_cases hn with hl | ⟨m, hl⟩
    · exact hl
    · rw [hl] at hbase
      simp [isBase] at hbase
  · -- a row sits in a cell
    intro h
    rw [h] at hshape
    have hr : (Table.v5.entry Kind.row).lasts = .untilReplaced := rfl
    rw [hr] at hshape
    rcases hshape with h1 | h1 | h1
    · exact absurd h1.1 (by decide)
    · exact h1.2.2
    · exact absurd rfl h1.2.1

/-! ## Law 32: every other act is unsigned -/

theorem voiceSigned_v5 (started : List Item) (c : Content) (ln : LineOf) :
    voiceSigned Table.v5 started c ln = false := by
  have h1 : Table.v5.tActsOnState = false := rfl
  have h2 : Table.v5.signFixed = true := rfl
  simp [voiceSigned, h1, h2]

theorem payloadOk_withKey (t : Table) (a : Act) (k : Option Nat) (started : List Item)
    (ended : List Id) (si : SignIns) (st : Start) (ln : LineOf)
    (hv : ∀ c, voiceSigned t started c ln = false) :
    payloadOk t (withKey a k) started ended si st ln = payloadOk t a started ended si st ln := by
  unfold payloadOk
  split
  all_goals first | rfl | (simp [hv] <;> rfl)

theorem ownKey_kind (k : Kind)
    (h : codeStarter Table.v5 k (Table.v5.entry k).startedBy = .ownKey) : k = .key := by
  cases k <;> first | rfl | (exfalso; revert h; decide)

theorem starterOk_withKey (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent)
    (e : List Id) (n : Stamp) (si : SignIns) (st : Start) (o : List Id) (r : List (Id × Nat))
    (ln : LineOf) (hnk : st.kind ≠ .key) :
    starterOk Table.v5 (withKey a k) s sn e n si st o r ln = starterOk Table.v5 a s sn e n si st o r ln := by
  unfold starterOk
  dsimp only
  split
  all_goals first | rfl | (exfalso; rename_i h; exact hnk (ownKey_kind _ h))

theorem startBacked_withKey (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent)
    (e : List Id) (n : Stamp) (si : SignIns) (st : Start) (o : List Id) (r : List (Id × Nat))
    (ln : LineOf) (hnk : st.kind ≠ .key) :
    startBacked Table.v5 (withKey a k) s sn e n si st o r ln =
      startBacked Table.v5 a s sn e n si st o r ln := by
  have h1 := payloadOk_withKey Table.v5 a k s e si st ln (fun c => voiceSigned_v5 s c ln)
  have h2 := starterOk_withKey a k s sn e n si st o r ln hnk
  rw [Bool.eq_iff_iff, startBacked_iff, startBacked_iff, h1, h2]
  exact Iff.rfl

theorem Backed_withKey (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent) (e : List Id)
    (n : Stamp) (si : SignIns) (o : List Id) (r : List (Id × Nat)) (ln : LineOf)
    (hm : mustSign Table.v5 a s ln = false) (hk : onKeys a s = false)
    (hnk : ∀ st ∈ a.starts, st.kind ≠ .key) :
    Backed (withKey a k) s sn e n si Table.v5 o r ln = Backed a s sn e n si Table.v5 o r ln := by
  rw [Bool.eq_iff_iff, Backed_iff, Backed_iff]
  refine and_congr Iff.rfl (and_congr Iff.rfl (and_congr Iff.rfl (and_congr Iff.rfl ?_)))
  refine and_congr ?_ (and_congr ?_ (and_congr Iff.rfl (and_congr Iff.rfl (and_congr ?_ Iff.rfl))))
  · have : mustSign Table.v5 (withKey a k) s ln = false := hm
    rw [this, hm]; simp
  · have : onKeys (withKey a k) s = false := hk
    rw [this, hk]; simp
  · exact forall_congr' fun st => forall_congr' fun hst => by
      rw [startBacked_withKey a k s sn e n si st o r ln (hnk st hst)]

/-- At a reached line, `mustSign` is false where the statement's hypothesis
says the act is not on the fixed path of a line that signs. -/
theorem mustSign_false {s : State} {a : Act}
    (hl : s.line = .base ∨ ∃ n, s.line = .lane n)
    (hno : ¬ (a.place = .fixed ∧ (signaturesAreOnAt s = true ∨
        (unmade s.started s.line = true ∧ ∃ os ∈ statesOf a, os.signatures = true)))) :
    mustSign Table.v5 a s.started s.line = false := by
  cases hm' : mustSign Table.v5 a s.started s.line with
  | false => rfl
  | true => ?_
  exfalso
  apply hno
  unfold mustSign at hm'
  simp only [Bool.and_eq_true, beq_iff_eq] at hm'
  obtain ⟨⟨-, hp⟩, hrest⟩ := hm'
  refine ⟨hp, ?_⟩
  by_cases hu : unmade s.started s.line = true
  · right
    refine ⟨hu, ?_⟩
    rw [if_pos hu] at hrest
    obtain ⟨os, hos, hsig⟩ := List.any_eq_true.1 hrest
    exact ⟨os, hos, hsig⟩
  · left
    rw [if_neg hu] at hrest
    unfold signaturesAreOnAt
    simp only [Bool.or_eq_true, beq_iff_eq] at hrest ⊢
    rcases hrest with hb | ho
    · left
      rcases hl with hl | ⟨n, hl⟩
      · exact hl
      · rw [hl] at hb; simp [isBase] at hb
    · exact Or.inr ho

/-- A placed act that starts a key is in a person's record, so is on keys. -/
theorem no_key_start {a : Act} {started : List Item}
    (hpl : placed Table.v5 a started = true) (hk : onKeys a started = false) :
    ∀ st ∈ a.starts, st.kind ≠ .key := by
  intro st hst hkey
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hpl
  have h := (hpl.1 st hst).2
  have hs : (Table.v5.entry Kind.key).sits = .person := rfl
  simp only [hkey, hs] at h
  simp only [bne_iff_ne, ne_eq, not_true_eq_false, Bool.false_or, beq_iff_eq] at h
  obtain ⟨p, hp⟩ : ∃ p, a.place = .person p := by
    cases hpl' : a.place <;> rw [hpl'] at h <;> simp [Place.owner?] at h
    exact ⟨_, rfl⟩
  have : onKeys a started = true := by
    unfold onKeys
    rw [hp]
    simp only [Bool.true_and, Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
    left; exact ⟨st, hst, hkey⟩
  rw [this] at hk; exact Bool.noConfusion hk

/- Taken out after neon (run 5, stage 4): the statement's words changed (her
first key added to the acts claimed unsigned); not closed in `F_Identity_Proofs3.lean`.
/-- Law 32. -/
theorem anActOnAPartOrThePolicyIsUnsigned : Machine.Laws.anActOnAPartOrThePolicyIsUnsigned := by
  intro b l a k hn hno hk
  have hms := mustSign_false (line_cases hn) hno
  have hms' : mustSign Table.v5 (Table.v5.idsOf a) l.state.started l.state.line = false := by
    rw [mustSign_idsOf]; exact hms
  have hk' : onKeys (Table.v5.idsOf a) l.state.started = false := by rw [onKeys_idsOf]; exact hk
  have hB : backedOk Table.v5 b l.state (withKey a k) = backedOk Table.v5 b l.state a := by
    unfold backedOk
    rw [idsOf_withKey]
    have : siOf Table.v5 b l.state (withKey a k) = siOf Table.v5 b l.state a := rfl
    rw [this]
    by_cases hpl : placed Table.v5 (Table.v5.idsOf a) l.state.started = true
    · exact Backed_withKey _ _ _ _ _ _ _ _ _ _ hms' hk' (no_key_start hpl hk')
    · have hpl' : placed Table.v5 (Table.v5.idsOf a) l.state.started = false := by simpa using hpl
      have e1 : Backed (Table.v5.idsOf a) l.state.started l.state.sent l.state.ended
          (nowOf Table.v5 l.state a) (siOf Table.v5 b l.state a) Table.v5
          (outsideOf Table.v5 b l.state a) (rootsOf Table.v5 b l.state a) l.state.line = false := by
        unfold Backed; rw [hpl']; rfl
      have e2 : Backed (withKey (Table.v5.idsOf a) k) l.state.started l.state.sent l.state.ended
          (nowOf Table.v5 l.state a) (siOf Table.v5 b l.state a) Table.v5
          (outsideOf Table.v5 b l.state a) (rootsOf Table.v5 b l.state a) l.state.line = false := by
        unfold Backed
        have : placed Table.v5 (withKey (Table.v5.idsOf a) k) l.state.started = false := hpl'
        rw [this]; rfl
      rw [e1]; exact e2
  show judge Table.v5 b l.state (withKey a k) = _
  rw [judge_eq, judge_eq, hB]
  rfl
-/

/-! ## Halves of the three the stuck tier handed to F's prover

`anOwnerCountsOnce` and `noRightReachesThePolicyOrAPersonsRecord` are each a
conjunction whose second half is a congruence of the judge under dropping
some of `a.standsOn` (not closed; see the report). Their first halves are
proved here, as lemmas of their own, not as the statements. -/

theorem anOwnerCountsOnce_firstHalf :
    ∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
      (∀ o, o ∈ S ↔ o ∈ S') →
      (Family.weighted ws T).wins S = (Family.weighted ws T).wins S' := by
  intro ws T S S' h
  have e : ws.filter (fun w => S.contains w.1) = ws.filter (fun w => S'.contains w.1) :=
    List.filter_congr (fun w _ => by
      rw [Bool.eq_iff_iff]; simpa [List.contains_iff_mem] using h w.1)
  simp only [Family.weighted, weightOf, e]
  rfl

theorem noRightReachesThePolicyOrAPersonsRecord_firstHalf :
    ∀ (it : Item) (pl : Place), (rightOn it pl).isSome = true → ∃ n, pl = .part n := by
  intro it pl h
  cases pl with
  | part n => exact ⟨n, rfl⟩
  | _ => simp [rightOn] at h

/-! ## The deploy's outcome (law 23, sixth pass): false on the frozen core

The breaker's history (`proofs/.lake/scratch/F_Identity/break5-thm.lean`, one
kernel evaluation of 0.5 s and 519 MB): after the base's first acts (way 7
among them), person 1 makes lane 5, writes a row there and lends write on
part 5 to stored reaction 3; the reaction's row, caused by hers and sent with
`deploy := true`, is taken at lane 5, which is not the base. `Backed`'s
sign-in test lets a stored reaction through before it reads
`a.sender.deploy`. -/

section DeployFalse

open Machine.ReachedExamples Machine.LawsPairs.F5

def wr : Act := { wr5 (pers 1) 20 S5 with stamp := { base := 4 } }
def c20 : ActId := .picked (.person 1) 5 20
def lendId : Id := ⟨.picked (.person 1) 5 21, 0⟩

def lendRx : Act :=
  { id := .picked (.person 1) 5 21, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := lendId, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

def rxRow : Act :=
  let i : ActId := .caused (.reaction 3) c20
  { id := i, sender := { who := .reaction 3, deploy := true }, place := .part 5,
    stamp := { base := 4 }, cause := some ⟨c20, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some lendId }],
    standsOn := [lendId] }

def hBefore : List Arrival := made5 ++ [.lane 5 wr, .lane 5 lendRx]

def W : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hBefore
def L : Line := (W.lanes.line 5).getD ⟨{}, []⟩

theorem reachedL : ReachedLane Table.v5 W.base.2 L :=
  ⟨W, 5, ⟨[5], hBefore, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

/-- Law 23, sixth pass. False of the frozen core (D1's lock is read after a
stored reaction passes the sign-in test); reached by the history above. -/
theorem theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false :
    ¬ theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay := by
  intro h
  have h1 := (h W.base.2 L rxRow
    (Or.inr ⟨reachedL, by decide +kernel⟩) (by decide +kernel) rfl).1
  exact absurd h1 (by decide +kernel)

end DeployFalse

end Machine.Proofs.Ed4.F_Identity
