import Machine.Laws.G_PartsReading
import Machine.Proofs.Ed4.C_StoredCode_Proofs2

/-!
# Section G (parts and reading): tier 2, `aVerdictNeverReadsThroughLayers` (run 5)

Not closed here (`R5/sections/G_PartsReading-prove2.md`). The second conjunct
stays proved by tier 1 as `G_PartsReading.aVerdictNeverReadsThroughLayers_2`.

What this file holds, toward the first conjunct (the judge is unchanged by
rows `extra`, at other places, that the act does not name and that nothing
started hangs on): C's helpers (`Ed4/C_StoredCode_Proofs2.lean`, one item
appended) carried to a list of items appended, which is the statement's
`started ++ extra`.

- `find`, `chainLive`, `ancestors`, `rootHolder` at the same fuel do not see
  `extra` from an id none of `extra` has (`*_appendL`);
- with `hangsOnEarlier` of the line's items (part of `State.sound`), the same
  at each one's own fuel `started.length + 1` (`*_appendL_len`), through C's
  `*_fuel`;
- `stands`, `hangsUnder`, `chainLength`, and the slot reads, where `extra`
  holds nothing of the slot;
- the reads of the judge that filter by kind or by the act's place:
  `rulesOf`, `ownerState`, `isBase`, `unmade`, `State.deployOpen`,
  `viewOf`'s limit, `openOf`.

No `sorry`, no `native_decide`, no axiom.
-/

namespace Machine.Proofs.Ed4.G_PartsReading2
open Machine
open Machine.Proofs.Ed4.C_StoredCode2

/-- No item of `ex` has the id `i`. -/
def offIds (ex : List Item) (i : Id) : Prop := ∀ x ∈ ex, x.id ≠ i

/-- No item of `l` hangs on (names as its source) an item of `ex`. -/
def srcFreeAll (l ex : List Item) : Prop := ∀ x ∈ ex, srcFree l x.id

theorem find_appendL {l ex : List Item} {i : Id} (h : offIds ex i) :
    find (l ++ ex) i = find l i := by
  unfold find
  rw [List.find?_append]
  cases hf : l.find? (fun x => x.id == i) with
  | some x => rfl
  | none =>
    have : ex.find? (fun x => x.id == i) = none :=
      List.find?_eq_none.2 (fun x hx => by simpa using h x hx)
    simp [this]

theorem find_appendL_some {l ex : List Item} {i : Id} {y : Item} (h : find l i = some y) :
    find (l ++ ex) i = some y := by
  unfold find at h ⊢
  rw [List.find?_append, h]
  rfl

/-- What an item of `l` hangs on is no id of `ex`. -/
theorem offIds_src {l ex : List Item} (hs : srcFreeAll l ex) {y : Item} (hy : y ∈ l) {j : Id}
    (hj : y.src = some j) : offIds ex j := by
  intro x hx hxj
  exact hs x hx y hy (by rw [hj, hxj])

theorem chainLive_appendL {l ex : List Item} (e : List Id) (hs : srcFreeAll l ex) :
    ∀ (n : Nat) (i : Id), offIds ex i → chainLive (l ++ ex) e n i = chainLive l e n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [chainLive, find_appendL hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        simp only [chainLive_appendL e hs n j (offIds_src hs (find_mem hf) hsrc)]

theorem ancestors_appendL {l ex : List Item} (b : Bool) (hs : srcFreeAll l ex) :
    ∀ (n : Nat) (i : Id), offIds ex i → ancestors (l ++ ex) b n i = ancestors l b n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [ancestors, find_appendL hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        simp only [ancestors_appendL b hs n j (offIds_src hs (find_mem hf) hsrc)]

theorem rootHolder_appendL {l ex : List Item} (hs : srcFreeAll l ex) :
    ∀ (n : Nat) (i : Id), offIds ex i → rootHolder (l ++ ex) n i = rootHolder l n i
  | 0, _, _ => rfl
  | n + 1, i, hi => by
    simp only [rootHolder, find_appendL hi]
    cases hf : find l i with
    | none => rfl
    | some x =>
      simp only
      cases hsrc : x.src with
      | none => rfl
      | some j =>
        simp only [rootHolder_appendL hs n j (offIds_src hs (find_mem hf) hsrc)]

/-! ## At the line's own fuel -/

theorem chainLive_appendL_len {l ex : List Item} (e : List Id) (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i) :
    chainLive (l ++ ex) e ((l ++ ex).length + 1) i = chainLive l e (l.length + 1) i := by
  rw [chainLive_appendL e hs _ i hi]
  have := rk_le l i
  exact chainLive_fuel e H _ _ i (by simp; omega) (by omega)

theorem ancestors_appendL_len {l ex : List Item} (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i) :
    ancestors (l ++ ex) true ((l ++ ex).length + 1) i = ancestors l true (l.length + 1) i := by
  rw [ancestors_appendL true hs _ i hi]
  have := rk_le l i
  exact ancestors_fuel H _ _ i (by simp; omega) (by omega)

theorem rootHolder_appendL_len {l ex : List Item} (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i) :
    rootHolder (l ++ ex) ((l ++ ex).length + 1) i = rootHolder l (l.length + 1) i := by
  rw [rootHolder_appendL hs _ i hi]
  have := rk_le l i
  exact rootHolder_fuel H _ _ i (by simp; omega) (by omega)

theorem hangsUnder_appendL {l ex : List Item} (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i) (x : Id) :
    hangsUnder (l ++ ex) i x = hangsUnder l i x := by
  unfold hangsUnder
  rw [ancestors_appendL_len hs H hi]

theorem chainLength_appendL {l ex : List Item} (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i) :
    chainLength (l ++ ex) i = chainLength l i := by
  unfold chainLength
  rw [ancestors_appendL_len hs H hi]

/-! ## Slots -/

/-- A slot that no item of `ex` sits in reads the same. -/
theorem slotItems_appendL {l ex : List Item} {k : Kind} {pl : Place} {sl : Option (Nat × Nat)}
    (h : ∀ x ∈ ex, ¬ (x.kind = k ∧ x.place = pl ∧ x.slot = sl)) :
    slotItems (l ++ ex) k pl sl = slotItems l k pl sl := by
  unfold slotItems
  rw [List.filter_append]
  have : ex.filter (fun it => it.kind == k && it.place == pl && it.slot == sl) = [] := by
    rw [List.filter_eq_nil_iff]
    intro x hx
    have := h x hx
    simp only [Bool.and_eq_true, beq_iff_eq, not_and]
    intro h12 h3
    exact this ⟨h12.1, h12.2, h3⟩
  rw [this, List.append_nil]

theorem isLatest_appendL {l ex : List Item} {y : Item}
    (h : ∀ x ∈ ex, ¬ (x.kind = y.kind ∧ x.place = y.place ∧ x.slot = y.slot)) :
    isLatest (l ++ ex) y = isLatest l y := by
  unfold isLatest
  rw [slotItems_appendL h]

/-- `stands` reads the line with `ex` as without it, for an id none of `ex`
has, where `ex` holds nothing of the slot of the item it finds. -/
theorem stands_appendL {l ex : List Item} (e : List Id) (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) {i : Id} (hi : offIds ex i)
    (hslot : ∀ y, find l i = some y →
      ∀ x ∈ ex, ¬ (x.kind = y.kind ∧ x.place = y.place ∧ x.slot = y.slot)) :
    stands (l ++ ex) e i = stands l e i := by
  unfold stands
  rw [find_appendL hi]
  cases hf : find l i with
  | none => rfl
  | some y =>
    simp only
    split
    · exact isLatest_appendL (hslot y hf)
    · exact chainLive_appendL_len e hs H hi

/-- Where `ex` holds rows only, `stands` of an item that is not a row reads
the same. -/
theorem stands_appendL_rows {l ex : List Item} (e : List Id) (hs : srcFreeAll l ex)
    (H : hangsOnEarlier l [] = true) (hrow : ∀ x ∈ ex, x.kind = .row) {i : Id}
    (hi : offIds ex i) (hk : ∀ y, find l i = some y → y.kind ≠ .row) :
    stands (l ++ ex) e i = stands l e i :=
  stands_appendL e hs H hi (fun y hy x hx h => hk y hy (h.1 ▸ hrow x hx))

/-! ## Reads by kind, or by the act's place -/

theorem filter_appendL_nil {l ex : List Item} {p : Item → Bool} (h : ∀ x ∈ ex, p x = false) :
    (l ++ ex).filter p = l.filter p := by
  rw [List.filter_append]
  have : ex.filter p = [] := List.filter_eq_nil_iff.2 (fun x hx => by simp [h x hx])
  rw [this, List.append_nil]

theorem any_appendL {l ex : List Item} {p : Item → Bool} (h : ∀ x ∈ ex, p x = false) :
    (l ++ ex).any p = l.any p := by
  rw [List.any_append]
  have : ex.any p = false := by
    rw [List.any_eq_false]
    intro x hx
    simp [h x hx]
  rw [this, Bool.or_false]

theorem ownerState_appendL {l ex : List Item} (hrow : ∀ x ∈ ex, x.kind = .row) :
    ownerState (l ++ ex) = ownerState l := by
  unfold ownerState
  rw [filter_appendL_nil (fun x hx => by simp [hrow x hx])]

theorem isBase_appendL {l ex : List Item} (hrow : ∀ x ∈ ex, x.kind = .row) (ln : LineOf) :
    isBase (l ++ ex) ln = isBase l ln := by
  unfold isBase
  rw [any_appendL (fun x hx => by simp [hrow x hx])]

theorem unmade_appendL {l ex : List Item} (hrow : ∀ x ∈ ex, x.kind = .row) (ln : LineOf) :
    unmade (l ++ ex) ln = unmade l ln := by
  unfold unmade
  rw [any_appendL (fun x hx => by simp [hrow x hx])]

theorem deployOpen_appendL {s : State} {ex : List Item} (hrow : ∀ x ∈ ex, x.kind = .row) :
    ({ s with started := s.started ++ ex } : State).deployOpen = s.deployOpen := by
  unfold State.deployOpen
  simp only
  rw [any_appendL (fun x hx => by simp [hrow x hx])]

theorem rulesOf_appendL {t : Table} {s : State} {ex : List Item} {pl : Place}
    (hrow : ∀ x ∈ ex, x.kind = .row) :
    rulesOf t { s with started := s.started ++ ex } pl = rulesOf t s pl := by
  unfold rulesOf
  simp only
  have hl : ∀ it ∈ s.started, it.kind = .rule →
      isLatest (s.started ++ ex) it = isLatest s.started it := fun it _ hk =>
    isLatest_appendL (fun x hx h => by rw [hrow x hx, hk] at h; exact absurd h.1 (by decide))
  have hf : (s.started ++ ex).filter
        (fun it => it.kind == .rule && it.place == pl && isLatest (s.started ++ ex) it) =
      s.started.filter (fun it => it.kind == .rule && it.place == pl && isLatest s.started it) := by
    rw [filter_appendL_nil (fun x hx => by simp [hrow x hx])]
    apply List.filter_congr
    intro it hit
    by_cases hk : it.kind = .rule
    · rw [hl it hit hk]
    · have hk' : (it.kind == Kind.rule) = false := by simpa using hk
      simp only [hk', Bool.false_and]
  rw [hf]

theorem openOf_appendL {s : State} {ex : List Item} (hrow : ∀ x ∈ ex, x.kind = .row) :
    openOf { s with started := s.started ++ ex } = openOf s := by
  unfold openOf
  simp only
  have : (s.started ++ ex).find? (fun it => it.kind == .lane) =
      s.started.find? (fun it => it.kind == .lane) := by
    rw [List.find?_append]
    have : ex.find? (fun it => it.kind == .lane) = none :=
      List.find?_eq_none.2 (fun x hx => by simp [hrow x hx])
    cases s.started.find? (fun it => it.kind == .lane) <;> simp [this]
  rw [this]

/-- The limit `viewOf` gives: rows at another place change nothing. -/
theorem limit_appendL {s : State} {ex : List Item} {pl : Place}
    (hrow : ∀ x ∈ ex, x.kind = .row) :
    ((s.started ++ ex).filter (fun it => it.kind == .limit && it.place == pl)) =
      s.started.filter (fun it => it.kind == .limit && it.place == pl) :=
  filter_appendL_nil (fun x hx => by simp [hrow x hx])

/-- The rows `viewOf` gives, where it gives any: rows at another place are
not among them. -/
theorem rows_appendL {s : State} {ex : List Item} {pl : Place}
    (hpl : ∀ x ∈ ex, x.place ≠ pl) :
    ((s.started ++ ex).filter (fun it => it.kind == .row && it.place == pl)) =
      s.started.filter (fun it => it.kind == .row && it.place == pl) :=
  filter_appendL_nil (fun x hx => by simp [hpl x hx])

end Machine.Proofs.Ed4.G_PartsReading2
