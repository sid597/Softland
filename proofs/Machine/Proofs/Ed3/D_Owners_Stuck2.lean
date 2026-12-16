import Machine.Laws.D_Owners
import Machine.Contract
import Machine.Proofs.Ed3.Reached_Proofs

/-! # D's stuck owner statements, run 4 (tier 2)

Of the four names tier 1 left, one is closed here on the frozen core
(af839ec6):

- `aVoiceIsItsOwnersOwnAct_holds`

It goes through the contract (`judge_taken_backed`, `judge_taken_live`,
`Backed_starts`, `startBacked_payloadOk`, `startBacked_shapeOk`, `shapeOk_iff`,
`liveWith_iff`, `Line.step_state`, `mem_take_started`) and two invariants of a
reached state: `everyItemHasItsShape_v5` (`Reached_Proofs.lean`) and
`statesHoldOwners_reached` (here: every owner-state item holds an owner
state). -/

namespace Machine.Proofs.Ed3.DStuck2
open Machine Machine.Laws Machine.Contract Machine.Proofs.Ed3.Reached

/-! ## Facts of the tables -/

theorem v5_voice_lasts : (Table.v5.entry .voice).lasts = .whileSource := rfl
theorem v5_voiceKeepsState : Table.v5.voiceKeepsState = true := rfl
theorem v5_madeIds : Table.v5.madeIds = true := rfl
theorem v3_lent_lasts : (Table.v3.entry .lent).lasts = .whileSource := rfl

/-! ## Lemmas the contract could take -/

/-- What `find` finds is an item of the line, with the id asked for. -/
theorem find_some {started : List Item} {i : Id} {it : Item} (h : find started i = some it) :
    it ∈ started ∧ it.id = i := by
  unfold find at h
  exact ⟨List.mem_of_find?_eq_some h, by simpa using List.find?_some h⟩

/-- A chain that is live with some fuel is live with more. -/
theorem chainLive_succ (started : List Item) (ended : List Id) :
    ∀ (n : Nat) (i : Id), chainLive started ended n i = true →
      chainLive started ended (n + 1) i = true := by
  intro n
  induction n with
  | zero => intro i h; simp [chainLive] at h
  | succ n ih =>
    intro i h
    rw [chainLive] at h ⊢
    cases hf : find started i with
    | none => rw [hf] at h; simp at h
    | some it =>
      rw [hf] at h
      simp only [Bool.and_eq_true, Bool.or_eq_true] at h ⊢
      refine ⟨h.1, ?_⟩
      rcases h.2 with h2 | h2
      · exact Or.inl h2
      · right
        cases hs : it.src with
        | none => rw [hs] at h2; simp at h2
        | some j => rw [hs] at h2; exact ih j h2

/-- A start of an owner state that `payloadOk` passes holds an owner state. -/
theorem payloadOk_ownerState {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .ownerState)
    (h : payloadOk t a started ended si st = true) : ∃ os, st.payload = .body (.owners os) := by
  cases hp : st.payload with
  | names c u => simp [payloadOk, hk, hp] at h
  | body bd => cases bd <;> simp [payloadOk, hk, hp] at h ⊢

/-- A start of a voice that `payloadOk` passes: it names a content; it is its
sender's or lent; its source is an ownership of its holder that the act stands
on, or it is lent; and where voices are kept with their owner state, it names
one. -/
theorem payloadOk_voice {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .voice)
    (h : payloadOk t a started ended si st = true) :
    ∃ c under, st.payload = .names c under ∧
      (st.holder == a.sender.who || voiceLentBy a started st) = true ∧
      (st.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st.holder &&
          (a.standsOn.contains it.id || voiceLentBy a started st)) = true ∧
      (!t.voiceKeepsState ||
        under.any (fun u => (find started u).any (fun x => x.kind == .ownerState))) = true := by
  cases hp : st.payload with
  | body bd => cases bd <;> simp [payloadOk, hk, hp] at h
  | names c u =>
    simp only [payloadOk, hk, hp, Bool.and_eq_true] at h
    exact ⟨c, u, rfl, h.1.1.1, h.1.1.2, h.1.2⟩

/-- A shaped item that is lent sits in no slot. -/
theorem slot_none_of_lent {it : Item} (h : it.shaped = true) (hk : it.kind = .lent) :
    it.slot = none := by
  unfold Item.shaped at h
  rw [hk, v3_lent_lasts] at h
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
  exact h.2

/-- A shaped ownership sits in no slot. -/
theorem slot_none_of_ownership {it : Item} (h : it.shaped = true) (hk : it.kind = .ownership) :
    it.slot = none := by
  have e1 : (Table.v3.entry .ownership).lasts ≠ .whileSource := by decide
  have e2 : (Table.v3.entry .ownership).lasts ≠ .untilReplaced := by decide
  unfold Item.shaped at h
  rw [hk] at h
  split at h
  · rename_i heq; exact absurd heq e1
  · rename_i heq; exact absurd heq e2
  · simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
    exact h.2

/-- A start of an act is, with its made id, a start of the act as the gate
reads it under `.v5`. -/
theorem mem_madeStarts {x : ActId} :
    ∀ (n : Nat) (sts : List Start) (st : Start), st ∈ sts →
      ∃ i, ({ st with id := ⟨x, i⟩ } : Start) ∈ madeStarts x n sts
  | _, [], _, h => by cases h
  | n, s :: rest, st, h => by
    rcases List.mem_cons.mp h with rfl | h
    · exact ⟨n, by simp [madeStarts]⟩
    · obtain ⟨i, hi⟩ := mem_madeStarts (x := x) (n + 1) rest st h
      exact ⟨i, by simp only [madeStarts]; exact List.mem_cons_of_mem _ hi⟩

theorem mem_idsOf_starts {a : Act} {st : Start} (h : st ∈ a.starts) :
    ∃ i, ({ st with id := ⟨a.id, i⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
  obtain ⟨i, hi⟩ := mem_madeStarts (x := a.id) 0 a.starts st h
  exact ⟨i, by simpa [Table.idsOf, v5_madeIds] using hi⟩

theorem madeStarts_len (x : ActId) :
    ∀ (n : Nat) (l : List Start), (madeStarts x n l).length = l.length
  | _, [] => rfl
  | n, _ :: rest => by simp [madeStarts, madeStarts_len x (n + 1) rest]

theorem idsOf_starts_len (a : Act) : (Table.v5.idsOf a).starts.length = a.starts.length := by
  simp [Table.idsOf, v5_madeIds, madeStarts_len]

/-- **C18** through the contract (`Backed_iff`'s seventh conjunct): a taken act
that starts a voice starts it alone and ends nothing. -/
theorem voice_alone {b : BaseRecord} {s : State} {a : Act} (hj : judge Table.v5 b s a = .taken)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .voice) :
    a.starts = [st] ∧ a.ends = [] := by
  have hC18 := (Backed_iff.mp (judge_taken_backed hj)).2.2.2.2.2.2.1
  obtain ⟨i, hi⟩ := mem_idsOf_starts hst
  have hany : (Table.v5.idsOf a).starts.any (·.kind == .voice) = true :=
    List.any_eq_true.mpr ⟨_, hi, by simp [hk]⟩
  rw [hany] at hC18
  simp only [Bool.not_true, Bool.false_or, Bool.and_eq_true, beq_iff_eq] at hC18
  obtain ⟨hlen, hends⟩ := hC18
  rw [idsOf_starts_len] at hlen
  rw [idsOf_ends] at hends
  refine ⟨?_, List.isEmpty_iff.mp hends⟩
  cases hs : a.starts with
  | nil => rw [hs] at hst; cases hst
  | cons x xs =>
    cases xs with
    | nil => rw [hs] at hst; rw [List.mem_singleton.mp hst]
    | cons y ys => rw [hs] at hlen; simp at hlen

/-! ## An invariant: every owner-state item holds an owner state -/

/-- Every item of kind owner state holds an owner state as its payload. -/
def statesHoldOwners (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownerState → ∃ os, it.payload = .body (.owners os)

theorem statesHoldOwners_deploy (d : Deploy) : statesHoldOwners d.state := by
  intro it hit hk
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
    simp_all [Item.ownership]

theorem statesHoldOwners_step (t : Table) (b : BaseRecord) (l : Line) (a : Act)
    (h : statesHoldOwners l.state) : statesHoldOwners (l.step t b a).state := by
  rcases Line.step_state t b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hts, -, -, -⟩
    · exact h it hit hk
    · have hp := startBacked_payloadOk (Backed_starts (judge_taken_backed hj) st hst)
      subst hts
      exact payloadOk_ownerState hk hp

/-- Of every table: in a reached state every owner-state item holds an owner
state. -/
theorem statesHoldOwners_reached (t : Table) : ∀ s, Reached t s → statesHoldOwners s :=
  reached_of_step (P := statesHoldOwners)
    (fun d _ => statesHoldOwners_deploy d)
    (fun it hit => by cases hit)
    (statesHoldOwners_step t)

/-- Where every owner-state item holds an owner state, a line with such an
item has an owner state. -/
theorem ownerState_of_mem {started : List Item}
    (hP : ∀ it ∈ started, it.kind = .ownerState → ∃ os, it.payload = .body (.owners os))
    {x : Item} (hx : x ∈ started) (hk : x.kind = .ownerState) :
    ∃ y os, ownerState started = some (y, os) := by
  unfold ownerState
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none =>
    have hin : x ∈ started.filter (fun it => it.kind == .ownerState) :=
      List.mem_filter.mpr ⟨hx, by simp [hk]⟩
    rw [List.getLast?_eq_none_iff] at hl
    rw [hl] at hin
    cases hin
  | some it =>
    have hmem := List.mem_of_getLast? hl
    rw [List.mem_filter] at hmem
    have hk' : it.kind = .ownerState := by simpa using hmem.2
    obtain ⟨os, hos⟩ := hP it hmem.1 hk'
    exact ⟨it.id, os, by simp [hos]⟩

/-! ## Laws 21, 53: a voice is its owner's own act -/

/-- The heart of it, of any act that is live and whose voice start `payloadOk`
passes, in a state whose items are shaped: the voice's source is a live
ownership of its holder; where the owner state says a voice cannot be lent,
its sender is that holder and stands on the ownership. The ownership stands
either because the act stands on it, or because the act stands on a lend that
hangs on it (the lent chain). -/
theorem voice_core {a' : Act} {started : List Item} {ended : List Id} {outside : List Id}
    {st' : Start} {y0 : Id} {os : OwnerState}
    (hshape : ∀ it ∈ started, it.shaped = true)
    (hos : ownerState started = some (y0, os))
    (hstand : ∀ i ∈ a'.standsOn,
      (outside.contains i && (find started i).isNone) = true ∨
      (stands started ended i && !(find started i).any (·.kind == .row) &&
        (find started i).all (fun it =>
          it.holder == a'.sender.who || it.kind == .ownerState || it.kind == .voice)) = true)
    (hwho : (st'.holder == a'.sender.who || voiceLentBy a' started st') = true)
    (hsrc : (st'.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == st'.holder &&
          (a'.standsOn.contains it.id || voiceLentBy a' started st')) = true) :
    ∃ o ∈ started, st'.src = some o.id ∧ o.kind = .ownership ∧ st'.holder = o.holder ∧
      stands started ended o.id = true ∧
      (os.voiceLent = false → a'.sender.who = o.holder ∧ o.id ∈ a'.standsOn) := by
  cases hs : st'.src with
  | none => simp [hs] at hsrc
  | some j =>
    cases hfj : find started j with
    | none => simp [hs, hfj] at hsrc
    | some o =>
      obtain ⟨hom, hoid⟩ := find_some hfj
      have h3 : o.kind = .ownership ∧ o.holder = st'.holder ∧
          (o.id ∈ a'.standsOn ∨ voiceLentBy a' started st' = true) := by
        simpa [hs, hfj, and_assoc] using hsrc
      obtain ⟨hok, hoh, hor⟩ := h3
      have hfo : find started o.id = some o := by rw [hoid]; exact hfj
      have hoslot := slot_none_of_ownership (hshape o hom) hok
      have hdirect : o.id ∈ a'.standsOn → stands started ended o.id = true := by
        intro hin
        rcases hstand _ hin with h | h
        · simp [hfo] at h
        · simp only [Bool.and_eq_true] at h; exact h.1.1
      have hlent : voiceLentBy a' started st' = true → stands started ended o.id = true := by
        intro hv
        unfold voiceLentBy at hv
        simp only [Bool.and_eq_true, List.any_eq_true] at hv
        obtain ⟨-, lt, hlt, hl3⟩ := hv
        simp only [beq_iff_eq] at hl3
        obtain ⟨⟨hlk, hlh⟩, hlsrc⟩ := hl3
        unfold stood at hlt
        rw [List.mem_filter, List.mem_filterMap] at hlt
        obtain ⟨⟨i, hiin, hfi⟩, -⟩ := hlt
        obtain ⟨hlm, -⟩ := find_some hfi
        have hlslot := slot_none_of_lent (hshape lt hlm) hlk
        have hsi : stands started ended i = true := by
          rcases hstand i hiin with h | h
          · simp [hfi] at h
          · simp only [Bool.and_eq_true] at h; exact h.1.1
        unfold stands at hsi ⊢
        rw [hfi] at hsi
        rw [hfo]
        simp only [hlslot, hoslot, Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hsi ⊢
        rw [chainLive, hfi] at hsi
        have hsrcj : lt.src = some j := by rw [hlsrc, hs]
        simp only [hlh, hsrcj, Bool.and_eq_true, Bool.not_true, Bool.false_or] at hsi
        rw [hoid]
        exact chainLive_succ started ended _ j hsi.2
      refine ⟨o, hom, by rw [hoid], hok, hoh.symm, ?_, ?_⟩
      · rcases hor with h | h
        · exact hdirect h
        · exact hlent h
      · intro hvl
        have hnl : voiceLentBy a' started st' = false := by simp [voiceLentBy, hos, hvl]
        rw [hnl] at hwho hor
        simp at hwho hor
        exact ⟨by rw [← hwho, hoh], hor⟩

theorem aVoiceIsItsOwnersOwnAct_holds : aVoiceIsItsOwnersOwnAct := by
  intro b l a hnext hj st hst hk
  have hreach : Reached Table.v5 l.state := by
    rcases hnext with ⟨h, -⟩ | ⟨h, -⟩
    · exact ⟨b, l, Or.inl h, rfl⟩
    · exact ⟨b, l, Or.inr h, rfl⟩
  have hP := statesHoldOwners_reached Table.v5 l.state hreach
  have hshape := everyItemHasItsShape_v5 l.state hreach
  obtain ⟨hone, hends⟩ := voice_alone hj hst hk
  refine ⟨hone, hends, ?_⟩
  obtain ⟨i, hi⟩ := mem_idsOf_starts hst
  have hsb := Backed_starts (judge_taken_backed hj) _ hi
  have hlive := judge_taken_live hj
  have hshp := shapeOk_iff.mp (startBacked_shapeOk hsb)
  have hlasts : (Table.v5.entry ({ st with id := ⟨a.id, i⟩ } : Start).kind).lasts =
      .whileSource := by
    show (Table.v5.entry st.kind).lasts = _
    rw [hk]; rfl
  obtain ⟨c, u, hpay, hwho, hsrc, hunder⟩ :=
    payloadOk_voice (st := ({ st with id := ⟨a.id, i⟩ } : Start)) hk (startBacked_payloadOk hsb)
  rw [v5_voiceKeepsState] at hunder
  cases u with
  | none => simp at hunder
  | some y =>
    cases hfy : find l.state.started y with
    | none => simp [hfy] at hunder
    | some xit =>
      have hxk : xit.kind = .ownerState := by simpa [hfy] using hunder
      obtain ⟨hxm, hxid⟩ := find_some hfy
      obtain ⟨y0, os, hos⟩ := ownerState_of_mem hP hxm hxk
      obtain ⟨o, hom, h1, h2, h3, h4, h5⟩ :=
        voice_core hshape hos (liveWith_iff.mp hlive).2.2.2.1 hwho hsrc
      refine ⟨y0, os, hos, ?_, ⟨o, hom, h1, h2, h3, h4, ?_⟩, c, y, hpay, xit, hxm, hxid, hxk⟩
      · rcases hshp with h | h | h
        · exact h.2.1
        · exact absurd (hlasts.symm.trans h.1) (by decide)
        · exact absurd hlasts h.1
      · intro hvl
        simpa [idsOf_sender, idsOf_standsOn] using h5 hvl

end Machine.Proofs.Ed3.DStuck2
