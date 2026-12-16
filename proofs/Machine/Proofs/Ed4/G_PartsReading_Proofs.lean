import Machine.Contract
import Machine.Reached
import Machine.NextAct
import Machine.Laws.G_PartsReading
import Machine.Proofs.Ed4.Reached_Proofs

/-!
# G_PartsReading, run 5, stage 3, tier 1 (sonnet)

Proofs of the statements of `Machine/Laws/G_PartsReading.lean` of the frozen
core (28c5f962), copied from run 4's `Ed3/G_PartsReading_Proofs` and
`..._Proofs2` and mended for edition 4. Through the contract
(`Machine/Contract.lean`): `judge_taken_iff`, `judge_taken_live`,
`judge_taken_backed`, `judge_taken_refusal`, `refusedLive_eq_false_iff`,
`liveWith_iff`, `Backed_iff`, `Backed_starts`, `startBacked_iff`,
`startBacked_payloadOk`, `refuser_none_iff`, `Line.step_state`,
`take_started`.

Proved: every statement of G but the first conjunct of
`aVerdictNeverReadsThroughLayers` (its second conjunct is
`aVerdictNeverReadsThroughLayers_2`; the statement itself is not proved, so it
is not named as a theorem here). Changes of edition 4 met on the way:
`Body.row` has two fields (D5); `:based-on` is an act field the judge does not
read, so `theCodeDoesNotCheckBasedOn` is now short (`judge_wbo`, `answer_wbo`,
`step_wbo`, no congruence); receipts (D12, `mem_receipts_party`); the policy the
judge reads is `(policyFor b s a).atDeploy s` (D1); the see of a replacing row
comes from `startBacked`'s `namingOk`, not `namesHers` (the owners' voices may
pass an act without it, D13); `Item.heldBy` (D6). New: `aReadGivesBasedOnBack`.
-/

namespace Machine.Proofs.Ed4.G_PartsReading

open Machine Machine.Contract Machine.Laws

theorem find_mem {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it ∈ l :=
  List.mem_of_find?_eq_some h

theorem find_id {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it.id = e := by
  have := List.find?_some h
  simpa using this

theorem stood_idsOf (t : Table) (a : Act) (started : List Item) :
    stood (t.idsOf a) started = stood a started := by
  simp [stood, idsOf_standsOn, idsOf_sender]

theorem madeStarts_mem (x : ActId) : ∀ (l : List Start) (i : Nat) (st : Start), st ∈ l →
    ∃ j, ({ st with id := ⟨x, j⟩ } : Start) ∈ madeStarts x i l := by
  intro l
  induction l with
  | nil => intro i st h; cases h
  | cons s rest ih =>
    intro i st h
    rcases List.mem_cons.1 h with rfl | h
    · exact ⟨i, by simp [madeStarts]⟩
    · obtain ⟨j, hj⟩ := ih (i + 1) st h
      exact ⟨j, by simp [madeStarts, hj]⟩

theorem v5_starts (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem taken_start {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {st : Start} (hst : st ∈ a.starts) :
    ∃ j, startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) { st with id := ⟨a.id, j⟩ } (outsideOf Table.v5 b s a)
      (rootsOf Table.v5 b s a) s.line = true := by
  obtain ⟨j, hj⟩ := madeStarts_mem a.id a.starts 0 st hst
  exact ⟨j, Backed_starts (judge_taken_backed h) _ (by rw [v5_starts]; exact hj)⟩

/-! ## The started items of a line only grow -/

theorem step_started_prefix (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    l.state.started <+: (l.step t base a).state.started := by
  rcases Line.step_state t base l a with h | ⟨_, h⟩
  · rw [h]; exact List.prefix_refl _
  · rw [h, take_started]; exact List.prefix_append _ _

theorem foldl_started_prefix (t : Table) (base : BaseRecord) (h : List Act) :
    ∀ (l : Line), l.state.started <+: (h.foldl (Line.step t base) l).state.started := by
  induction h with
  | nil => intro l; exact List.prefix_refl _
  | cons a h ih =>
    intro l
    exact (step_started_prefix t base l a).trans (ih _)

theorem seenByParty_rows_iff (l : Line) (w : Party) (it : Item) :
    it ∈ (l.seenByParty w).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state w it.place = true) := by
  simp [Line.seenByParty, List.mem_filter]

/-! ## Laws 35, 37 -/

theorem aPartIsServedWholeToThoseWhoMaySeeIt :
    Machine.Laws.aPartIsServedWholeToThoseWhoMaySeeIt := by
  refine ⟨?_, ?_, ?_⟩
  · intro b l w it _
    exact seenByParty_rows_iff l w it
  · intro b l p _
    rfl
  · intro b l a w it _ h1 h2
    have h := (seenByParty_rows_iff l w it).1 h1
    exact (seenByParty_rows_iff _ w it).2
      ⟨(step_started_prefix _ b l a).subset h.1, h.2.1, h2⟩

theorem readersWithTheSameClearanceSeeTheSame :
    Machine.Laws.readersWithTheSameClearanceSeeTheSame := by
  intro b l w w' _ h
  refine ⟨?_, ?_⟩
  · show l.state.started.filter (fun it => it.kind == .row && maySee l.state w it.place) =
      l.state.started.filter (fun it => it.kind == .row && maySee l.state w' it.place)
    exact List.filter_congr (fun it _ => by rw [h it.place])
  · intro p q hp hq
    subst hp hq
    simp only [Line.seenBy]
    exact List.filter_congr (fun it _ => by rw [h it.place])

theorem aReadOfAPastPointNeedsSeeNow : Machine.Laws.aReadOfAPastPointNeedsSeeNow := by
  intro base h k p _
  have hpre : (run Table.v5 base {} (h.take k)).state.started <+:
      (run Table.v5 base {} h).state.started := by
    unfold run
    conv => rhs; rw [← List.take_append_drop k h]
    rw [List.foldl_append]
    exact foldl_started_prefix Table.v5 base _ _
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

/-! ## Law 37: what a verdict is given -/

theorem viewOf_rows (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat))
    (rs : List Item) (h : (viewOf t s a agents).rows = some rs) :
    rs = s.started.filter (fun it => it.kind == .row && it.place == a.place) := by
  unfold viewOf at h
  simp only at h
  split at h
  · simp only [Option.some.injEq] at h; exact h.symm
  · cases h

/-! ## Law 38 -/

theorem row_payload {t : Table} {a : Act} {started : List Item} {ended : List Id} {si : SignIns}
    {st : Start} {ln : LineOf} (hk : st.kind = .row) (h : payloadOk t a started ended si st ln = true) :
    ∃ v d, st.payload = .body (.row v d) := by
  cases hp : st.payload with
  | body b =>
    cases b with
    | row v d => exact ⟨v, d, rfl⟩
    | _ => simp [payloadOk, hk, hp] at h
  | names c u => simp [payloadOk, hk, hp] at h

theorem aRowHasThreeStates : Machine.Laws.aRowHasThreeStates := by
  refine ⟨?_, fun v => by cases v <;> simp, fun n m => by simp [RowVal.over, RowVal.shown]⟩
  intro b l a _ hj st hst hk
  obtain ⟨j, hsb⟩ := taken_start hj hst
  exact row_payload (st := { st with id := ⟨a.id, j⟩ }) hk (startBacked_payloadOk hsb)

/-! ## Law 39: without `:replaces` -/

theorem withoutReplacesBothWritesAreKept : Machine.Laws.withoutReplacesBothWritesAreKept := by
  refine ⟨fun m st rows hr => ?_, fun rows r x hr => ?_, fun rows r hr => ?_, ?_⟩
  · unfold Rule.objects
    cases hp : st.payload with
    | names _ _ => rfl
    | body b =>
      cases b with
      | row v d =>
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
  · intro b l p pl sl _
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

/-! ## Law 36, 57 -/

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

/-- The second conjunct of `whatJudgesAWriterIsHersToLearn`, as the law states it. -/
theorem whatJudgesAWriterIsHersToLearn_2 :
    ∀ (b b' : BaseRecord) (l l' : Line) (pl : Place),
      (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
      (ReachedBase Table.v5 b' l' ∨ ReachedLane Table.v5 b' l') →
      l.state.started.filter (fun it => it.kind != .row) =
        l'.state.started.filter (fun it => it.kind != .row) →
      l.hersToLearn Table.v5 pl = l'.hersToLearn Table.v5 pl := by
  intro b b' l l' pl _ _ h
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

/-- After neon (break 18): the base's newest point is the judging point's
policy when the act is judged at the newest point (`b.length ≤ base + 1`). -/
theorem at_length_of_newest (b : BaseRecord) (n : Nat) (h : b.length ≤ n + 1) :
    b.at b.length = b.at n := by
  unfold BaseRecord.at
  rw [show min b.length (b.length - 1) = min n (b.length - 1) by omega]

theorem whatJudgesAWriterIsHersToLearn : Machine.Laws.whatJudgesAWriterIsHersToLearn := by
  refine ⟨fun b l a _ => rfl, whatJudgesAWriterIsHersToLearn_2, ?_, ?_⟩
  · intro b l a _ hle
    have hat := at_length_of_newest b _ hle
    simp only [Line.hersToLearnAt, hat]
    rfl
  · intro b l l' pl hl hl' h
    simp only [Line.hersToLearnAt, whatJudgesAWriterIsHersToLearn_2 b b l l' pl hl hl' h]

theorem reachedOf_take (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place)
    (hne : pl ≠ a.place) : reachedOf (s.take a now root) pl = reachedOf s pl := by
  unfold reachedOf State.take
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

/- Taken out after neon (run 5, stage 4): the statement's words changed
(`R5/sections/G_PartsReading-after-neon.md`); see `G_PartsReading_Proofs3.lean`.
theorem anActHasOnePlace : Machine.Laws.anActHasOnePlace := by
  refine ⟨fun pl => ?_, fun b l a pl _ hne => ?_⟩
  · cases pl <;> simp
  · rcases Line.step_state Table.v5 b l a with h | ⟨_, h⟩
    · rw [h]
    · rw [h]
      exact reachedOf_take _ _ _ _ _ (by rw [idsOf_place]; exact hne)
-/


/-! ## Law 40: receipts -/

theorem step_record (t : Table) (base : BaseRecord) (l : Line) (a : Act) (v : Verdict)
    (h : l.answer t base a = .judged v) :
    (l.step t base a).record = l.record ++
      [⟨t.idsOf a, v, judgingPoint t l.state a,
        actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] := by
  unfold Line.step
  rw [h]

theorem actRoot_of_hers (b : BaseRecord) (s : State) (a : Act) (q : Nat)
    (hw : a.sender.who = .person q ∨ ∃ n, a.sender.who = .agent n ∧
      (b.at (judgingPoint Table.v5 s a).base).agents.find? (·.1 == n) = some (n, q)) :
    actRoot a s.started (b.at (judgingPoint Table.v5 s a).base).agents = .person q := by
  rcases hw with hw | ⟨n, hn, hf⟩
  · simp [actRoot, hw]
  · simp [actRoot, hn, hf]

/-- Law 40 after neon (break 11): an act of an agent the base keeps for nobody
at the judging point is counted to the agent itself (C12). -/
theorem actRoot_of_nobody (b : BaseRecord) (s : State) (a : Act) (n : AgentId)
    (hn : a.sender.who = .agent n)
    (hf : (b.at (judgingPoint Table.v5 s a).base).agents.find? (·.1 == n) = none) :
    actRoot a s.started (b.at (judgingPoint Table.v5 s a).base).agents = .agent n := by
  unfold actRoot
  rw [hn]
  simp only
  rw [hf]

/-
/-- Law 40. The first goal: an act of a person or of an agent the base keeps
for a person. The second (after neon, break 11): an act of an agent the base
keeps for nobody. -/
theorem aReceiptIsReadByItsSenderAndTheOwners :
    Machine.Laws.aReceiptIsReadByItsSenderAndTheOwners := by
  refine ⟨fun b l a v q _ hj hw => ?_, fun b l a v n _ hj hn hf => ?_⟩
  -- the first goal
  have hroot := actRoot_of_hers b l.state a q hw
  have hrec := step_record Table.v5 b l a v hj
  rw [hroot] at hrec
  refine ⟨fun p => ?_, fun w => ?_⟩
  · unfold Line.seenBy
    simp only [hrec, List.mem_filter, List.mem_append, List.mem_singleton, Bool.or_eq_true,
      List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', Party.person.injEq,
      or_true, true_and]
    constructor
    · rintro (⟨x, hx, ⟨hk, hh⟩, hn⟩ | h)
      · exact .inr ⟨x, hx, hk, hh, by simpa using hn⟩
      · exact .inl h.symm
    · rintro (h | ⟨o, ho, hk, hh, hn⟩)
      · exact .inr h.symm
      · exact .inl ⟨o, ho, ⟨hk, hh⟩, by simpa using hn⟩
  · unfold Line.seenByParty
    simp only [hrec, List.mem_filter, List.mem_append, List.mem_singleton, Bool.or_eq_true,
      List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', true_and, or_true,
      idsOf_sender]
    constructor
    · rintro ((⟨x, hx, ⟨hk, hh⟩, hn⟩ | h) | h)
      · exact .inr (.inr ⟨x, hx, hk, hh, by simpa using hn⟩)
      · exact .inr (.inl (by simpa using h.symm))
      · exact .inl h.symm
    · rintro (h | h | ⟨o, ho, hk, hh, hn⟩)
      · exact .inr h.symm
      · exact .inl (.inr (by simpa using h.symm))
      · exact .inl (.inl ⟨o, ho, ⟨hk, hh⟩, by simpa using hn⟩)
  -- the second goal
  have hroot := actRoot_of_nobody b l.state a n hn hf
  have hrec := step_record Table.v5 b l a v hj
  rw [hroot] at hrec
  refine ⟨fun p => ?_, fun w => ?_⟩
  · unfold Line.seenBy
    simp only [hrec, List.mem_filter, List.mem_append, List.mem_singleton, Bool.or_eq_true,
      List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', or_true, true_and,
      reduceCtorEq, or_false]
    constructor
    · rintro ⟨x, hx, ⟨hk, hh⟩, hn⟩
      exact ⟨x, hx, hk, hh, by simpa using hn⟩
    · rintro ⟨o, ho, hk, hh, hn⟩
      exact ⟨o, ho, ⟨hk, hh⟩, by simpa using hn⟩
  · unfold Line.seenByParty
    simp only [hrec, List.mem_filter, List.mem_append, List.mem_singleton, Bool.or_eq_true,
      List.any_eq_true, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', true_and, or_true,
      idsOf_sender, hn]
    constructor
    -- the receipt's root and its sender are both the agent: two equal disjuncts
    · rintro ((⟨x, hx, ⟨hk, hh⟩, hx'⟩ | hw) | hw)
      · exact Or.inr ⟨x, hx, hk, hh, by simpa using hx'⟩
      · exact Or.inl hw.symm
      · exact Or.inl hw.symm
    · rintro (hw | ⟨o, ho, hk, hh, ho'⟩)
      · exact Or.inr hw.symm
      · exact Or.inl (Or.inl ⟨o, ho, ⟨hk, hh⟩, by simpa using ho'⟩)

-/

theorem mem_receipts_party (l : Line) (w : Party) (j : Judged) (hj : j ∈ l.record) :
    j ∈ (l.seenByParty w).receipts ↔
      (w = j.act.sender.who ∨ ((∃ n, j.act.sender.who = .agent n) ∧ j.root = w) ∨
        ∃ o ∈ l.state.started, o.kind = .ownership ∧ o.holder = w ∧ o.id ∉ l.state.ended) := by
  unfold Line.seenByParty
  simp only [List.mem_filter, hj, true_and, Bool.or_eq_true, List.any_eq_true, Bool.and_eq_true,
    beq_iff_eq, Bool.not_eq_true']
  generalize j.act.sender.who = x
  cases x <;> simp [eq_comm, or_comm, and_assoc]
  all_goals (constructor <;> rintro (h | h | h) <;>
    first | exact .inl h | exact .inr (.inl h) | exact .inr (.inr h))

theorem mem_receipts_person (l : Line) (p : Nat) (j : Judged) (hj : j ∈ l.record) :
    j ∈ (l.seenBy p).receipts ↔
      (j.act.sender.who = .person p ∨ ((∃ n, j.act.sender.who = .agent n) ∧ j.root = .person p) ∨
        ∃ o ∈ l.state.started, o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ l.state.ended) := by
  unfold Line.seenBy
  simp only [List.mem_filter, hj, true_and, Bool.or_eq_true, List.any_eq_true, Bool.and_eq_true,
    beq_iff_eq, Bool.not_eq_true']
  generalize j.act.sender.who = x
  cases x <;> simp [eq_comm, or_comm, and_assoc]
  all_goals (constructor <;> rintro (h | h | h) <;>
    first | exact .inl h | exact .inr (.inl h) | exact .inr (.inr h))

theorem root_iff (a : Act) (started : List Item) (agents : List (AgentId × Nat)) (w : Party)
    (O : Prop) :
    (w = a.sender.who ∨ ((∃ n, a.sender.who = .agent n) ∧ actRoot a started agents = w) ∨ O) ↔
      (w = a.sender.who ∨
        (∃ n p, a.sender.who = .agent n ∧ agents.find? (·.1 == n) = some (n, p) ∧ w = .person p) ∨ O) := by
  unfold actRoot
  cases hs : a.sender.who with
  | person q => simp
  | agent n =>
    cases hf : agents.find? (·.1 == n) with
    | none => simp [hf, eq_comm]
    | some pr =>
      obtain ⟨m, p⟩ := pr
      have hm : m = n := by
        have := List.find?_some hf
        simpa using this
      subst hm
      simp [hf, eq_comm]
  | system => simp
  | reaction q => simp
  | everyone => simp

theorem root_iff_person (a : Act) (started : List Item) (agents : List (AgentId × Nat)) (p : Nat)
    (O : Prop) :
    (a.sender.who = .person p ∨
      ((∃ n, a.sender.who = .agent n) ∧ actRoot a started agents = .person p) ∨ O) ↔
      (a.sender.who = .person p ∨
        (∃ n, a.sender.who = .agent n ∧ agents.find? (·.1 == n) = some (n, p)) ∨ O) := by
  unfold actRoot
  cases hs : a.sender.who with
  | person q => simp
  | agent n =>
    cases hf : agents.find? (·.1 == n) with
    | none => simp [hf]
    | some pr =>
      obtain ⟨m, q⟩ := pr
      have hm : m = n := by
        have := List.find?_some hf
        simpa using this
      subst hm
      simp [hf, eq_comm]
  | system => simp
  | reaction q => simp
  | everyone => simp

/-- Law 40 (D12): every receipt of the line after the step, the new one among them. -/
theorem aReceiptIsReadByItsSenderAndTheOwners :
    Machine.Laws.aReceiptIsReadByItsSenderAndTheOwners := by
  intro b l a v _ hj
  have hrec := step_record Table.v5 b l a v hj
  have hmem : (⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a,
      actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents⟩ : Judged) ∈
        (l.step Table.v5 b a).record := by
    rw [hrec]; simp
  refine ⟨actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents, hrec,
    fun w => ?_, fun p => ?_, fun j hj' w => ?_, fun j hj' p => ?_⟩
  · rw [mem_receipts_party _ w _ hmem]
    simp only [idsOf_sender]
    exact root_iff a _ _ w _
  · rw [mem_receipts_person _ p _ hmem]
    simp only [idsOf_sender]
    exact root_iff_person a _ _ p _
  · exact mem_receipts_party _ w j hj'
  · exact mem_receipts_person _ p j hj'

theorem herReceiptCarriesThePointSheWasJudgedAt :
    Machine.Laws.herReceiptCarriesThePointSheWasJudgedAt := by
  intro b l a p v _ hw hj
  have hroot := actRoot_of_hers b l.state a p hw
  have hrec := step_record Table.v5 b l a v hj
  rw [hroot] at hrec
  have hmem : (⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, .person p⟩ : Judged) ∈
      (l.step Table.v5 b a).record := by
    rw [hrec]; simp
  rw [mem_receipts_person _ p _ hmem]
  simp only [idsOf_sender]
  rcases hw with hw | ⟨n, hn, _⟩
  · exact .inl hw
  · exact .inr (.inl ⟨⟨n, hn⟩, by simp⟩)




theorem madeStarts_one (x : ActId) (st : Start) :
    madeStarts x 0 [st] = [{ st with id := itemId x 0 }] := rfl

theorem idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem actRoot_idsOf (t : Table) (a : Act) (started : List Item) (agents : List (AgentId × Nat)) :
    actRoot (t.idsOf a) started agents = actRoot a started agents := by
  unfold actRoot
  rw [idsOf_sender, stood_idsOf]

theorem countFor_idsOf (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat)) :
    countFor t s (t.idsOf a) agents = countFor t s a agents := by
  unfold countFor
  rw [actRoot_idsOf, idsOf_place]

theorem viewOf_idsOf (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat)) :
    viewOf t s (t.idsOf a) agents = viewOf t s a agents := by
  unfold viewOf
  rw [stood_idsOf, idsOf_place, countFor_idsOf]

theorem polOf_eq (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = (policyFor b s a).atDeploy s := by
  unfold polOf nowOf policyFor
  rw [judgingPoint_idsOf]; rfl

theorem siOf_eq (b : BaseRecord) (s : State) (a : Act) :
    siOf Table.v5 b s a = (policyFor b s a).toSignIns.atDeploy s := by
  unfold siOf nowOf policyFor
  rw [judgingPoint_idsOf]; rfl

theorem he_naming : (Table.v5.entry .row).naming = .may := rfl
theorem he_lasts : (Table.v5.entry .row).lasts = .untilReplaced := rfl
theorem he_base : (Table.v5.entry .row).baseOnly = false := rfl

theorem c1 : Table.v5.code.maxAct = 16 := rfl
theorem c2 : Table.v5.code.refuseEmpty = true := rfl
theorem c3 : Table.v5.code.eachStart = true := rfl
theorem c4 : Table.v5.code.rulesBySee = true := rfl
theorem c5 : Table.v5.code.globalByAct = true := rfl

theorem cs_row : codeStarter Table.v5 .row (Table.v5.entry .row).startedBy = .write := by decide

/-- The write that names no row, or the one that names a row of its cell and
stands on a right that sees the part: taken, when no rule objects. The common
core of `aWriteThatNamesNoRowIsTaken` and the second half of
`aStaleWriteIsRefusedByDefault`. -/
theorem write_taken (b : BaseRecord) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat)
    (st : Start) (v : RowVal) (d : Option Nat)
    (hev : a.sender.who ≠ .everyone) (hdep : a.sender.deploy = false)
    (hholder : st.holder = a.sender.who)
    (hopen : openOf s ≠ .closed)
    (hfi : find s.started it.id = some it) (hh : it.holder = a.sender.who)
    (hst : stands s.started s.ended it.id = true)
    (hq : rightNow s.started it (.part n) = some q) (hw : q.write = true)
    (hreach : q.reaches (Table.v5.idsOf a) = true)
    (hsys : a.sender.who ≠ .system) (hre : a.sender.who.isReaction = false) (hc : a.cause = none)
    (hway : a.sender.verifier ∈ (policyFor b s a).ways)
    (hpl : a.place = .part n) (hss : a.starts = [st]) (hse : a.ends = [])
    (hso : a.standsOn = [it.id])
    (hk : st.kind = .row) (hpay : st.payload = .body (.row v d))
    (hslot : st.slot.isSome = true) (hsrc : st.src = some it.id) (hhang : st.hangs = false)
    (hsee : seesPart q = true ∨ st.replaces = none)
    (hnames : namesOk Table.v5.staleInLive s.started a.place
      { st with id := itemId a.id 0 } = true)
    (hnew : ∀ y ∈ s.started, y.id ≠ itemId a.id 0)
    (hcap : ∀ c, (policyFor b s a).cap = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c)
    (hlim : ∀ c, s.limitOf a.place = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c)
    (hruled : ∀ r ∈ rulesOf Table.v5 s a.place,
      r.objects true { st with id := itemId a.id 0 }
        (if seesPart q then some (s.started.filter (fun z => z.kind == .row && z.place == a.place))
         else none) = false)
    (hglob : ∀ r ∈ (policyFor b s a).globalRules,
      r.objects true { st with id := itemId a.id 0 } none = false) :
    judge Table.v5 b s a = .taken := by
  have hkit : it.kind ≠ .row := by
    intro h; simp [rightNow, rightOn, h] at hq
  have hA1 : (Table.v5.idsOf a).starts = [{ st with id := itemId a.id 0 }] := by
    rw [v5_starts, hss]; rfl
  have hA2 : (Table.v5.idsOf a).ends = [] := by rw [idsOf_ends]; exact hse
  have hA3 : (Table.v5.idsOf a).standsOn = [it.id] := by rw [idsOf_standsOn]; exact hso
  have hA4 : (Table.v5.idsOf a).place = .part n := by rw [idsOf_place]; exact hpl
  have hA5 : (Table.v5.idsOf a).sender = a.sender := idsOf_sender _ _
  have hA6 : (Table.v5.idsOf a).cause = none := by rw [idsOf_cause]; exact hc
  have hstood : stood (Table.v5.idsOf a) s.started = [it] := by
    rw [stood_idsOf]; simp [stood, hso, hfi, hh, Item.heldBy]
  have hseeP : (stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart)
      = seesPart q := by
    have : stood a s.started = [it] := by simpa [stood_idsOf] using hstood
    rw [this]; simp [hpl, hq]
  have hvoice : ∀ i ∈ (Table.v5.idsOf a).standsOn, (find s.started i).all (fun it =>
      it.kind != .voice || it.holder == a.sender.who ||
        (match it.payload with
         | .names c _ => c == contentOf (Table.v5.idsOf a)
         | _ => false)) = true := by
    intro i hi
    rw [hA3] at hi
    simp only [List.mem_singleton] at hi
    subst hi
    simp [hfi, hh]
  have hrows : (viewOf Table.v5 s a (policyFor b s a).agents).rows =
      (if seesPart q then some (s.started.filter (fun z => z.kind == .row && z.place == a.place))
       else none) := by
    unfold viewOf
    simp only
    rw [hseeP]
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · rw [refusedLive_eq_false_iff]
    refine ⟨?_, ?_, ?_, ?_⟩
    · rw [liveWith_iff]
      refine ⟨?_, ?_, ?_, ?_, ?_⟩
      · intro x hx
        rw [hA1] at hx
        simp only [List.mem_singleton] at hx
        subst hx
        simp only [List.contains_eq_any_beq, List.any_eq_false, List.mem_map]
        rintro _ ⟨y, hy, rfl⟩
        have := hnew y hy
        simpa using fun h => this h.symm
      · rw [hA1]; rfl
      · intro e he; rw [hA2] at he; cases he
      · intro i hi
        rw [hA3] at hi
        simp only [List.mem_singleton] at hi
        subst hi
        right
        simp [hfi, hst, hkit, hh, hA5]
      · intro x hx
        rw [hA1] at hx
        simp only [List.mem_singleton] at hx
        subst hx
        rw [hA4, ← hpl]
        exact hnames
    · right
      unfold namesHers
      rw [hA1, hstood, hA4]
      simp [hk, hsrc, hfi, seesItem, hh, hA5, hq]
      exact ⟨.inr (by simp [namesSee, hA5, hh]), hsee.symm⟩
    · exact fun i hi => hvoice i (by rw [idsOf_standsOn]; exact hi)
    · intro _ _ e he; rw [hse] at he; cases he
  · unfold backedOk
    rw [Backed_iff]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · unfold placed
      rw [hA1, hA2, hA4]
      simp [hk, Table.v5, Table.v3, Table.entry, Sits.admits]
    · simp [hA5, hev]
    · simp [hA5, hsys]
    · simp [hA5, hre, hdep, siOf_eq, Policy.toSignIns, SignIns.atDeploy]
      exact hway
    · simp [mustSign, hA4]
    · simp [onKeys, hA4]
    · simp [caused, hA6, hA5, hre]
    · simp [hA1, hk]
    · intro x hx
      rw [hA1] at hx
      simp only [List.mem_singleton] at hx
      subst hx
      simp [startBacked_eq, shapeOk, namingOk, payloadOk, starterOk, hstood, hA4, hk, hhang,
        hslot, hsrc, hpay, hq, hw, hreach, hA5, hsys, cs_row, he_naming, he_lasts, he_base,
        hholder, hev]
      exact hsee.symm
    · intro e he; rw [hA2] at he; cases he
  · have hopenF : (openFor Table.v5 s == .closed) = false := by
      apply beq_eq_false_iff_ne.mpr
      unfold openFor; split
      · simp
      · exact hopen
    have hcount : (viewOf Table.v5 s a (policyFor b s a).agents).count =
        countFor Table.v5 s a (policyFor b s a).agents := rfl
    have hlimit : (viewOf Table.v5 s a (policyFor b s a).agents).limit = s.limitOf a.place := rfl
    have hvr : (viewOf Table.v5 s a (policyFor b s a).agents).rules = rulesOf Table.v5 s a.place :=
      rfl
    obtain ⟨sl, hsl⟩ := Option.isSome_iff_exists.1 hslot
    unfold refusal
    rw [viewOf_idsOf, polOf_eq, refuser_none_iff]
    dsimp only [Policy.atDeploy]
    generalize levelAt Table.v5 s (nowOf Table.v5 s a) (Table.v5.idsOf a) = L
    generalize hV : viewOf Table.v5 s a (policyFor b s a).agents = vw at *
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · unfold codeObjects
      simp [oncePerSlot, statesOf, hA1, hA2, hA3, hk, hsl, c1, c2, c3]
    · simp [policyObjects, hA1, hk]
    · simp [closeObjects, hopenF]
    · unfold limitObjects
      rw [hA1, hA4, hcount, hlimit]
      simp only [List.filter_cons, hk, Kind.counted, ↓reduceIte, List.filter_nil, List.length_cons,
        List.length_nil]
      cases hL : s.limitOf a.place <;> cases hC : (policyFor b s a).cap <;>
        simp [limitInForce] <;>
        first
        | (have := hcap _ hC; have := hlim _ hL; omega)
        | (have := hcap _ hC; omega)
        | (have := hlim _ hL; omega)
    · unfold ruleObjects
      rw [hA1]
      have h1 : ∀ r ∈ vw.rules, Rule.objects true r { st with id := itemId a.id 0 } vw.rows =
          false := by
        intro r hr; rw [hrows]; exact hruled r (hvr ▸ hr)
      simp only [List.any_cons, List.any_nil, Bool.or_false, c4, c5, ite_true, hk,
        beq_self_eq_true, Bool.true_and, Bool.and_eq_false_iff, Bool.or_eq_false_iff,
        List.any_eq_false]
      right
      have hg := hglob
      simp only [hk] at h1 hg
      refine ⟨fun r hr => ?_, fun r hr => ?_⟩
      · rw [h1 r hr]; simp
      · rw [hg r hr]; simp


/-! ## Law 39: the write that names no row, and the stale write -/

theorem rules_taken_write (s : State) (a : Act) (st : Start) (R : Option (List Item))
    (hrep : ∀ m, (Rule.stale m).objects true st R = false)
    (hrules : ∀ y ∈ s.started, ∀ r, y.kind = .rule → y.place = a.place →
      isLatest s.started y = true → y.payload = .body (.rule r) →
      r.objects true st R = false) :
    ∀ r ∈ rulesOf Table.v5 s a.place, r.objects true st R = false := by
  intro r hr
  unfold rulesOf at hr
  dsimp only at hr
  have hown : ∀ r ∈ (s.started.filter (fun it =>
      it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf,
      r.objects true st R = false := by
    intro r hr
    obtain ⟨x, hx, hro⟩ := List.mem_filterMap.1 hr
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hx
    have hp : x.payload = .body (.rule r) := by
      unfold ruleOf at hro; split at hro
      · cases hro; assumption
      · cases hro
    exact hrules x hx.1 r hx.2.1.1 hx.2.1.2 hx.2.2 hp
  split at hr
  · rcases List.mem_append.1 hr with hr | hr
    · exact hown r hr
    · simp only [List.mem_singleton] at hr; subst hr; exact hrep _
  · exact hown r hr

theorem aWriteThatNamesNoRowIsTaken : Machine.Laws.aWriteThatNamesNoRowIsTaken := by
  intro b l s a it q n st v d _ hls hopen hfi hh hst hq hw hreach hsys hev hre hc hway hdep hpl hss
    hse hso hk hpay hslot hholder hsrc hhang hrep hnew hcap hlim hrules hglob
  subst hls
  refine write_taken b l.state a it q n st v d hev hdep hholder hopen hfi hh hst hq hw hreach hsys
    hre hc hway hpl hss hse hso hk hpay hslot hsrc hhang (Or.inr hrep) ?_ hnew hcap hlim ?_ hglob
  · simp [namesOk, hrep]
  · apply rules_taken_write
    · intro m
      exact (withoutReplacesBothWritesAreKept.1 m _ _ hrep)
    · exact hrules

theorem foldl_max_ge (ns : List Nat) (k : Nat) : k ≤ ns.foldl max k := by
  induction ns generalizing k with
  | nil => exact Nat.le_refl _
  | cons x xs ih => exact Nat.le_trans (Nat.le_max_left k x) (ih _)

theorem le_foldl_max (ns : List Nat) (k n : Nat) (h : n ∈ ns) : n ≤ ns.foldl max k := by
  induction ns generalizing k with
  | nil => cases h
  | cons x xs ih =>
    rcases List.mem_cons.1 h with rfl | h
    · exact Nat.le_trans (Nat.le_max_right k n) (foldl_max_ge xs _)
    · exact ih _ h

theorem le_maxOf' {ns : List Nat} {n : Nat} (h : n ∈ ns) : n ≤ maxOf ns :=
  le_foldl_max ns 0 n h

theorem forContent_kind (a : Act) (st : Start) : (Start.forContent a st).kind = st.kind := by
  unfold Start.forContent; split <;> rfl

theorem heldBy_holder {it : Item} {w : Party} (h : it.heldBy w = true) :
    (it.holder == w || it.holder == .everyone) = true := by
  unfold Item.heldBy at h
  simp only [Bool.or_eq_true, Bool.and_eq_true] at h ⊢
  rcases h with h | h
  · exact .inl h
  · exact .inr h.1

theorem level_ge3 (s : State) (now : Stamp) (a : Act) (st : Start) (hst : st ∈ a.starts)
    (hk : st.kind = .row) (v : RowVal) (d : Option Nat)
    (hp : st.payload = .body (.row v d)) :
    3 ≤ levelAt Table.v5 s now a := by
  have hrs : restsOnSilence Table.v5 a s.started s.sent now = false := by
    unfold restsOnSilence
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      simp only
      unfold bySilence
      cases hss : startsState a with
      | none => rfl
      | some os' =>
        simp only
        have hl1 : (a.starts.length == 1) = false := by
          cases hl : a.starts with
          | nil => rw [hl] at hst; simp at hst
          | cons x xs =>
            cases xs with
            | nil =>
              rw [hl] at hst
              have hx : st = x := by simpa using hst
              subst hx
              simp [startsState, hl, hk] at hss
            | cons y ys => simp
        simp [hl1]
  have htm : timerOnShape s.started (contentOf a) = false := by
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, y.kind = .row :=
      ⟨bodyAll (Start.inAct a.id (Start.forContent a st)), List.mem_map.2 ⟨st, hst, rfl⟩,
        by simpa [bodyAll, Start.inAct, forContent_kind] using hk⟩
    unfold timerOnShape
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      cases hc : (contentOf a).starts with
      | nil => rfl
      | cons x xs =>
        cases xs with
        | nil =>
          rw [hc] at hy
          have hx : y = x := by simpa using hy
          subst hx
          simp [hyk]
        | cons _ _ => rfl
  have hlev : 3 ≤ a.level Table.v5 s.started := by
    unfold Act.level
    apply le_maxOf'
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hk]
    rfl
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

theorem stale_latest_mem {s : State} {pl : Place}
    (h : ∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = pl →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) :
    Rule.stale .latest ∈ rulesOf Table.v5 s pl := by
  unfold rulesOf
  have hsr : Table.v5.staleIsARule = true := rfl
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
    simp [hsr, hany, show Table.v5.stale = .latest from rfl]

/-- The rules of a place do not object to a row of an act that is taken. -/
theorem rules_pass {b : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v5 b s a = .taken) {st : Start} (hst : st ∈ (Table.v5.idsOf a).starts)
    (hk : st.kind = .row) :
    ∀ r ∈ rulesOf Table.v5 s a.place, r.objects true st
      (viewOf Table.v5 s a (policyFor b s a).agents).rows = false := by
  have hr := judge_taken_refusal hj
  have hbk := judge_taken_backed hj
  obtain ⟨v, d, hp⟩ := row_payload hk (startBacked_payloadOk (Backed_starts hbk st hst))
  unfold refusal at hr
  rw [viewOf_idsOf, polOf_eq, refuser_none_iff] at hr
  dsimp only [Policy.atDeploy] at hr
  have h3 := level_ge3 s (nowOf Table.v5 s a) (Table.v5.idsOf a) st hst hk v d hp
  intro r hr'
  cases ho : r.objects true st (viewOf Table.v5 s a (policyFor b s a).agents).rows with
  | false => rfl
  | true =>
    exfalso
    have h5 := hr.2.2.2.2
    unfold ruleObjects at h5
    have : (decide (3 ≤ levelAt Table.v5 s (nowOf Table.v5 s a) (Table.v5.idsOf a)) &&
        (Table.v5.idsOf a).starts.any (fun st =>
          st.kind == .row &&
            ((viewOf Table.v5 s a (policyFor b s a).agents).rules.any
                (fun r => r.objects Table.v5.code.rulesBySee st
                  (viewOf Table.v5 s a (policyFor b s a).agents).rows) ||
              (policyFor b s a).globalRules.any (fun r =>
                r.objects Table.v5.code.rulesBySee st
                  (if Table.v5.code.globalByAct = true then none
                   else (viewOf Table.v5 s a (policyFor b s a).agents).rows))))) = true := by
      simp only [Bool.and_eq_true, decide_eq_true_eq]
      refine ⟨h3, List.any_eq_true.2 ⟨st, hst, ?_⟩⟩
      simp only [hk, beq_self_eq_true, Bool.true_and, Bool.or_eq_true, c4]
      exact .inl (List.any_eq_true.2 ⟨r, hr', ho⟩)
    rw [h5] at this; cases this

/-- Law 39, first half. -/
theorem aStaleWriteIsRefusedByDefault_1 : ∀ (b : BaseRecord) (l : Line) (a : Act),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest l.state.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((l.state.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x := by
  intro b l a _ hj hrule st hst hk x hx
  obtain ⟨j, hj'⟩ := madeStarts_mem a.id a.starts 0 st hst
  have hst' : ({ st with id := ⟨a.id, j⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [v5_starts]; exact hj'
  have h := rules_pass hj hst' hk _ (stale_latest_mem (pl := a.place) hrule)
  obtain ⟨v, d, hp⟩ := row_payload (st := { st with id := ⟨a.id, j⟩ }) hk
    (startBacked_payloadOk (Backed_starts (judge_taken_backed hj) _ hst'))
  have hp' : st.payload = .body (.row v d) := hp
  unfold Rule.objects at h
  simp only [hp'] at h
  by_cases hm : (stood a l.state.started).any
      (fun it => (rightNow l.state.started it a.place).any seesPart) = true
  · have hv : (viewOf Table.v5 l.state a (policyFor b l.state a).agents).rows =
        some (l.state.started.filter (fun it => it.kind == .row && it.place == a.place)) := by
      simp [viewOf, hm]
    rw [hv] at h
    simp only [Rule.says, hx, staleUnder, bne_eq_false_iff_eq] at h
    simp only [List.filter_filter, Bool.and_comm, Bool.and_left_comm, Bool.and_assoc] at h ⊢
    exact h
  · have hv : (viewOf Table.v5 l.state a (policyFor b l.state a).agents).rows = none := by
      simp [viewOf, hm]
    rw [hv] at h
    simp [Rule.actOnly, Rule.reads, hx] at h

/-- Law 39, second half. -/
theorem aStaleWriteIsRefusedByDefault_2 : ∀ (b : BaseRecord) (l : Line) (s : State) (a : Act)
    (it : Item) (q : Right) (n : Nat) (st : Start) (v : RowVal) (d : Option Nat)
    (x : Id) (m : Stale),
    nextActAt Table.v5 b l a → l.state = s →
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true →
    q.reaches (Table.v5.idsOf a) = true →
    seesPart q = true →
    a.sender.who ≠ .system → a.sender.who ≠ .everyone →
    a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor b s a).ways → a.sender.deploy = false →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d) → st.slot.isSome = true →
    st.holder = a.sender.who →
    st.src = some it.id → st.hangs = false → st.replaces = some x →
    (∃ y, find s.started x = some y ∧ y.kind = .row ∧ y.place = a.place ∧ y.slot = st.slot) →
    (∀ y ∈ s.started, y.id ≠ itemId a.id 0) →
    (∃ ru ∈ s.started, ru.kind = .rule ∧ ru.place = a.place ∧ isLatest s.started ru = true ∧
      ru.payload = .body (.rule (.stale m))) →
    (∀ c, (policyFor b s a).cap = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ c, s.limitOf a.place = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ y ∈ s.started, ∀ r, y.kind = .rule → y.place = a.place →
      isLatest s.started y = true → y.payload = .body (.rule r) →
      r.objects true { st with id := itemId a.id 0 }
        (some (s.started.filter (fun z => z.kind == .row && z.place == a.place))) = false) →
    (∀ r ∈ (policyFor b s a).globalRules,
      r.objects true { st with id := itemId a.id 0 } none = false) →
    judge Table.v5 b s a = .taken := by
  intro b l s a it q n st v d x m _ hls hopen hfi hh hst hq hw hreach hsee hsys hev hre hc hway
    hdep hpl hss hse hso hk hpay hslot hholder hsrc hhang hrep hy hnew hru hcap hlim hrules hglob
  subst hls
  obtain ⟨y, hfy, hyk, hyp, hys⟩ := hy
  refine write_taken b l.state a it q n st v d hev hdep hholder hopen hfi hh hst hq hw hreach hsys
    hre hc hway hpl hss hse hso hk hpay hslot hsrc hhang (Or.inl hsee) ?_ hnew hcap hlim ?_ hglob
  · have e : Table.v5.staleInLive = .never := rfl
    rw [e]
    simp [namesOk, hrep, hfy, hyk, hk, hyp, hys, hslot]
  · obtain ⟨ru, hru1, hruk, hrupl, hrul, hrup⟩ := hru
    have hmem : Rule.stale m ∈ (l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap ruleOf :=
      List.mem_filterMap.2 ⟨ru, by simp [hru1, hruk, hrupl, hrul], by simp [ruleOf, hrup]⟩
    have hany : ((l.state.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest l.state.started it)).filterMap
          ruleOf).any Rule.isStale = true := List.any_eq_true.2 ⟨_, hmem, rfl⟩
    intro r hr
    unfold rulesOf at hr
    simp only [hany, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false] at hr
    obtain ⟨z, hz, hro⟩ := List.mem_filterMap.1 hr
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hz
    have hp : z.payload = .body (.rule r) := by
      unfold ruleOf at hro; split at hro
      · cases hro; assumption
      · cases hro
    simp only [hsee, if_true]
    exact hrules z hz.1 r hz.2.1.1 hz.2.1.2 hz.2.2 hp

/-- Law 39. -/
theorem aStaleWriteIsRefusedByDefault : Machine.Laws.aStaleWriteIsRefusedByDefault :=
  ⟨aStaleWriteIsRefusedByDefault_1, aStaleWriteIsRefusedByDefault_2⟩

/-! ## Law 39: a name is a row of its cell, and needs see -/

theorem mem_stood {a : Act} {started : List Item} {it : Item} (h : it ∈ stood a started) :
    it ∈ started ∧ find started it.id = some it ∧ it.id ∈ a.standsOn ∧
      it.heldBy a.sender.who = true := by
  unfold stood at h
  rw [List.mem_filter, List.mem_filterMap] at h
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := h
  have := find_id hf
  subst this
  exact ⟨find_mem hf, hf, hi, hh⟩

theorem stands_of_taken {b : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v5 b s a = .taken) {i : Id} (hi : i ∈ a.standsOn) {it : Item}
    (hf : find s.started i = some it) : stands s.started s.ended i = true := by
  have := (liveWith_iff.mp (judge_taken_live h)).2.2.2.1 i (by rw [idsOf_standsOn]; exact hi)
  rcases this with h1 | h1
  · simp [hf] at h1
  · simp only [Bool.and_eq_true] at h1; exact h1.1.1

/- Taken out after neon (run 5, stage 4): the statement's words changed; mended
in `G_PartsReading_Proofs3.lean`.
/-- Law 39: not false on the frozen core (C3 is mended: a draft's standing is
not an item of the lane, so it is not among the items she stands on). -/
theorem replacesNamesARowOfItsCellAndNeedsSee :
    Machine.Laws.replacesNamesARowOfItsCellAndNeedsSee := by
  intro b l a _ hj st hst hk x hx
  obtain ⟨j, hj'⟩ := madeStarts_mem a.id a.starts 0 st hst
  have hst' : ({ st with id := ⟨a.id, j⟩ } : Start) ∈ (Table.v5.idsOf a).starts := by
    rw [v5_starts]; exact hj'
  have hlive := liveWith_iff.1 (judge_taken_live hj)
  have hno := hlive.2.2.2.2 _ hst'
  have hsb := Backed_starts (judge_taken_backed hj) _ hst'
  have hnaming := (startBacked_iff.1 hsb).2.2.1
  unfold namingOk at hnaming
  simp only [hk, he_naming] at hnaming
  have hsee : ((stood (Table.v5.idsOf a) l.state.started).any (fun it =>
      (rightNow l.state.started it (Table.v5.idsOf a).place).any seesPart)) = true := by
    simpa [hx] using hnaming
  obtain ⟨it, hit, hs⟩ := List.any_eq_true.1 hsee
  rw [stood_idsOf] at hit
  obtain ⟨him, hfind, hon, hh⟩ := mem_stood hit
  refine ⟨?_, ?_⟩
  · unfold namesOk at hno
    simp only [hx] at hno
    cases hf : find l.state.started x with
    | none => rw [hf] at hno; simp at hno
    | some y =>
      rw [hf] at hno
      simp only [Bool.and_eq_true, beq_iff_eq] at hno
      obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := hno
      exact ⟨y, rfl, h1.trans hk, h2.trans (idsOf_place _ _), h3⟩
  · rw [idsOf_place] at hs
    refine ⟨?_, ?_⟩
    · unfold maySee
      refine List.any_eq_true.2 ⟨it, him, ?_⟩
      simp only [Bool.and_eq_true]
      exact ⟨⟨heldBy_holder hh, hs⟩, stands_of_taken hj hon hfind⟩
    · -- after neon (break 10): the see is read from a right the act names
      cases hr : rightNow l.state.started it a.place with
      | none => rw [hr] at hs; simp at hs
      | some q =>
        rw [hr] at hs
        exact ⟨it.id, hon, it, q, hfind, hh, hr, by simpa using hs⟩
-/

theorem aVerdictNeverReadsThroughLayers_2 :
    ∀ (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat)) (rs : List Item),
      (viewOf t s a agents).rows = some rs →
      rs = s.started.filter (fun it => it.kind == .row && it.place == a.place) :=
  viewOf_rows

/-! ## Law 39 (sixth pass, D5): `:based-on` is outside what the judge reads -/

theorem idsOf_wbo (t : Table) (a : Act) (f : List (Id × Nat)) :
    t.idsOf (a.withBasedOn f) = (t.idsOf a).withBasedOn f := by
  unfold Table.idsOf Act.withBasedOn
  split <;> rfl

/-- The judge reads the act only through projections other than `basedOn`. -/
theorem judge_wbo (t : Table) (b : BaseRecord) (s : State) (a : Act) (f : List (Id × Nat)) :
    judge t b s (a.withBasedOn f) = judge t b s a := by
  unfold judge
  rw [idsOf_wbo]
  generalize t.idsOf a = a'
  rfl

theorem answer_wbo (t : Table) (b : BaseRecord) (l : Line) (a : Act) (f : List (Id × Nat))
    (h : l.held a.id = none) :
    l.answer t b (a.withBasedOn f) = l.answer t b a := by
  have h' : l.held (a.withBasedOn f).id = none := h
  unfold Line.answer
  rw [h, h']
  simp only [judge_wbo]
  rfl

theorem step_wbo (t : Table) (b : BaseRecord) (l : Line) (a : Act) (f : List (Id × Nat))
    (h : l.held a.id = none) :
    (l.step t b (a.withBasedOn f)).state = (l.step t b a).state := by
  have ha := answer_wbo t b l a f h
  unfold Line.step
  rw [ha]
  cases hv : l.answer t b a with
  | judged v =>
    simp only
    rw [idsOf_wbo]
    generalize t.idsOf a = a'
    rfl
  | _ => rfl

/-- Law 39 (sixth pass), through the contract: no, by the definitions of the line
and the judge, which name no `basedOn`. -/
theorem theCodeDoesNotCheckBasedOn : Machine.Laws.theCodeDoesNotCheckBasedOn := by
  intro b l a f _
  exact ⟨judge_wbo _ _ _ _ _, fun h => ⟨answer_wbo _ _ _ _ _ h, step_wbo _ _ _ _ _ h⟩⟩

theorem idsOf_id' (t : Table) (a : Act) : (t.idsOf a).id = a.id := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_basedOn (t : Table) (a : Act) : (t.idsOf a).basedOn = a.basedOn := by
  unfold Table.idsOf; split <;> rfl

/-- Law 39 (sixth pass, break 6): the record keeps every act with its `:based-on`,
and its sender reads it back. -/
theorem aReadGivesBasedOnBack : Machine.Laws.aReadGivesBasedOnBack := by
  intro b l a v _ hj
  have hrec := step_record Table.v5 b l a v hj
  have hmem : (⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a,
      actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents⟩ : Judged) ∈
        (l.step Table.v5 b a).record := by
    rw [hrec]; simp
  refine ⟨⟨_, (mem_receipts_party _ a.sender.who _ hmem).2 (.inl ?_), idsOf_id' _ _, rfl,
    idsOf_basedOn _ _⟩, fun j hjr => ?_⟩
  · show a.sender.who = (Table.v5.idsOf a).sender.who
    rw [idsOf_sender]
  · have hj2 : j ∈ (l.step Table.v5 b a).record := by
      rw [hrec]; exact List.mem_append_left _ hjr
    exact (mem_receipts_party _ _ j hj2).2 (.inl rfl)

end Machine.Proofs.Ed4.G_PartsReading
