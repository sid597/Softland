import Machine.Proofs.Laws.ADOwners

/-!
# Section A: a verdict reads only the persons it names (law 3)

`aVerdictReadsOnlyThePersonsItNames`. The verdict of `Table.v3` reads the
policy through `judgeWith`: its sign-in ways, longest chain of lends, cap,
global rules and `lanesByRight` as they are, and of the persons only the
sender's keys (`signed`), the sign-in standing and keys of each owner an act
adds, and the rights to make lanes of each seat of an owner state it says.
An act on a part starts nothing that reads a person.
-/

namespace Machine.Proofs.Laws.AD
open Machine

theorem payloadOk_congr {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si si' : SignIns} {st : Start} (h : st.kind = .voice → signed a si = signed a si') :
    payloadOk t a started ended si st = payloadOk t a started ended si' st := by
  by_cases hk : st.kind = .voice
  · unfold payloadOk
    rw [h hk]
  · unfold payloadOk
    cases hk' : st.kind <;> cases hpl : st.payload with
    | body b => cases b <;> first | rfl | exact absurd hk' hk
    | names c u => first | rfl | exact absurd hk' hk

theorem startBacked_congr {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si si' : SignIns} {st : Start} (hml : si.maxLends = si'.maxLends)
    (h : st.kind = .voice ∨ (t.entry st.kind).startedBy = .ownKey → signed a si = signed a si') :
    startBacked t a started ended now si st = startBacked t a started ended now si' st := by
  have hp := payloadOk_congr (t := t) (started := started) (ended := ended) (st := st)
    (fun hk => h (.inl hk))
  dsimp only [startBacked]
  rw [hp]
  cases hsb : (t.entry st.kind).startedBy
  all_goals first | rfl | (rw [hml]; done) | (rw [h (.inr hsb)]; done) | (rw [hml, h (.inr hsb)])

theorem backed_congr {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si si' : SignIns} {t : Table} (hw : si.ways = si'.ways) (hml : si.maxLends = si'.maxLends)
    (hs : placed t a started = true →
      (mustSign t a started = true → signed a si = signed a si') ∧
      ∀ st ∈ a.starts, st.kind = .voice ∨ (t.entry st.kind).startedBy = .ownKey →
        signed a si = signed a si') :
    Backed a started ended now si t = Backed a started ended now si' t := by
  unfold Backed
  cases hp : placed t a started
  · simp
  · obtain ⟨h1, h2⟩ := hs hp
    rw [hw]
    have e3 : (!mustSign t a started || signed a si) = (!mustSign t a started || signed a si') := by
      cases hm : mustSign t a started
      · rfl
      · simp [h1 hm]
    have e4 : a.starts.all (startBacked t a started ended now si) =
        a.starts.all (startBacked t a started ended now si') := by
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      exact forall₂_congr fun st hst => by rw [startBacked_congr hml (h2 st hst)]
    rw [e3, e4]

theorem refuser_congr {a : Act} {v : View} {o : Open} {pol pol' : Policy} {level : Nat}
    {c : Code} (hcap : pol.cap = pol'.cap) (hg : pol.globalRules = pol'.globalRules)
    (hA : addsOwners c a o pol = addsOwners c a o pol')
    (hM : a.starts.any (fun st => st.kind == .lane) = true → mayMake pol a = mayMake pol' a) :
    refuser a v o pol level c = refuser a v o pol' level c := by
  have hl : limHit a v pol = limHit a v pol' := by simp [limHit, hcap]
  have hr : ruled a v pol c = ruled a v pol' c := by simp [ruled, hg]
  have hm : (o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a) =
      (o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol' a) := by
    cases hla : a.starts.any (fun st => st.kind == .lane)
    · simp
    · rw [hM hla]
  rw [refuser_eq, refuser_eq, hA, hl, hr, hm]

theorem contains_of_filter {l l' : List (Nat × Nat)} {p : Nat}
    (h : l.filter (fun k => k.1 == p) = l'.filter (fun k => k.1 == p)) (k : Nat) :
    l.contains (p, k) = l'.contains (p, k) := by
  have e : ∀ m : List (Nat × Nat), m.contains (p, k) = (m.filter (fun k => k.1 == p)).contains (p, k) := by
    intro m
    rw [Bool.eq_iff_iff]
    simp
  rw [e l, e l', h]

theorem any_of_filter {l l' : List (Nat × Nat)} {p : Nat}
    (h : l.filter (fun k => k.1 == p) = l'.filter (fun k => k.1 == p)) :
    l.any (fun k => k.1 == p) = l'.any (fun k => k.1 == p) := by
  have e : ∀ m : List (Nat × Nat), m.any (fun k => k.1 == p) = !(m.filter (fun k => k.1 == p)).isEmpty := by
    intro m
    rw [Bool.eq_iff_iff]
    simp [List.isEmpty_iff, List.filter_eq_nil_iff]
  rw [e l, e l', h]

theorem makers_of_filter {l l' : List (Party × Nat)} {p : Nat}
    (h : l.filter (fun m => m.2 == p) = l'.filter (fun m => m.2 == p)) (w : Party) :
    l.contains (w, p) = l'.contains (w, p) := by
  have e : ∀ m : List (Party × Nat), m.contains (w, p) =
      (m.filter (fun m => m.2 == p)).contains (w, p) := by
    intro m
    rw [Bool.eq_iff_iff]
    simp
  rw [e l, e l', h]

theorem sits_part (k : Kind) (h : (Table.v3.entry k).sits = .part) :
    k ≠ .voice ∧ (Table.v3.entry k).startedBy ≠ .ownKey ∧ k ≠ .ownership ∧ k ≠ .lane := by
  revert h; cases k <;> decide

theorem admits_part {s : Sits} {n : Nat} (h : s.admits (.part n) = true) :
    s = .part ∨ s = .anywhere := by
  cases s <;> simp_all [Sits.admits]

/-- On a part, every start sits on a part. -/
theorem part_starts {a : Act} {started : List Item} {n : Nat} (hpl : a.place = .part n)
    (hp : placed Table.v3 a started = true) :
    ∀ st ∈ a.starts, st.kind ≠ .voice ∧ (Table.v3.entry st.kind).startedBy ≠ .ownKey ∧
      st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
  intro st hst
  have h := ((placed_parts hp).1 st hst).1
  rw [hpl] at h
  rcases admits_part h with h | h
  · exact sits_part _ h
  · exact absurd h (entry_somewhere v3_mem _)

theorem mem_persons_sender {a : Act} {p : Nat} (h : a.sender.who = .person p) : p ∈ a.persons := by
  simp [Act.persons, h]

theorem mem_persons_owner {a : Act} {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownership)
    {p : Nat} (h : st.holder = .person p) : p ∈ a.persons := by
  unfold Act.persons
  refine List.mem_append_left _ (List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, ?_⟩))
  simp [hk, h]

theorem mem_persons_seat {a : Act} {os : OwnerState} (hos : os ∈ statesOf a) {x : Seat}
    (hx : x ∈ os.seats) : x.person ∈ a.persons := by
  unfold Act.persons
  exact List.mem_append_right _ (List.mem_flatMap.2 ⟨os, hos, List.mem_map.2 ⟨x, hx, rfl⟩⟩)

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-- Law 3. -/
theorem aVerdictReadsOnlyThePersonsItNames :
    Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro base base' s a h
  rw [judge_v3, judge_v3]
  generalize policyFor base s a = pol at h ⊢
  generalize policyFor base' s a = pol' at h ⊢
  obtain ⟨hw, hml, hcap, hg, hlb, hps⟩ := h
  -- the sender's keys, where the act names her
  have hsig : (∀ p, a.sender.who = .person p →
      p ∈ (if a.place.isPart then [] else a.persons)) →
      signed a pol.toSignIns = signed a pol'.toSignIns := by
    intro hin
    unfold signed
    cases hwho : a.sender.who with
    | person p =>
      cases hkey : a.sender.key with
      | none => rfl
      | some k => exact contains_of_filter (hps p (hin p hwho)).2.1 k
    | _ => rfl
  by_cases hpart : a.place.isPart = true
  · -- an act on a part reads no person
    obtain ⟨n, hn⟩ : ∃ n, a.place = .part n := by
      cases hq : a.place with
      | part n => exact ⟨n, rfl⟩
      | _ => rw [hq] at hpart; cases hpart
    have hB : Backed a s.started s.ended (judgingPoint Table.v3 s a) pol.toSignIns Table.v3 =
        Backed a s.started s.ended (judgingPoint Table.v3 s a) pol'.toSignIns Table.v3 := by
      refine backed_congr hw hml fun hp => ⟨fun hm => ?_, fun st hst hk => ?_⟩
      · simp [mustSign, hn] at hm
      · obtain ⟨h1, h2, -⟩ := part_starts hn hp st hst
        rcases hk with hk | hk
        · exact absurd hk h1
        · exact absurd hk h2
    unfold judgeWith
    rw [hB]
    split
    · rfl
    · split
      · rfl
      · rename_i _ hb
        have hp := backed_placed (by simpa using hb)
        have hns := part_starts hn hp
        have hA : ∀ q : Policy, addsOwners Table.v3.code a (openFor Table.v3 s) q = true := by
          intro q
          unfold addsOwners
          rw [List.all_eq_true]
          intro st hst
          simp [(hns st hst).2.2.1]
        rw [refuser_congr hcap hg (by rw [hA pol, hA pol']) fun hl => ?_]
        exfalso
        obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hl
        exact (hns st hst).2.2.2 (by simpa using hk)
  · -- any other act reads the persons it names
    have hin : ∀ p, p ∈ a.persons → p ∈ (if a.place.isPart then [] else a.persons) := by
      intro p hp; simp [hpart, hp]
    have hsig' := hsig fun p hp => hin p (mem_persons_sender hp)
    have hB : Backed a s.started s.ended (judgingPoint Table.v3 s a) pol.toSignIns Table.v3 =
        Backed a s.started s.ended (judgingPoint Table.v3 s a) pol'.toSignIns Table.v3 :=
      backed_congr hw hml fun _ => ⟨fun _ => hsig', fun _ _ _ => hsig'⟩
    have hA : addsOwners Table.v3.code a (openFor Table.v3 s) pol =
        addsOwners Table.v3.code a (openFor Table.v3 s) pol' := by
      unfold addsOwners
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun st hst => ?_
      by_cases hk : st.kind = .ownership
      · cases hh : st.holder with
        | person p =>
          obtain ⟨h1, h2, -⟩ := hps p (hin p (mem_persons_owner hst hk hh))
          simp only [hk, hh, h1, any_of_filter h2]
        | _ => simp [hk, hh]
      · simp [hk]
    have hM : mayMake pol a = mayMake pol' a := by
      unfold mayMake
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun os hos => ?_
      rw [List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun x hx => ?_
      obtain ⟨h1, -, h3⟩ := hps x.person (hin _ (mem_persons_seat hos hx))
      rw [makers_of_filter h3, makers_of_filter h3, h1, hlb]
    unfold judgeWith
    rw [hB, refuser_congr hcap hg hA fun _ => hM]

end Machine.Proofs.Laws
