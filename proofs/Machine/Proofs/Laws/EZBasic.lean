import Machine.Laws
import Machine.Proofs.ThirdPass
import Machine.Proofs.Grounding
import Machine.Proofs.Floor
import Machine.Proofs.Mend

/-!
# Lemmas for the proofs of sections E to J of `Machine/Laws.lean`

What a start or an end that `Backed` passes holds, said once, for the proofs
in the files `EZ*.lean`. No statement is proved here.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- A give that `Backed` passes: its source is a right that the act stands on,
that its sender holds, and that carries the right to give. -/
theorem give_src {t : Table} {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .give)
    (h : startBacked t a started ended now si st = true) :
    ∃ it q, st.src = some it.id ∧ find started it.id = some it ∧ it.id ∈ a.standsOn ∧
      it.holder = a.sender.who ∧ rightOn it a.place = some q ∧ q.give = true ∧
      st.holder.isPerson = true := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  split at h5
  · rename_i p r it q _ hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      simp only [Bool.and_eq_true] at h5
      obtain ⟨⟨⟨⟨-, g2⟩, -⟩, -⟩, -⟩ := h5
      exact ⟨it, q, rfl, h2, h3, h4, hq, g2, by simp [*, Party.isPerson]⟩
  · cases h5

/-- A lend that `Backed` passes: its source is a right that the act stands on
and its sender holds; what it lends is no wider; to a person, the source
carries the right to give; and the chain is within the number in force. -/
theorem lend_src {t : Table} {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .lend)
    (h : startBacked t a started ended now si st = true) :
    ∃ it r q, st.src = some it.id ∧ find started it.id = some it ∧ it.id ∈ a.standsOn ∧
      it.holder = a.sender.who ∧ st.payload = .body (.right r) ∧
      rightOn it a.place = some q ∧ r.within q = true ∧
      (st.holder.isPerson = true → q.give = true) ∧
      (∀ n, lendMax t.maxChain si.maxLends = some n → chainLength started it.id + 1 ≤ n) := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  split at h5
  · rename_i r it q hp hsi hq
    cases hs : st.src with
    | none => simp [hs] at hsi
    | some i =>
      simp only [hs, Option.bind_some] at hsi
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      simp only [hs, Option.bind_some, hsi] at hq
      simp only [Bool.and_eq_true] at h5
      obtain ⟨⟨g1, g2⟩, g3⟩ := h5
      refine ⟨it, r, q, rfl, h2, h3, h4, hp, hq, g1, ?_, ?_⟩
      · intro hper
        cases hh : st.holder with
        | person p =>
          rw [hh] at g2
          simp only [Bool.and_eq_true] at g2
          exact g2.1
        | _ => rw [hh] at hper; cases hper
      · intro n hn
        rw [hn] at g3
        simpa using g3
  · cases h5

/-- What a start that the table gives to one owner asks: a live ownership of
her own that the act stands on. -/
theorem ownsLive_of_ownsNow {s : State} {a : Act}
    (hst : ∀ i ∈ a.standsOn, stands s.started s.ended i = true)
    (h : ownsNow a s.started = true) : ownsLive s a := by
  obtain ⟨o, hm, hk⟩ := List.any_eq_true.1 h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := mem_stood.1 hm
  have hid := find_id hf
  subst hid
  exact ⟨o, find_mem hf, by simpa using hk, hh, hi, hst _ hi⟩

/-- An item in no slot stands exactly when its chain is live, and then it is
not ended. -/
theorem not_ended_of_stands {s : State} {i : Id} {it : Item} (hf : find s.started i = some it)
    (hs : it.slot = none) (h : stands s.started s.ended i = true) : i ∉ s.ended := by
  rw [stands_eq_chainLive hf hs] at h
  obtain ⟨-, -, h2, -⟩ := chainLive_succ.1 h
  exact h2

/-- A row that `Backed` passes: its source is a right that the act stands on,
that its sender holds, and that carries write on the act's place. -/
theorem write_src {t : Table} {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .write)
    (h : startBacked t a started ended now si st = true) :
    ∃ it q, st.src = some it.id ∧ find started it.id = some it ∧ it.id ∈ a.standsOn ∧
      it.holder = a.sender.who ∧ rightOn it a.place = some q ∧ q.write = true := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨-, h5⟩ := h
  cases hs : st.src with
  | none => simp [hs] at h5
  | some i =>
    cases hsi : (stood a started).find? (fun x => x.id == i) with
    | none => simp [hs, hsi] at h5
    | some it =>
      obtain ⟨h1, h2, h3, h4⟩ := srcItem_spec hsi
      subst h1
      cases hq : rightOn it a.place with
      | none => simp [hs, hsi, hq] at h5
      | some q => exact ⟨it, q, rfl, h2, h3, h4, hq, by simpa [hs, hsi, hq] using h5⟩

/-- A start that the table gives to one owner. -/
theorem oneOwner_start {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .oneOwner)
    (h : startBacked t a started ended now si st = true) : ownsNow a started = true := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  exact h.2

/-- A start that only an owner act makes. -/
theorem ownerAct_start {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start} (e1 : (t.entry st.kind).startedBy = .ownerAct)
    (h : startBacked t a started ended now si st = true) :
    ∃ os seat, startsState a = some os ∧ seat ∈ os.seats ∧ seat.id = st.id ∧
      st.holder = .person seat.person := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨os, hos, h2⟩ := (Option.any_eq_true _ _).1 h.2
  obtain ⟨seat, hseat, h3⟩ := List.any_eq_true.1 h2
  simp only [Bool.and_eq_true, beq_iff_eq] at h3
  exact ⟨os, seat, hos, hseat, h3.1, h3.2⟩

/-- What a well-made state holds that the proofs here use: its ids differ, and
each item has the shape its kind lasts by. -/
theorem wellMade_parts {s : State} (h : s.wellMade = true) :
    (s.started.map (·.id)).Nodup ∧ s.sound = true ∧ ∀ it ∈ s.started, it.shaped = true := by
  simp only [State.wellMade, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨hs, hsh⟩, -⟩, -⟩, -⟩ := h
  exact ⟨(sound_parts hs).1, hs, List.all_eq_true.1 hsh⟩

/-- An item whose kind lasts once sits in no slot and hangs on nothing. -/
theorem shaped_once {it : Item} (h : it.shaped = true)
    (e : (Table.v3.entry it.kind).lasts = .once) : it.slot = none ∧ it.hangs = false := by
  simp only [Item.shaped, e, Bool.and_eq_true, Bool.not_eq_true', Option.isNone_iff_eq_none] at h
  exact ⟨h.2, h.1⟩

/-- An ownership that stands in a well-made state is not ended. -/
theorem ownership_not_ended {s : State} (hw : s.wellMade = true) {o : Item} (ho : o ∈ s.started)
    (hk : o.kind = .ownership) (h : stands s.started s.ended o.id = true) : o.id ∉ s.ended := by
  obtain ⟨hd, -, hsh⟩ := wellMade_parts hw
  have hf := find_of_mem hd ho
  have e : (Table.v3.entry o.kind).lasts = .once := by rw [hk]; rfl
  exact not_ended_of_stands hf (shaped_once (hsh o ho) e).1 h

end Machine.Proofs.Laws
