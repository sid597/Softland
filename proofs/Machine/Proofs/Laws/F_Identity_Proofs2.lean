import Machine.Laws.F_Identity
import Machine.Proofs.Mend

/-!
# F. Identity (`Machine/Laws/F_Identity.lean`), the statements that hold

Proofs against the frozen core d7a609cc. The statements that are false on the
core are proved false in `F_Identity_Proofs.lean`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity
open Machine Machine.Proofs

theorem signed_spec {a : Act} {si : SignIns} (h : signed a si = true) :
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

theorem signInsFor_v3 (base : BaseRecord) (s : State) (a : Act) :
    signInsFor Table.v3 base s a = (policyFor base s a).toSignIns := rfl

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

theorem mustSign_of_on {s : State} {a : Act} (hp : a.place = .fixed) (hsys : a.sender.who ≠ .system)
    (hon : signaturesOn Table.v3 s = true ∨
      (unmade s.started = true ∧ ∃ os ∈ statesOf a, os.signatures = true)) :
    mustSign Table.v3 a s.started = true := by
  have hsf : Table.v3.signFixed = true := rfl
  have hla : Table.v3.lanesAreMade = true := rfl
  unfold mustSign
  rcases hon with hon | ⟨hu, os, hos, hsig⟩
  · by_cases hu : unmade s.started = true
    · exfalso
      unfold signaturesOn inBase at hon
      simp [hu, ownerState_none_of_unmade hu, hla] at hon
    · have hu' : unmade s.started = false := by simpa using hu
      unfold signaturesOn inBase at hon
      simp only [hu', hla, Bool.not_false, Bool.and_true, Bool.true_and] at hon
      simp [hsf, hp, hsys, hu', hon]
  · have : (statesOf a).any (·.signatures) = true := List.any_eq_true.2 ⟨os, hos, hsig⟩
    simp [hsf, hp, hsys, hu, this]

theorem judgingPoint_v3 (s : State) (a : Act) :
    judgingPoint Table.v3 s a = a.stamp.later (reachedOf s a.place) := by
  simp [judgingPoint, show Table.v3.blindAtOwnStamp = false from rfl]

/-- Laws 32, 58. -/
theorem aRevokedKeyStopsWorkingWithinTheDoorsLag :
    Machine.Laws.aRevokedKeyStopsWorkingWithinTheDoorsLag := by
  intro base s a p k n d hrev h1 h2 hw hk hp hon hj
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsys : a.sender.who ≠ .system := by rw [hw]; simp
  have hs := (backed_all hb).2.2.1 (mustSign_of_on hp hsys (.inl hon))
  obtain ⟨p', k', h1', h2', h3'⟩ := signed_spec hs
  rw [hw] at h1'; cases h1'
  rw [hk] at h2'; cases h2'
  have hjp : a.stamp.base ≤ (judgingPoint Table.v3 s a).base := by
    rw [judgingPoint_v3]; exact Nat.le_max_left _ _
  rw [signInsFor_v3] at h3'
  exact hrev _ (by omega) h3'

/-! ### Which key signs -/

def withKey (a : Act) (k : Option Nat) : Act := { a with sender := { a.sender with key := k } }

theorem judge_eq (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    judge t base s a =
      if !(liveWith t.staleInLive a s.started s.ended (outsideOf t base s a)) ||
          hiddenBad t s a then .refused .live
      else if !Backed a s.started s.sent s.ended (judgingPoint t s a) (signInsFor t base s a) t
          (outsideOf t base s a) then
        .refused (if placed t a s.started then .backed else .code)
      else
        match refuser a (viewOf t s a (base.at (judgingPoint t s a).base).agents) (openFor t s)
          (base.at (judgingPoint t s a).base)
          (levelAt t s (judgingPoint t s a) a) t.code with
        | some w => .refused w
        | none => .taken := by
  unfold judge outsideOf hiddenBad signInsFor
  rfl

theorem startBacked_sig (a : Act) (k : Option Nat) (s : List Item) (sn : List Sent) (e : List Id)
    (n : Stamp) (si : SignIns) (st : Start) (o : List Id)
    (h : signed (withKey a k) si = signed a si) :
    startBacked Table.v3 (withKey a k) s sn e n si st o = startBacked Table.v3 a s sn e n si st o := by
  unfold startBacked payloadOk
  simp only [h]
  rfl

theorem judge_key_sig {base : BaseRecord} {s : State} {a : Act} {k : Option Nat}
    (h : signed (withKey a k) (signInsFor Table.v3 base s a) =
      signed a (signInsFor Table.v3 base s a)) :
    judge Table.v3 base s (withKey a k) = judge Table.v3 base s a := by
  have hB : Backed (withKey a k) s.started s.sent s.ended (judgingPoint Table.v3 s (withKey a k))
      (signInsFor Table.v3 base s (withKey a k)) Table.v3 (outsideOf Table.v3 base s (withKey a k)) =
      Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
        Table.v3 (outsideOf Table.v3 base s a) := by
    show Backed (withKey a k) s.started s.sent s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) Table.v3 (outsideOf Table.v3 base s a) = _
    unfold Backed
    rw [h]
    simp only [startBacked_sig a k _ _ _ _ _ _ _ h]
    rfl
  rw [judge_eq, judge_eq, hB]
  rfl

/-- Law 33. -/
theorem severalKeysAreOneVoice : Machine.Laws.severalKeysAreOneVoice := by
  intro base s a p k k' hw hk hk'
  have h := @judge_key_sig base s (withKey a (some k)) (some k') (by
    have e1 : signInsFor Table.v3 base s (withKey a (some k)) = (policyFor base s a).toSignIns := rfl
    rw [e1]
    simp only [signed, withKey, hw]
    rw [List.contains_iff_mem.2 hk, List.contains_iff_mem.2 hk'])
  exact h.symm

/-- Laws 5, 30, 32, 56, 60: the second part. -/
theorem prefix_ite {α : Type} (c : Bool) (l m : List α) : l <+: (if c = true then l ++ m else l) := by
  cases c <;> simp

theorem baseStep_prefix (t : Table) (x : Line × BaseRecord) (a : Act) :
    x.2 <+: (baseStep t x a).2 := by
  unfold baseStep
  dsimp only
  exact prefix_ite _ _ _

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

theorem policyOf_agents (s : State) (n p : Nat) :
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


/-- Laws 5, 30, 32, 56, 60: the second part. -/
theorem runBase_prefix (s : State) (h : List Act) (a : Act) :
    (runBase Table.v3 s h).2 <+: (runBase Table.v3 s (h ++ [a])).2 := by
  unfold runBase
  rw [List.foldl_append, List.foldl_cons, List.foldl_nil]
  exact baseStep_prefix _ _ _

/-- Law 56. -/
theorem onlyAPersonAddsAKeyForHerself : Machine.Laws.onlyAPersonAddsAKeyForHerself := by
  intro base s a hj st hst hk
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsb := (backed_parts hb).2.1 st hst
  have hpl := ((placed_parts (backed_placed hb)).1 st hst).2
  have e1 : (Table.v3.entry st.kind).sits = .person := by rw [hk]; rfl
  have hp := hpl e1
  have e2 : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .ownKey := by
    rw [hk]; rfl
  simp only [startBacked, e2, Bool.and_eq_true] at hsb
  have h := hsb.2
  cases hh : st.holder with
  | person p =>
    rw [hh] at h hp
    simp only [Party.isPerson, ite_true] at hp
    simp only [Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true, Bool.not_eq_true',
      List.any_eq_false] at h
    refine ⟨p, rfl, h.1, ?_, ?_⟩
    · cases hq : a.place <;> rw [hq] at hp <;> simp [Place.owner?] at hp
      rw [hp]
    · rcases h.2 with (hs | hn) | ⟨hn2, hl⟩
      · obtain ⟨p', k, h1, h2, h3⟩ := signed_spec hs
        rw [h.1] at h1
        cases h1
        exact .inl ⟨k, h2, h3⟩
      · refine .inr (.inl ?_)
        rintro ⟨it, hit, hkk, hh'⟩
        exact hn it hit ⟨⟨hkk, hh'⟩, .inl rfl⟩
      · refine .inr (.inr ⟨?_, hl⟩)
        rintro ⟨it, hit, hkk, hh', he⟩
        exact hn2 it hit ⟨⟨hkk, hh'⟩, by simpa using he⟩
  | _ => rw [hh] at h; simp at h


/-! ### Law 60 -/

theorem sound_nodup {s : State} (h : s.sound = true) : (s.started.map (·.id)).Nodup := by
  simp only [State.sound, Bool.and_eq_true] at h
  exact distinct_iff.1 h.1.1

theorem owner_person {pl : Place} {w : Party} {p : Nat} (h : pl.owner? = some w)
    (hw : w = .person p) : pl = .person p := by
  subst hw
  cases pl <;> simp [Place.owner?] at h ⊢ <;> exact h

/-- Law 60 (Q5), of a sound state. -/
theorem onlyAPersonSaysWhoseAgentIsHers : Machine.Laws.onlyAPersonSaysWhoseAgentIsHers := by
  intro base s a hs hj
  obtain ⟨-, hb, -⟩ := judge_taken hj
  refine ⟨fun st hst hk => ?_, fun it hit hid hk => ?_⟩
  · have hsb := (backed_parts hb).2.1 st hst
    have e2 : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .ownRecord := by
      rw [hk]; rfl
    simp only [startBacked, e2, Bool.and_eq_true] at hsb
    have hpo := hsb.1.2
    have hown := hsb.2
    simp only [beq_iff_eq] at hown
    have hh : ∃ n, st.holder = .agent n := by
      unfold payloadOk at hpo
      cases hpay : st.payload with
      | names c u => simp [hk, hpay] at hpo
      | body b =>
        cases b <;> simp [hk, hpay] at hpo
        cases hh : st.holder <;> simp [hh] at hpo
        exact ⟨_, rfl⟩
    obtain ⟨n, hn⟩ := hh
    cases hq : a.place with
    | person q =>
      rw [hq] at hown
      simp only [Place.owner?, Option.some.injEq] at hown
      exact ⟨q, n, hown.symm, rfl, hn⟩
    | _ => rw [hq] at hown; simp [Place.owner?] at hown
  · have hit' := find_of_mem (sound_nodup hs) hit
    have heb := (backed_parts hb).2.2 it.id hid
    have hc : codeEnders Table.v3 it a.sender.who = [.recordOwner] := by
      unfold codeEnders; rw [hk]; rfl
    simp only [endBacked, hit', hc, List.any_cons, List.any_nil, Bool.or_false,
      Bool.and_eq_true, beq_iff_eq] at heb
    cases hq : a.place with
    | person q =>
      rw [hq] at heb
      simp only [Place.owner?, Option.some.injEq] at heb
      exact ⟨q, heb.2, heb.1.symm⟩
    | _ => rw [hq] at heb; simp [Place.owner?] at heb


/-! ### Laws 24, 60 -/

theorem give_narrowed {started : List Item} {it : Item} {r : Right}
    (h : (narrowedTo started it r).give = true) : r.give = true := by
  unfold narrowedTo at h
  split at h
  · split at h
    · simp [Right.meet] at h; exact h.1
    · exact h
  · exact h

theorem foldl_give {α : Type} (f : Right → α → Right) (hf : ∀ acc j, (f acc j).give = true → acc.give = true) :
    ∀ (l : List α) (init : Right), (l.foldl f init).give = true → init.give = true
  | [], init, h => h
  | x :: xs, init, h => hf _ _ (foldl_give f hf xs (f init x) h)

theorem rightNow_give {started : List Item} {it : Item} {pl : Place} {q : Right}
    (h : rightNow started it pl = some q) (hg : q.give = true) :
    ∃ g, rightOn it pl = some g ∧ g.give = true := by
  unfold rightNow at h
  cases hr : rightOn it pl with
  | none => simp [hr] at h
  | some r =>
    refine ⟨r, rfl, ?_⟩
    simp only [hr, Option.map_some, Option.some.injEq] at h
    rw [← h] at hg
    refine give_narrowed (foldl_give _ ?_ _ _ hg)
    intro acc j hj
    split at hj
    · split at hj
      · simp [Right.meet] at hj; exact hj.1
      · exact hj
    · exact hj

/-- Laws 24, 60 (Q5). -/
theorem aLendToAnAgentNotHersNeedsTheRightToGive :
    Machine.Laws.aLendToAnAgentNotHersNeedsTheRightToGive := by
  intro base s a st n hj hst hk hh hnot
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have hsb := (backed_parts hb).2.1 st hst
  have e2 : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .lend := by
    rw [hk]; rfl
  simp only [startBacked, e2, Bool.and_eq_true] at hsb
  have h5 := hsb.2
  split at h5
  · rename_i r it q hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      refine ⟨r, hp, it, find_mem h2, rfl, ?_⟩
      simp only [hh, Bool.and_eq_true, Bool.or_eq_true] at h5
      obtain ⟨⟨-, hg⟩, -⟩ := h5
      rcases hg with hg | hg
      · exact ⟨h3, h4, q, hq, hg⟩
      · exfalso
        cases hw : a.sender.who with
        | person p =>
          rw [hw] at hg
          exact hnot p hw (id (by simpa using hg : (n, p) ∈ (signInsFor Table.v3 base s a).agents))
        | _ => rw [hw] at hg; simp at hg
  · rename_i k it _ hp _
    exfalso
    simp only [hh, Bool.and_eq_true] at h5
    cases hw : a.sender.who with
    | person p =>
      rw [hw] at h5
      exact hnot p hw (id (by simpa using h5.2 : (n, p) ∈ (signInsFor Table.v3 base s a).agents))
    | _ => rw [hw] at h5; simp at h5
  · cases h5


/-- Laws 17, 33: the first part of `anOwnerCountsOnce`. -/
theorem anOwnerCountsOnce_first :
    ∀ (ws : List (Nat × Nat)) (T : Nat) (S S' : List Nat),
    (∀ o, o ∈ S ↔ o ∈ S') →
    (Family.weighted ws T).wins S = (Family.weighted ws T).wins S' := by
  intro ws T S S' h
  simp only [Family.weighted]
  rw [weightOf_congr (fun w _ => h w.1)]

/-- Laws 5, 30, 32, 56, 60: the second to the fifth part of
`theBasesRecordIsItsLinesPolicy` (the first is false: see
`F_Identity_Proofs.lean`). -/
theorem theBasesRecord_parts2to5 :
    (∀ (s : State) (h : List Act) (a : Act),
      (runBase Table.v3 s h).2 <+: (runBase Table.v3 s (h ++ [a])).2) ∧
    (∀ (s : State) (p k : Nat),
      (p, k) ∈ (policyOf s).keys ↔
        ∃ it ∈ s.started, it.kind = .key ∧ it.holder = .person p ∧
          it.payload = .body (.num k) ∧ it.id ∉ s.ended) ∧
    (∀ (s : State) (w : Nat),
      w ∈ (policyOf s).ways ↔
        ∃ it ∈ s.started, it.kind = .signInWay ∧ it.payload = .body (.num w) ∧
          it.id ∉ s.ended) ∧
    (∀ (s : State) (n p : Nat),
      (n, p) ∈ (policyOf s).agents ↔
        ∃ it ∈ s.started, it.kind = .agentOf ∧ it.holder = .agent n ∧
          it.place = .person p ∧ it.id ∉ s.ended) :=
  ⟨runBase_prefix, policyOf_keys, policyOf_ways, policyOf_agents⟩

end Machine.Proofs.FIdentity
