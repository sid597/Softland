import Machine.Laws.G_PartsReading
import Machine.Proofs.Chains

/-!
# G. Parts and reading (`Machine/Laws/G_PartsReading.lean`; laws 34 to 40)

Proofs against the frozen core d7a609cc. No `sorry`, no new axiom.
-/

namespace Machine.Proofs.GParts
open Machine Machine.Proofs Machine.Laws

/-! ## The started items of a line only grow -/

theorem step_started_prefix (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.state.started <+: (l.step t base a).state.started := by
  unfold Line.step
  split
  · rename_i v _
    simp only
    split
    · rw [take_started]; exact List.prefix_append _ _
    · exact List.prefix_refl _
  · exact List.prefix_refl _

theorem foldl_started_prefix (t : Table) (base : BaseRecord) (h : List Act) :
    ∀ (l : Line), l.state.started <+: (h.foldl (Line.step t base) l).state.started := by
  induction h with
  | nil => intro l; exact List.prefix_refl _
  | cons a h ih =>
    intro l
    exact (step_started_prefix t base l a).trans (ih _)

/-! ## Laws 35, 37 -/

theorem seenBy_rows_iff (l : Line) (p : Nat) (it : Item) :
    it ∈ (l.seenBy p).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state (.person p) it.place = true) := by
  simp [Line.seenBy, List.mem_filter]

theorem aPartIsServedWholeToThoseWhoMaySeeIt :
    Machine.Laws.aPartIsServedWholeToThoseWhoMaySeeIt := by
  refine ⟨seenBy_rows_iff, ?_⟩
  intro t base l a p it h1 h2
  have h := (seenBy_rows_iff l p it).1 h1
  exact (seenBy_rows_iff _ p it).2
    ⟨(step_started_prefix t base l a).subset h.1, h.2.1, h2⟩

theorem readersWithTheSameClearanceSeeTheSame :
    Machine.Laws.readersWithTheSameClearanceSeeTheSame := by
  intro l p q h
  simp only [Line.seenBy]
  exact List.filter_congr (fun it _ => by rw [h it.place])

theorem aReadOfAPastPointNeedsSeeNow : Machine.Laws.aReadOfAPastPointNeedsSeeNow := by
  intro t base s h k p
  have hpre : (run t base s (h.take k)).state.started <+: (run t base s h).state.started := by
    unfold run
    conv => rhs; rw [← List.take_append_drop k h]
    rw [List.foldl_append]
    exact foldl_started_prefix t base _ _
  refine ⟨hpre, ?_⟩
  unfold Line.rowsAt
  obtain ⟨u, hu⟩ := hpre
  rw [← hu, List.take_left']
  rfl

/-! ## Law 37, 38: layers -/

theorem readLayers_cons (x : RowVal) (xs : List RowVal) :
    readLayers (x :: xs) = x.over (readLayers xs) := rfl

theorem aReadThroughLayersServesOnlyWhatSheMaySee :
    Machine.Laws.aReadThroughLayersServesOnlyWhatSheMaySee := by
  refine ⟨?_, ?_⟩
  · intro unseen xs ys h1 h2
    unfold readThrough
    suffices e : xs.map (fun x => if x.1 then x.2 else unseen) =
        ys.map (fun x => if x.1 then x.2 else unseen) by rw [e]
    induction xs generalizing ys with
    | nil =>
      cases ys with
      | nil => rfl
      | cons _ _ => simp at h1
    | cons x xs ih =>
      cases ys with
      | nil => simp at h1
      | cons y ys =>
        simp only [List.map_cons, List.cons.injEq] at h1
        obtain ⟨hb, h1⟩ := h1
        obtain ⟨b, r⟩ := x
        obtain ⟨b', r'⟩ := y
        simp only at hb
        subst hb
        cases b
        · simp only [List.filter_cons, Bool.false_eq_true, ite_false] at h2
          simp [ih ys h1 h2]
        · simp only [List.filter_cons, ite_true, List.cons.injEq, Prod.mk.injEq, true_and] at h2
          obtain ⟨rfl, h2⟩ := h2
          simp [ih ys h1 h2]
  · intro xs
    unfold readThrough
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      obtain ⟨b, r⟩ := x
      cases b
      · simp only [List.map_cons, List.filter_cons, Bool.false_eq_true, ite_false]
        rw [readLayers_cons, ih]
        rfl
      · simp only [List.map_cons, List.filter_cons, ite_true]
        rw [readLayers_cons, readLayers_cons, ih]

theorem over_assoc (x y z : RowVal) : (x.over y).over z = x.over (y.over z) := by
  cases x <;> rfl

theorem theLayersOfARead : Machine.Laws.theLayersOfARead := by
  refine ⟨fun x => ⟨rfl, by cases x <;> rfl⟩, over_assoc, fun xs ys => ?_, fun xs => ?_⟩
  · induction xs with
    | nil => rfl
    | cons x xs ih =>
      show x.over (readLayers (xs ++ ys)) = (x.over (readLayers xs)).over (readLayers ys)
      rw [ih, over_assoc]
  · induction xs with
    | nil => rfl
    | cons x xs ih =>
      show x.over (readLayers xs) = _
      cases x <;> simp [RowVal.over, List.find?_cons, ih]

/-! ## Law 36, 57 -/

theorem whatJudgesAWriterIsHersToLearn_1 : ∀ (l : Line) (a : Act),
    l.hersToLearn Table.v3 a.place =
      ((viewOf Table.v3 l.state a).limit,
       (viewOf Table.v3 l.state a).rules.filter Rule.actOnly) := fun _ _ => rfl

theorem anActHasOnePlace : Machine.Laws.anActHasOnePlace := by
  refine ⟨fun pl => ?_, fun s a now root pl hne => ?_⟩
  · cases pl <;> simp
  · unfold reachedOf State.take
    simp only
    have hf : (a.place == pl) = false := by simpa using hne.symm
    have key : ∀ rs : List (Place × Stamp),
        (rs.filter (fun r => r.1 != a.place)).find? (fun r => r.1 == pl) =
          rs.find? (fun r => r.1 == pl) := by
      intro rs
      induction rs with
      | nil => rfl
      | cons r rs ih =>
        by_cases h : (r.1 == pl) = true
        · have : (r.1 != a.place) = true := by
            have h' : r.1 = pl := by simpa using h
            subst h'; simpa using hne
          simp [List.filter_cons, this, List.find?_cons, h]
        · simp only [Bool.not_eq_true] at h
          by_cases h2 : (r.1 != a.place) = true
          · simp [List.filter_cons, h2, List.find?_cons, h, ih]
          · simp only [Bool.not_eq_true] at h2
            simp [List.filter_cons, h2, List.find?_cons, h, ih]
    rw [List.find?_cons, hf]
    simp only [Bool.false_eq_true, ite_false]
    rw [key]



/-! ## Law 36: what is hers to learn reads no row -/

theorem slotItems_nonrow (started : List Item) (k : Kind) (pl : Place) (sl : Option (Nat × Nat))
    (hk : k ≠ .row) :
    slotItems started k pl sl = slotItems (started.filter (fun it => it.kind != .row)) k pl sl := by
  unfold slotItems
  rw [List.filter_filter]
  apply List.filter_congr
  intro it _
  by_cases h : it.kind == k
  · have : it.kind ≠ .row := by simpa using (show it.kind = k from by simpa using h) ▸ hk
    simp [h, this]
  · simp [h]

theorem isLatest_nonrow (started : List Item) (it : Item) (hk : it.kind ≠ .row) :
    isLatest started it = isLatest (started.filter (fun it => it.kind != .row)) it := by
  unfold isLatest
  rw [slotItems_nonrow started it.kind it.place it.slot hk]

theorem whatJudgesAWriterIsHersToLearn : Machine.Laws.whatJudgesAWriterIsHersToLearn := by
  refine ⟨whatJudgesAWriterIsHersToLearn_1, ?_⟩
  intro l l' pl h
  obtain ⟨F, hF1⟩ : ∃ F, l.state.started.filter (fun it => it.kind != .row) = F := ⟨_, rfl⟩
  have hF' : F = l'.state.started.filter (fun it => it.kind != .row) := hF1.symm.trans h
  have hlim : ∀ st : List Item, st.filter (fun it => it.kind != .row) = F →
      (st.filter (fun it => it.kind == .limit && it.place == pl)) =
        (F.filter (fun it => it.kind == .limit && it.place == pl)) := by
    intro st hst
    rw [← hst, List.filter_filter]
    apply List.filter_congr
    intro it _
    by_cases hk : it.kind == .limit
    · have : it.kind ≠ .row := by
        have : it.kind = .limit := by simpa using hk
        rw [this]; decide
      simp [this]
    · simp [hk]
  have hrule : ∀ st : List Item, st.filter (fun it => it.kind != .row) = F →
      (st.filter (fun it => it.kind == .rule && it.place == pl && isLatest st it)) =
        (F.filter (fun it => it.kind == .rule && it.place == pl && isLatest F it)) := by
    intro st hst
    rw [← hst, List.filter_filter]
    apply List.filter_congr
    intro it _
    by_cases hk : it.kind == .rule
    · have hk' : it.kind = .rule := by simpa using hk
      have : it.kind ≠ .row := by rw [hk']; decide
      rw [isLatest_nonrow st it this, hst]
      simp [this]
    · simp [hk]
  unfold Line.hersToLearn rulesOf
  rw [hlim l.state.started hF1, hlim l'.state.started hF'.symm,
    hrule l.state.started hF1, hrule l'.state.started hF'.symm]

/-! ## Law 40: receipts -/

theorem step_record (t : Table) (base : BaseRecord) (l : Line) (a : Act) (v : Verdict)
    (h : l.answer t base a = .judged v) :
    (l.step t base a).record = l.record ++
      [⟨a, v, judgingPoint t l.state a,
        actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] := by
  unfold Line.step
  rw [h]

theorem seenBy_receipts (l : Line) (p : Nat) :
    (l.seenBy p).receipts = l.record.filter (fun j =>
      (l.state.started.any (fun it =>
        it.kind == .ownership && it.holder == .person p && !l.state.ended.contains it.id)) ||
      j.root == .person p) := rfl

theorem aReceiptIsReadByItsSenderAndTheOwners :
    Machine.Laws.aReceiptIsReadByItsSenderAndTheOwners := by
  intro t base l a v p q hj hw
  have hroot : actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents =
      .person q := by
    rcases hw with hw | ⟨n, hn, hf⟩
    · simp [actRoot, hw]
    · simp [actRoot, hn, hf]
  rw [seenBy_receipts, step_record t base l a v hj, hroot]
  simp only [List.mem_filter, List.mem_append, List.mem_singleton, Bool.or_eq_true,
    List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', Party.person.injEq]
  constructor
  · rintro ⟨-, ⟨x, hx, ⟨hk, hh⟩, hn⟩ | h⟩
    · exact .inr ⟨x, hx, hk, hh, by simpa using hn⟩
    · exact .inl h.symm
  · rintro (h | ⟨o, ho, hk, hh, hn⟩)
    · exact ⟨.inr trivial, .inr h.symm⟩
    · exact ⟨.inr trivial, .inl ⟨o, ho, ⟨hk, hh⟩, by simpa using hn⟩⟩

theorem herReceiptCarriesThePointSheWasJudgedAt :
    Machine.Laws.herReceiptCarriesThePointSheWasJudgedAt := by
  intro t base l a p v hw hj
  have hroot : actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents =
      .person p := by
    rcases hw with hw | ⟨n, hn, hf⟩
    · simp [actRoot, hw]
    · simp [actRoot, hn, hf]
  rw [seenBy_receipts, step_record t base l a v hj, hroot]
  simp [List.mem_filter]

/-! ## Law 38 -/

theorem row_payload {t : Table} {a : Act} {started : List Item} {ended : List Id} {si : SignIns}
    {st : Start} (hk : st.kind = .row) (h : payloadOk t a started ended si st = true) :
    ∃ v d b, st.payload = .body (.row v d b) := by
  cases hp : st.payload with
  | body b =>
    cases b with
    | row v d bo => exact ⟨v, d, bo, rfl⟩
    | _ => simp [payloadOk, hk, hp] at h
  | names c u => simp [payloadOk, hk, hp] at h

theorem aRowHasThreeStates : Machine.Laws.aRowHasThreeStates := by
  refine ⟨?_, fun v => by cases v <;> simp, fun n m => by simp [RowVal.over, RowVal.shown]⟩
  intro base s a hj st hst hk
  obtain ⟨-, hb, -⟩ := judge_taken hj
  exact row_payload hk (startBacked_parts ((backed_parts hb).2.1 st hst)).2

/-! ## Law 39: without `:replaces` -/

theorem withoutReplacesBothWritesAreKept : Machine.Laws.withoutReplacesBothWritesAreKept := by
  refine ⟨fun m st rows hr => ?_, fun rows r x hr => ?_, fun rows r hr => ?_, ?_⟩
  · unfold Rule.objects
    cases hp : st.payload with
    | names _ _ => rfl
    | body b =>
      cases b with
      | row v d bb =>
        cases rows with
        | some rs => simp [Rule.says, hr]
        | none => simp [Rule.actOnly, Rule.reads, hr]
      | _ => rfl
  · unfold liveRows
    simp only [List.reverse_append, List.reverse_cons, List.reverse_nil, List.nil_append,
      List.singleton_append, List.takeWhile_cons, hr, Option.isNone_none, ite_true,
      List.reverse_cons, List.find?_cons, Option.isSome_none, Bool.false_eq_true, ite_false,
      List.mem_append, List.mem_singleton]
    constructor
    · rintro ((h | h) | h)
      · exact .inl (.inl h)
      · exact .inr h
      · exact .inl (.inr h)
    · rintro ((h | h) | h)
      · exact .inl (.inl h)
      · exact .inr h
      · exact .inl (.inr h)
  · obtain ⟨y, hy⟩ := Option.isSome_iff_exists.1 hr
    unfold liveRows
    simp [List.takeWhile_cons, List.find?_cons, hy]
  · intro l p pl sl
    unfold Line.seenBy
    simp only
    by_cases hm : maySee l.state (.person p) pl = true
    · rw [if_pos hm, List.filter_filter]
      congr 1
      apply List.filter_congr
      intro it _
      by_cases hp : it.place = pl
      · subst hp
        simp only [hm, beq_self_eq_true, Bool.and_true, Bool.true_and]
        cases it.kind == .row <;> cases it.slot == sl <;> rfl
      · have : (it.place == pl) = false := by simpa using hp
        simp [this]
    · rw [if_neg hm, List.filter_filter]
      rw [List.filter_eq_nil_iff.2 ?_]
      · rfl
      · intro it _
        by_cases hp : it.place = pl
        · subst hp; simp [hm]
        · simp [hp]

/-! ## Law 37: what a verdict is given -/

theorem aVerdictNeverReadsThroughLayers_2 : ∀ (t : Table) (s : State) (a : Act) (agents : List (Nat × Nat)) (rs : List Item),
    (viewOf t s a agents).rows = some rs →
    rs = s.started.filter (fun it => it.kind == .row && it.place == a.place) := by
  intro t s a agents rs h
  unfold viewOf at h
  simp only at h
  split at h
  · simp only [Option.some.injEq] at h; exact h.symm
  · cases h

end Machine.Proofs.GParts
