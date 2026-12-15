import Machine.Proofs.Laws.EZBasic

/-!
# Section G of `Machine/Laws.lean`: parts and reading (laws 34 to 40)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- Laws 35, 37. -/
theorem aPartIsServedWholeToThoseWhoMaySeeIt :
    Machine.Laws.aPartIsServedWholeToThoseWhoMaySeeIt := by
  intro l p it
  simp [Line.seenBy, List.mem_filter]

/-- Law 35. -/
theorem readersWithTheSameClearanceSeeTheSame :
    Machine.Laws.readersWithTheSameClearanceSeeTheSame := by
  intro l p q h
  simp only [Line.seenBy]
  exact List.filter_congr (fun it _ => by rw [h it.place])

/-- Law 37. -/
theorem aReadOfAPastPointNeedsSeeNow : Machine.Laws.aReadOfAPastPointNeedsSeeNow := by
  intro l p k
  refine ⟨fun it hit => ?_, fun t base a => ?_⟩
  · simp only [Line.rowsAt, List.mem_filter, Bool.and_eq_true] at hit
    exact hit.2.2
  · unfold Line.rowsAt
    have : (l.step t base a).state.started.take l.state.started.length = l.state.started := by
      rcases lineStep_cases t base l a with h | ⟨-, -, h⟩
      · rw [h]; simp
      · rw [h, take_started]; simp
    rw [this]

/-- Law 37. -/
theorem aReadThroughLayersServesOnlyWhatSheMaySee :
    Machine.Laws.aReadThroughLayersServesOnlyWhatSheMaySee := by
  intro unseen xs ys h1 h2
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

theorem over_assoc (x y z : RowVal) : (x.over y).over z = x.over (y.over z) := by
  cases x <;> rfl

/-- Laws 37, 38. -/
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

/-- Law 38. -/
theorem aRowHasThreeStates : Machine.Laws.aRowHasThreeStates :=
  ⟨fun v => by cases v <;> simp, fun n m => by simp [RowVal.over, RowVal.shown]⟩

/-- A start whose kind may name an item of its slot names none, or its sender
stands on a right with see on the act's place. -/
theorem may_start {t : Table} {a : Act} {started : List Item} {ended : List Id} {now : Stamp}
    {si : SignIns} {st : Start} (e : (t.entry st.kind).naming = .may)
    (h : startBacked t a started ended now si st = true) :
    st.replaces = none ∨ (stood a started).any (fun it => (rightOn it a.place).any (·.see)) = true := by
  simp only [startBacked, e, Bool.and_eq_true, Bool.or_eq_true, Option.isNone_iff_eq_none] at h
  exact h.1.1.2

/-- Who stands on a live right with see on a place may see it. -/
theorem maySee_of_stood {s : State} {a : Act}
    (hstd : ∀ i ∈ a.standsOn, stands s.started s.ended i = true)
    (h : (stood a s.started).any (fun it => (rightOn it a.place).any (·.see)) = true) :
    maySee s a.sender.who a.place = true := by
  obtain ⟨it, hm, hs⟩ := List.any_eq_true.1 h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := mem_stood.1 hm
  have hid := find_id hf
  subst hid
  exact List.any_eq_true.2 ⟨it, find_mem hf, by simp [hh, hs, hstd _ hi]⟩

/-- Law 39. -/
theorem replacesNamesARowOfItsCellAndNeedsSee :
    Machine.Laws.replacesNamesARowOfItsCellAndNeedsSee := by
  intro base s a hj st hst hk x hx
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  obtain ⟨-, -, -, hstd, hn⟩ := live_parts hl
  have hno := hn st hst
  have hsl : Table.v3.staleInLive = .never := rfl
  rw [hsl] at hno
  unfold namesOk at hno
  rw [hx] at hno
  simp only at hno
  refine ⟨?_, ?_⟩
  · cases hf : find s.started x with
    | none => rw [hf] at hno; cases hno
    | some it =>
      rw [hf] at hno
      simp only [Bool.and_eq_true, beq_iff_eq] at hno
      obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, -⟩, -⟩ := hno
      exact ⟨it, rfl, by rw [h1, hk], h2, h3⟩
  · have e : (Table.v3.entry st.kind).naming = .may := by rw [hk]; rfl
    rcases may_start e ((backed_parts hb).2.1 st hst) with h | h
    · rw [hx] at h; cases h
    · exact maySee_of_stood hstd h

/-- A row's start holds a row. -/
theorem row_payload {t : Table} {a : Act} {started : List Item} {ended : List Id} {si : SignIns}
    {st : Start} (hk : st.kind = .row) (h : payloadOk t a started ended si st = true) :
    ∃ v d b, st.payload = .body (.row v d b) := by
  cases hp : st.payload with
  | body b =>
    cases b with
    | row v d bo => exact ⟨v, d, bo, rfl⟩
    | _ => simp [payloadOk, hk, hp] at h
  | names c u => simp [payloadOk, hk, hp] at h

/-- An act that starts a row is no removal by silence: that starts one owner
state and nothing else. -/
theorem bySilence_row {t : Table} {a : Act} {started : List Item} {now : Stamp}
    {os : OwnerState} {voters : List Id} {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .row) : bySilence t a started now os voters = false := by
  unfold bySilence
  cases hs : startsState a with
  | none => rfl
  | some os' =>
    obtain ⟨st', hst', hk'⟩ := startsState_some (by rw [hs]; rfl)
    have hlen : (a.starts.length == 1) = false := by
      cases hsa : a.starts with
      | nil => rw [hsa] at hst; cases hst
      | cons y ys =>
        cases ys with
        | nil =>
          rw [hsa] at hst hst'
          simp only [List.mem_singleton] at hst hst'
          subst hst hst'
          rw [hk] at hk'; cases hk'
        | cons _ _ => simp
    simp only [hlen, Bool.and_false, Bool.false_and]

/-- An act that starts a row is judged at level 3 or more. -/
theorem levelAt_row {s : State} {now : Stamp} {a : Act} {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .row) : 3 ≤ levelAt Table.v3 s now a := by
  have hr : restsOnSilence Table.v3 a s.started now = false := by
    unfold restsOnSilence
    split
    · exact bySilence_row hst hk
    · rfl
  unfold levelAt
  rw [hr]
  simp only [Bool.and_false, Bool.false_eq_true, ite_false]
  exact start_level hst (by rw [hk]; rfl)

/-- The default rule on a stale write is among the rules of a part that stores
no other. -/
theorem stale_latest_mem {s : State} {pl : Place}
    (h : ∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = pl →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) :
    Rule.stale .latest ∈ rulesOf Table.v3 s pl := by
  unfold rulesOf
  have hsr : Table.v3.staleIsARule = true := rfl
  by_cases hany : ((s.started.filter (fun it =>
      it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf).any
        Rule.isStale = true
  · simp only [hsr, hany, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false]
    obtain ⟨r, hr, hst⟩ := List.any_eq_true.1 hany
    obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hit
    have hp : it.payload = .body (.rule r) := by
      unfold ruleOf at hro; split at hro
      · cases hro; assumption
      · cases hro
    rw [← h it hit.1 r hit.2.1.1 hit.2.1.2 hit.2.2 hp hst]
    exact hr
  · simp only [Bool.not_eq_true] at hany
    simp [hsr, hany, show Table.v3.stale = .latest from rfl]

/-- The rules of a place that refuse a row of an act that is taken do not
object to it. -/
theorem rules_pass {base : BaseRecord} {s : State} {a : Act} (hj : judge Table.v3 base s a = .taken)
    {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .row) :
    ∀ r ∈ rulesOf Table.v3 s a.place, r.objects true st (viewOf Table.v3 s a).rows = false := by
  obtain ⟨-, -, hr⟩ := judge_taken hj
  have h := (refuser_none_iff.1 hr).2.2.2.2.2.2.2.2 (levelAt_row hst hk)
  intro r hr'
  cases ho : r.objects true st (viewOf Table.v3 s a).rows with
  | false => rfl
  | true =>
    exfalso
    have : ruled a (viewOf Table.v3 s a) (base.at (judgingPoint Table.v3 s a).base)
        Table.v3.code = true := by
      unfold ruled
      refine List.any_eq_true.2 ⟨st, hst, ?_⟩
      simp only [hk, beq_self_eq_true, Bool.true_and, Bool.or_eq_true]
      exact .inl (List.any_eq_true.2 ⟨r, hr', ho⟩)
    rw [h] at this; cases this

/-- Law 39. -/
theorem aStaleWriteIsRefusedByDefault : Machine.Laws.aStaleWriteIsRefusedByDefault := by
  intro base s a hj hrule st hst hk x hx
  obtain ⟨-, hb, -⟩ := judge_taken hj
  have h := rules_pass hj hst hk _ (stale_latest_mem hrule)
  obtain ⟨v, d, b, hp⟩ := row_payload hk (startBacked_parts ((backed_parts hb).2.1 st hst)).2
  unfold Rule.objects at h
  rw [hp] at h
  simp only at h
  by_cases hm : maySee s a.sender.who a.place = true
  · have hv : (viewOf Table.v3 s a).rows =
        some (s.started.filter (fun it => it.kind == .row && it.place == a.place)) := by
      simp [viewOf, hm]
    rw [hv] at h
    simp only [Rule.says, hx, staleUnder, bne_eq_false_iff_eq] at h
    simp only [List.filter_filter, Bool.and_comm, Bool.and_left_comm, Bool.and_assoc] at h ⊢
    exact h
  · have hv : (viewOf Table.v3 s a).rows = none := by simp [viewOf, hm]
    rw [hv] at h
    simp [Rule.actOnly, Rule.reads, hx] at h

/-- Law 39. -/
theorem withoutReplacesBothWritesAreKept : Machine.Laws.withoutReplacesBothWritesAreKept := by
  refine ⟨fun m st rows hr => ?_, fun rows r x hr => ?_, fun rows r hr => ?_⟩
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

/-- Law 40. -/
theorem aReceiptIsReadByItsSenderAndTheOwners :
    Machine.Laws.aReceiptIsReadByItsSenderAndTheOwners := by
  intro l p q j hj hr
  simp only [Line.seenBy, List.mem_filter, Bool.or_eq_true, List.any_eq_true, Bool.and_eq_true,
    beq_iff_eq, Bool.not_eq_true', hr, Party.person.injEq]
  constructor
  · rintro ⟨-, ⟨o, ho, ⟨hk, hh⟩, hn⟩ | h⟩
    · exact .inr ⟨o, ho, hk, hh, by simpa using hn⟩
    · exact .inl h.symm
  · rintro (h | ⟨o, ho, hk, hh, hn⟩)
    · exact ⟨hj, .inr h.symm⟩
    · exact ⟨hj, .inl ⟨o, ho, ⟨hk, hh⟩, by simpa using hn⟩⟩

/-- Laws 36, 40. -/
theorem herReceiptCarriesThePointSheWasJudgedAt :
    Machine.Laws.herReceiptCarriesThePointSheWasJudgedAt := by
  intro t base l a p v hw ha
  have hr : actRoot a l.state.started = .person p := by simp [actRoot, hw]
  simp [Line.step, ha, Line.seenBy, List.mem_filter, hr]

/-- Law 36. -/
theorem whatJudgesAWriterIsHersToLearn : Machine.Laws.whatJudgesAWriterIsHersToLearn := by
  intro l a
  rfl

end Machine.Proofs.Laws
