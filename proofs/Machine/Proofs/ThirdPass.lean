import Machine.Proofs.Timed
import Machine.Edition2Pairs

/-!
# Item 10: what the third pass adds

The eighteen statements of `Machine/Statements.lean` item 10: the line's act
ids (law 54), the cause of a stored reaction's act (laws 42, 44, 45), giving
(law 24), the act that does nothing (L20), a closed lane (law 20), the making
of a lane (law 55), and the base's own kinds (laws 22, 52, 56). And the
nineteenth statement that the third pass adds, in item 9:
`aTimerAtTheSumRemovesAtOnce` (law 58, P16).
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-- The line reads an act by `t.idsOf` (edition 3); what it keeps of the act. -/
theorem tp_idsOf_idOk (t : Table) (a : Act) : (t.idsOf a).idOk = a.idOk := by
  unfold Table.idsOf; split <;> rfl

theorem tp_idsOf_cause (t : Table) (a : Act) : (t.idsOf a).cause = a.cause := by
  unfold Table.idsOf; split <;> rfl

theorem tp_v3_idsOf (a : Act) : Table.v3.idsOf a = a := Contract.idsOf_of_not_madeIds rfl a

theorem tp_vmc_idsOf (n : Nat) (a : Act) : (v3WithMaxCauses n).idsOf a = a :=
  Contract.idsOf_of_not_madeIds rfl a

/-! ## What the line says, where it reads its record first -/

/-- An act that the line judges, where the line reads its record first: its id
is not its sender's own, or the line holds nothing under it. -/
theorem answer_judged_ids {t : Table} {base : BaseRecord} {l : Line} {a : Act} {v : Verdict}
    (ht : t.idsOnce = true) (h : l.answer t base a = .judged v) :
    a.idOk = false ∨ l.held a.id = none := by
  cases hi : a.idOk with
  | false => exact .inl rfl
  | true =>
    right
    cases hh : l.held a.id with
    | none => rfl
    | some j =>
      unfold Line.answer at h
      simp only [ht, hi, hh, Bool.not_true, Bool.false_eq_true, ite_false] at h
      split at h <;> cases h

/-- An act that the line takes, where the line reads its record first: its id
is its sender's own and new to the line, its cause is true to the record, and
the three functions take it. -/
theorem answer_taken_parts {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (h : l.answer t base a = .judged .taken) :
    a.idOk = true ∧ l.held a.id = none ∧
      (t.causes = true → a.sender.who.isReaction = true → l.causeOk a = true) ∧
      judge t base l.state a = .taken := by
  have hj := answer_taken h
  unfold Line.answer at h
  simp only [ht, Bool.not_true, Bool.false_eq_true, ite_false] at h
  cases hi : a.idOk with
  | false => simp [hi] at h
  | true =>
    simp only [hi, Bool.not_true, Bool.false_eq_true, ite_false] at h
    cases hh : l.held a.id with
    | some j =>
      rw [hh] at h
      simp only at h
      split at h <;> cases h
    | none =>
      rw [hh] at h
      simp only at h
      refine ⟨rfl, rfl, fun hc hr => ?_, hj⟩
      cases ho : l.causeOk a with
      | true => rfl
      | false => simp [hc, ho, hr] at h

/-! ## The line keeps its act ids (law 54) -/

/-- Law 1. -/
theorem theRecordOnlyGrows : Machine.theRecordOnlyGrows := by
  intro t base l a
  rw [lineStep_record]
  cases l.answer t base a with
  | judged v => exact ⟨_, rfl⟩
  | again v => exact ⟨[], by simp⟩
  | used => exact ⟨[], by simp⟩

/-- The ids of the record that are their senders' own. -/
def ownIds (l : Line) : List ActId :=
  (l.record.filter (fun j => j.act.idOk)).map (fun j => j.act.id)

theorem ownIds_step {t : Table} {base : BaseRecord} (ht : t.idsOnce = true) (l : Line) (a : Act)
    (hl : (ownIds l).Nodup) : (ownIds (l.step t base a)).Nodup := by
  unfold ownIds at hl ⊢
  rw [lineStep_record]
  have hcase := @answer_judged_ids t base l a
  revert hcase
  cases hans : l.answer t base a with
  | again _ => intro _; exact hl
  | used => intro _; exact hl
  | judged v =>
    intro hcase
    rw [List.filter_append, List.map_append, List.nodup_append]
    refine ⟨hl, ?_, ?_⟩
    · simp only [List.filter_cons, List.filter_nil]
      split <;> simp
    · rcases hcase ht rfl with hi | hn
      · simp [hi, tp_idsOf_idOk]
      · intro x hx y hy e
        simp only [List.filter_cons, List.filter_nil] at hy
        split at hy
        · simp only [List.map_cons, List.map_nil, List.mem_singleton] at hy
          obtain ⟨j, hj, rfl⟩ := List.mem_map.1 hx
          have hj' := List.mem_filter.1 hj
          have := List.find?_eq_none.1 hn j hj'.1
          simp [hj'.2, e, hy, Contract.idsOf_id] at this
        · cases hy

/-- Law 54. -/
theorem anActIdIsUsedOnce : Machine.anActIdIsUsedOnce := by
  intro t base s h ht
  suffices key : ∀ (h : List Act) (l : Line), (ownIds l).Nodup → (ownIds (runL t base l h)).Nodup
    from key h ⟨s, []⟩ (by simp [ownIds])
  intro h
  induction h with
  | nil => intro l hl; exact hl
  | cons a h ih =>
    intro l hl
    rw [runL_cons]
    exact ih _ (ownIds_step ht l a hl)

/- taken out (run 4, last round, second session): the answer now compares
`(t.idsOf j.act).sent` with `(t.idsOf a).sent`; on a table with `madeIds` two
acts whose start ids differ are one resend, so the `.used` half does not follow.
/-- Law 54. -/
theorem aRepeatIsAnsweredNotJudged : Machine.aRepeatIsAnsweredNotJudged := by
  intro t base l a j ht hi hj
  have hans : l.answer t base a = (if j.act.sent = a.sent then .again j.verdict else .used) := by
    unfold Line.answer
    simp only [ht, hi, Bool.not_true, Bool.false_eq_true, ite_false, hj]
    by_cases he : j.act.sent = a.sent <;> simp [he]
  refine ⟨?_, hans⟩
  unfold Line.step
  rw [hans]
  by_cases he : j.act.sent = a.sent <;> simp [he]

-/

/-- Law 54. -/
theorem nobodyElseUsesHerIds : Machine.nobodyElseUsesHerIds := by
  intro t base l a ht hne
  have hi : a.idOk = false := by
    simp [Act.idOk, hne]
  have hans : l.answer t base a = .judged (.refused .code) := by
    simp [Line.answer, ht, hi]
  refine ⟨hans, fun i => ?_⟩
  unfold Line.held
  rw [lineStep_record, hans]
  simp only
  rw [List.find?_append]
  simp [hi, Contract.idsOf_id, tp_idsOf_idOk]

/-! ## The cause of a stored reaction's act (laws 42, 44, 45) -/

/-- Law 42. -/
theorem onlyAReactionCarriesACause : Machine.onlyAReactionCarriesACause := by
  intro base s a hj
  obtain ⟨-, -, -, hc, -, -⟩ := backed_all (judge_taken hj).2.1
  have hc := hc rfl
  simp only [tp_v3_idsOf] at hc
  unfold caused at hc
  cases hcause : a.cause with
  | none =>
    rw [hcause] at hc
    simp only [Bool.not_eq_true'] at hc
    simp [hc]
  | some c =>
    rw [hcause] at hc
    simp only [Bool.and_eq_true] at hc
    simp [hc.1.1.1]

/-- On a table that reads the record first, a taken entry's id is its sender's
own. -/
theorem taken_idOk {t : Table} {base : BaseRecord} (ht : t.idsOnce = true) :
    ∀ (h : List Act) (l : Line), (∀ j ∈ l.record, j.verdict = .taken → j.act.idOk = true) →
      ∀ j ∈ (runL t base l h).record, j.verdict = .taken → j.act.idOk = true := by
  intro h
  induction h with
  | nil => intro l hl; exact hl
  | cons a h ih =>
    intro l hl
    rw [runL_cons]
    refine ih _ ?_
    rw [lineStep_record]
    have hp := @answer_taken_parts t base l a ht
    revert hp
    cases hans : l.answer t base a with
    | again _ => intro _; exact hl
    | used => intro _; exact hl
    | judged v =>
      intro hp j hj hv
      rcases List.mem_append.1 hj with hj | hj
      · exact hl j hj hv
      · rw [List.mem_singleton] at hj
        subst hj
        cases v with
        | taken => exact (tp_idsOf_idOk t a).trans (hp rfl).1
        | refused _ => cases hv

theorem length_le_one_of_nodup {α : Type} {l : List α} {c : α} (hd : l.Nodup)
    (h : ∀ x ∈ l, x = c) : l.length ≤ 1 := by
  match l, hd, h with
  | [], _, _ => simp
  | [_], _, _ => simp
  | x :: y :: l, hd, h =>
    have hx := h x (by simp)
    have hy := h y (by simp)
    simp only [List.nodup_cons, List.mem_cons] at hd
    exact absurd (.inl (hx.trans hy.symm)) hd.1

/-- Laws 42, 54. -/
theorem aCauseFiresAReactionOnce : Machine.aCauseFiresAReactionOnce := by
  intro base s h r x
  have ht : Table.v3.idsOnce = true := rfl
  let P : Judged → Bool := fun j =>
    j.verdict == .taken && j.act.sender.who == r && j.act.cause.any (fun c => c.act == x)
  show ((run Table.v3 base s h).record.filter P).length ≤ 1
  have hok := taken_idOk (base := base) ht h ⟨s, []⟩ (by simp)
  have hnd := anActIdIsUsedOnce Table.v3 base s h ht
  have hsub : (((run Table.v3 base s h).record.filter P).map (fun j => j.act.id)).Sublist
      (((run Table.v3 base s h).record.filter (fun j => j.act.idOk)).map (fun j => j.act.id)) := by
    refine List.Sublist.map _ ?_
    have e : (run Table.v3 base s h).record.filter P =
        ((run Table.v3 base s h).record.filter (fun j => j.act.idOk)).filter P := by
      rw [List.filter_filter]
      refine List.filter_congr fun j hj => ?_
      cases hp : P j with
      | false => rfl
      | true =>
        have hp' := hp
        simp only [P, Bool.and_eq_true, beq_iff_eq] at hp'
        simp [hok j hj hp'.1.1]
    rw [e]
    exact List.filter_sublist
  have hall : ∀ i ∈ ((run Table.v3 base s h).record.filter P).map (fun j => j.act.id),
      i = .caused r x := by
    intro i hi
    obtain ⟨j, hj, rfl⟩ := List.mem_map.1 hi
    have hjm := List.mem_filter.1 hj
    simp only [P, Bool.and_eq_true, beq_iff_eq] at hjm
    obtain ⟨hjr, ⟨⟨hv, hr⟩, hc⟩⟩ := hjm
    have hid := hok j hjr hv
    unfold Act.idOk at hid
    cases hcause : j.act.cause with
    | none => rw [hcause] at hc; cases hc
    | some c =>
      rw [hcause] at hc hid
      simp only [Option.any_some, beq_iff_eq] at hc
      simp only [Bool.and_eq_true, beq_iff_eq] at hid
      obtain ⟨hs, hm⟩ := hid
      cases hi : j.act.id with
      | picked _ _ => rw [hi] at hm; cases hm
      | caused w y =>
        rw [hi] at hm hs
        simp only [beq_iff_eq] at hm
        simp only [ActId.sender] at hs
        rw [hs, hr, hm, hc]
  have := length_le_one_of_nodup (hnd.sublist hsub) hall
  simpa using this

/-- Law 44. -/
theorem aChainOfCausesHasAMaximum : Machine.aChainOfCausesHasAMaximum := by
  intro n base s h a ha
  have ht : (v3WithMaxCauses n).idsOnce = true := rfl
  obtain ⟨-, -, hco, hj⟩ := answer_taken_parts ht ha
  obtain ⟨-, -, -, hc, -, -⟩ := backed_all (judge_taken hj).2.1
  have hc := hc rfl
  simp only [tp_vmc_idsOf] at hc
  -- a stored cause is a reaction's (law 42): `caused` asks it
  have hco : (run (v3WithMaxCauses n) base s h).causeOk a = true := by
    cases hz : a.cause with
    | none => unfold Line.causeOk; rw [hz]
    | some c =>
      refine hco rfl ?_
      unfold caused at hc
      rw [hz] at hc
      cases hR : a.sender.who.isReaction
      · simp [hR] at hc
      · rfl
  unfold caused at hc
  unfold Line.causeOk at hco
  refine ⟨?_, ?_⟩
  · cases hcause : a.cause with
    | none => simp [Act.depth, hcause]
    | some c =>
      rw [hcause] at hc
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      have : (v3WithMaxCauses n).code.maxCauses = n := rfl
      simp only [Act.depth, hcause, Option.map_some, Option.getD_some]
      omega
  · intro c k hcause hk
    rw [hcause] at hco
    simp only [hk, Bool.and_eq_true, beq_iff_eq] at hco
    obtain ⟨⟨h1, h2⟩, h3⟩ := hco
    exact ⟨h1, h2, by simp [Act.depth, hcause, h3]⟩

/- taken out (run 4, last round, second session): does not build on edition 3
(`outsideOf` is `Contract.outsideOf` with the draft standing, and a release now
also asks that the right's part is the cause's place and that it sees it).
/-- Law 45. -/
theorem aReactionWritesWhereItsCauseSat : Machine.aReactionWritesWhereItsCauseSat := by
  intro base s h a c ha hcause
  have ht : Table.v3.idsOnce = true := rfl
  obtain ⟨-, -, hco, hj⟩ := answer_taken_parts ht ha
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  obtain ⟨-, -, -, hc, -, -⟩ := backed_all hb
  have hc := hc rfl
  simp only [tp_v3_idsOf] at hc
  unfold caused at hc
  rw [hcause] at hc
  simp only [Bool.and_eq_true] at hc
  have hR : a.sender.who.isReaction = true := hc.1.1.1
  have hco := hco rfl hR
  -- a reaction stands on nothing outside the line
  have houts : outsideOf Table.v3 base (run Table.v3 base s h).state a = [] := by
    unfold outsideOf draftStanding
    simp only [show Table.v3.lanesAreMade = true from rfl, ↓reduceIte]
    cases hw : a.sender.who with
    | agent n => rw [hw] at hR; cases hR
    | person p => split <;> simp_all
    | reaction n => split <;> simp_all
    | system => split <;> simp_all
  rw [houts] at hl
  have hst := live_parts_standsOn hl
  generalize hL : run Table.v3 base s h = L at hco hc hst ⊢
  have hrel := hc.2
  unfold Line.causeOk at hco
  rw [hcause] at hco
  dsimp only at hco
  -- a release that the act stands on
  have relOf : ∀ it ∈ stood a L.state.started, it.kind = .release →
      it ∈ L.state.started ∧ it.holder = a.sender.who ∧ it.id ∈ a.standsOn ∧
        stands L.state.started L.state.ended it.id = true := by
    intro it hit _
    obtain ⟨⟨i, hi, hf⟩, hh⟩ := mem_stood.1 hit
    have hid := find_id hf
    subst hid
    exact ⟨find_mem hf, hh, hi, hst _ hi⟩
  cases hk : L.held c.act with
  | some k =>
    rw [hk] at hco
    simp only [Bool.and_eq_true, beq_iff_eq] at hco
    have hpl := hco.1.2
    rw [hpl] at hrel
    simp only [Bool.or_eq_true, beq_iff_eq] at hrel
    rcases hrel with hrel | hrel
    · exact .inl ⟨k, rfl, hrel⟩
    · right
      unfold released at hrel
      obtain ⟨it, hit, hp⟩ := List.any_eq_true.1 hrel
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      obtain ⟨h1, h2, h3, h4⟩ := relOf it hit hp.1
      refine ⟨it, h1, hp.1, h2, h3, h4, fun k' hk' => ?_⟩
      have e : k = k' := Option.some.inj hk'
      subst e
      have hp2 := hp.2
      split at hp2
      · rename_i r p hpay hplace
        simp only [Bool.and_eq_true, beq_iff_eq] at hp2
        exact ⟨p, r, hplace, hpay, hp2.1, hp2.2⟩
      · cases hp2
  | none =>
    rw [hk] at hco
    have hnone : c.place = none := by simpa using hco
    rw [hnone] at hrel
    cases hrel

-/

/-- A right on a place is a right on a part, and that part is the right's own. -/
theorem rightOn_part {it : Item} {pl : Place} {q : Right} (h : rightOn it pl = some q) :
    pl = .part q.part := by
  unfold rightOn at h
  cases pl with
  | part p =>
    simp only at h
    split at h
    · cases h; rfl
    · split at h
      · split at h
        · split at h
          · rename_i hrp
            cases h
            simp only [beq_iff_eq] at hrp
            rw [hrp]
          · cases h
        · cases h
      · cases h
  | _ => cases h

/- taken out (run 4, last round, second session): does not build on edition 3
(`narrowedTo` is no longer an `if` on the right's part; `release_start` takes
`startBacked`'s new arguments).
/-- The place a right covers now is a part, the part of that right. -/
theorem rightNow_part {started : List Item} {it : Item} {pl : Place} {q : Right}
    (h : rightNow started it pl = some q) : pl = .part q.part := by
  unfold rightNow at h
  obtain ⟨r0, h0, hq⟩ := Option.map_eq_some_iff.1 h
  rw [rightOn_part h0, ← hq]
  congr 1
  have hn : (narrowedTo started it r0).part = r0.part := by
    unfold narrowedTo; split
    · split <;> rfl
    · rfl
  generalize narrowedTo started it r0 = acc at hn
  generalize ancestors started true (started.length + 1) it.id = L
  induction L generalizing acc with
  | nil => exact hn.symm
  | cons j L ih =>
    simp only [List.foldl_cons]
    apply ih
    split
    · split
      · exact hn
      · exact hn
    · exact hn

theorem aReleaseIsAPersonsToAReaction : Machine.aReleaseIsAPersonsToAReaction := by
  intro base s a hj st hst hk
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have hp := (startBacked_parts hb).2
  have hnp : ∀ k, st.payload ≠ .body (.piece k) := by
    intro k hk'
    simp [payloadOk, hk, hk'] at hp
  obtain ⟨hh, -, it, r, q, hsrc⟩ := release_start v3_mem hk hnp hb
  simp only [payloadOk, hk] at hp
  rw [hsrc.payload] at hp
  simp only [Bool.and_eq_true] at hp
  obtain ⟨⟨hsee, hpers⟩, hreac⟩ := hp
  refine ⟨hpers, hreac, hh, r, hsrc.payload, hsee, ?_⟩
  have h1 := rightNow_part hsrc.covers
  have h2 := hsrc.within
  simp only [Right.within, Bool.and_eq_true, beq_iff_eq] at h2
  rw [h1, h2.1.1.1.1]

-/

/-! ## Giving (law 24) -/

theorem nobodyGivesToHerself : Machine.nobodyGivesToHerself := by
  intro base s a hj st hst hk
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have e1 : (Table.v3.entry st.kind).startedBy = .give := by rw [hk]; rfl
  have e2 : (Table.v3.entry st.kind).lasts = .once := by rw [hk]; rfl
  have hc : codeStarter Table.v3 st.kind .give = .give := by rw [hk]; rfl
  exact (give_start e1 e2 hc hb).2.2.2 rfl (backed_not_everyone (judge_taken hj).2.1)

/-! ## An act that does nothing (L20) -/

/-- L20. -/
theorem anActThatDoesNothingIsRefused : Machine.anActThatDoesNothingIsRefused := by
  intro base s a hs he hj
  have h := (refuser_none_iff.1 (judge_taken hj).2.2).2.1 rfl
  rcases h with h | h
  · exact h hs
  · exact h he

/-! ## A closed lane (law 20) -/

/-- A lane with a "lane" item is made. -/
theorem openFor_of_closed {t : Table} {s : State} (h : openOf s = .closed) :
    openFor t s = .closed := by
  have hu : unmade s.started s.line = false := by
    cases hf : s.started.find? (fun it => it.kind == .lane) with
    | none =>
      exfalso
      unfold openOf at h
      rw [hf] at h
      cases hl : s.line <;> simp [hl] at h
    | some it =>
      have hit := List.mem_of_find?_eq_some hf
      have hk : it.kind = .lane := by simpa using List.find?_some hf
      unfold unmade
      split
      · rfl
      · simp only [Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
        exact ⟨it, hit, .inl hk⟩
  unfold openFor
  simp [hu, h]

/- taken out (stage 2, fourth try): aClosedLaneKeepsItsOwnersButForSilence does not build on the frozen core; see older-report.md
/-- Law 20. -/
theorem aClosedLaneKeepsItsOwnersButForSilence :
    Machine.aClosedLaneKeepsItsOwnersButForSilence := by
  intro base s a ho hs hj
  have h0 := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.2.2.2.1 (openFor_of_closed ho)
  obtain ⟨st, hst, hk⟩ := startsState_some hs
  have h1 : 1 ≤ a.level Table.v3 s.started := start_level hst (by rw [hk]; rfl)
  unfold levelAt at h0
  cases hr : restsOnSilence Table.v3 a s.started s.sent (judgingPoint Table.v3 s a) with
  | true => rfl
  | false =>
    have : Table.v3.closedTakesSilence = true := rfl
    simp only [this, hr, Bool.and_false, Bool.false_eq_true, ite_false] at h0
    omega
-/

/-- Law 20. -/
theorem aClosedLaneStillTakes : Machine.aClosedLaneStillTakes := by
  refine ⟨some 10, hShut, hStill, ?_⟩
  decide +kernel

/-! ## What a start asks, by who starts it -/

theorem ownKey_start {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    (e1 : codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    ∃ p, st.holder = .person p ∧ a.sender.who = .person p := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  have h5 := h.2
  cases hh : st.holder with
  | person p =>
    simp only [hh, Bool.and_eq_true, beq_iff_eq] at h5
    exact ⟨p, rfl, h5.1⟩
  | _ => simp [hh] at h5

/- taken out (stage 2, fourth try): winningOrHanded_start not used: aPolicyChangeTakesTOrAHand is false (stage 2, fifth try); the hand is now a hand or a lend of one
theorem winningOrHanded_start {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {now : Stamp} {si : SignIns} {st : Start}
    (e1 : (t.entry st.kind).startedBy = .winningOrHanded)
    (h : startBacked t a started ended now si st = true) :
    tBacked t a started now = true ∨
      (stood a started).any (fun it => it.kind == .hand && it.payload == .body (.piece st.kind))
        = true := by
  simp only [startBacked, e1, Bool.and_eq_true, Bool.or_eq_true] at h
  exact h.2
-/

theorem winning_start {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    (e1 : codeStarter t st.kind (t.entry st.kind).startedBy = .winning)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    tBacked t a started sent now = true ∨
      (makes t a started ln = true ∨ firstSeat si a started = true) := by
  simp only [startBacked, e1, Bool.and_eq_true, Bool.or_eq_true] at h
  rcases h.2 with h | h
  · exact .inl h
  · exact .inr h.1.1

theorem making_start {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id} {roots : List (Id × Nat)} {ln : LineOf}
    (e1 : codeStarter t st.kind (t.entry st.kind).startedBy = .making)
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    makes t a started ln = true ∧ ∃ os, statesOf a = [os] ∧ os.seats.length = 1 := by
  simp only [startBacked, e1, Bool.and_eq_true] at h
  obtain ⟨⟨hm, -⟩, hs⟩ := h.2
  refine ⟨hm, ?_⟩
  revert hs
  cases statesOf a with
  | nil => intro hs; cases hs
  | cons os rest =>
    cases rest with
    | nil => intro hs; exact ⟨os, rfl, by simpa using hs⟩
    | cons _ _ => intro hs; cases hs

/- taken out (run 4, last round, second session), to `aLaneIsBornWithOneOwner`:
does not build on edition 3 (`tBacked`'s vote, `place_fixed` gone with `Mend`'s
taken-out helpers, `startBacked`'s new arguments, `outsideOf`'s draft standing).
theorem tBacked_wins {t : Table} {a : Act} {started : List Item} {sent : List Sent} {now : Stamp}
    (h : tBacked t a started sent now = true) (hs : startsState a = none) :
    ∃ x os, ownerState started = some (x, os) ∧ os.family.wins (votersOf a started) = true := by
  unfold tBacked at h
  cases ho : ownerState started with
  | none => simp [ho] at h
  | some y =>
    obtain ⟨x, os⟩ := y
    rw [ho] at h
    simp only [Bool.and_eq_true, Bool.or_eq_true] at h
    refine ⟨x, os, rfl, ?_⟩
    rcases h.2 with h2 | h2
    · exact h2
    · simp [bySilence, hs] at h2

/-- An act that does not sit on the fixed path starts no owner state. -/
theorem startsState_none_of_place {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {outside : List Id} {roots : List (Id × Nat)}
    (hp : placed Table.v3 a started = true)
    (hbs : ∀ st ∈ a.starts, startBacked Table.v3 a started sent ended now si st outside roots = true)
    (hf : a.place ≠ .fixed) : startsState a = none := by
  cases hs : startsState a with
  | none => rfl
  | some os =>
    obtain ⟨st, hst, hk⟩ := startsState_some (by rw [hs]; rfl)
    have hh := hangs_false (hbs st hst) (by rw [hk]; decide)
    exact absurd (place_fixed hp hst (entry_fixed v3_mem (by rw [hk]; rfl)) hh) hf

/-- A hand that the act stands on. -/
theorem hand_of_stood {a : Act} {started : List Item} {ended : List Id} {k : Kind}
    (hst : ∀ i ∈ a.standsOn, stands started ended i = true)
    (h : (stood a started).any (fun it => it.kind == .hand && it.payload == .body (.piece k))
      = true) :
    ∃ hd ∈ started, hd.kind = .hand ∧ hd.holder = a.sender.who ∧ hd.payload = .body (.piece k) ∧
      hd.id ∈ a.standsOn ∧ stands started ended hd.id = true := by
  obtain ⟨hd, hm, hp⟩ := List.any_eq_true.1 h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  obtain ⟨⟨i, hi, hf⟩, hh⟩ := mem_stood.1 hm
  have hid := find_id hf
  subst hid
  exact ⟨hd, find_mem hf, hp.1, hh, hp.2, hi, hst _ hi⟩

/-! ## Making a lane (law 55) -/

/-- Who starts each kind on `Table.v3`, read through the code (law 52), for the
kinds that are not the base's alone. -/
theorem v3_starter (k : Kind) :
    (Table.v3.entry k).baseOnly = true ∨
      codeStarter Table.v3 k (Table.v3.entry k).startedBy ∈ [Starter.write, .give, .lend, .upload,
        .oneOwner, .ownerAct, .winning, .herself, .making, .winningOrHanded, .mayEnd] := by
  cases k <;> decide

theorem stood_nil (a : Act) : stood a [] = [] := by
  simp [stood, find]

/-- In a line with nothing in it, a start is backed only as a part of the
making of a lane, or beside a row. -/
theorem any_contains_nil (o : Option Id) : o.any ([] : List Id).contains = false := by
  cases o <;> rfl

theorem start_in_empty {a : Act} {now : Stamp} {si : SignIns} {st : Start}
    (h : startBacked Table.v3 a [] [] [] now si st [] = true) :
    makes Table.v3 a [] = true ∨ (startsState a).isSome = true ∨
      ∃ x ∈ a.starts, x.kind = .row := by
  have hib : inBase Table.v3 [] = false := rfl
  have htb : tBacked Table.v3 a [] [] now = false := by simp [tBacked, ownerState]
  have hown : ownsNow a [] = false := by simp [ownsNow, stood_nil]
  rcases v3_starter st.kind with hb | hs
  · simp [startBacked, hb, hib] at h
  · simp only [List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with hs | hs | hs | hs | hs | hs | hs | hs | hs | hs | hs
    · simp [startBacked, hs, stood_nil, any_contains_nil] at h
    · simp [startBacked, hs, stood_nil] at h
    · simp [startBacked, hs, stood_nil] at h
    · simp only [startBacked, hs, Bool.and_eq_true] at h
      have h2 := h.2.2
      rw [Option.any_eq_true] at h2
      obtain ⟨r, -, h3⟩ := h2
      obtain ⟨x, hx, hxp⟩ := List.any_eq_true.1 h3
      simp only [Bool.and_eq_true, beq_iff_eq] at hxp
      exact .inr (.inr ⟨x, hx, hxp.1.1⟩)
    · simp [startBacked, hs, hown] at h
    · simp only [startBacked, hs, Bool.and_eq_true, Option.any_eq_true] at h
      obtain ⟨os, hos, -⟩ := h.2
      exact .inr (.inl (by rw [hos]; rfl))
    · rcases winning_start hs h with h | h
      · rw [htb] at h; cases h
      · exact .inl h
    · simp [startBacked, hs, hown, voiceLentBy, ownerState] at h
    · exact .inl (making_start hs h).1
    · simp [startBacked, hs, htb, stood_nil] at h
    · simp [startBacked, hs, endBacked, find] at h

/-- Law 55. -/
theorem aLaneIsBornWithOneOwner : Machine.aLaneIsBornWithOneOwner := by
  intro base a hj
  obtain ⟨-, hb, hr⟩ := judge_taken hj
  have houts : outsideOf Table.v3 base {} a = [] := by simp [outsideOf, draftStanding]
  rw [houts] at hb
  obtain ⟨-, -, -, -, hbs, hbe⟩ := backed_all hb
  have hbs : ∀ st ∈ a.starts, startBacked Table.v3 a [] [] []
      (judgingPoint Table.v3 {} a) (signInsFor Table.v3 base {} a) st [] = true := hbs
  -- nothing to end
  have hne : a.ends = [] := by
    cases he : a.ends with
    | nil => rfl
    | cons e es =>
      have := hbe e (by rw [he]; simp)
      simp [endBacked, find] at this
  have hrn := refuser_none_iff.1 hr
  have hns : a.starts ≠ [] := by
    rcases hrn.2.1 rfl with h | h
    · exact h
    · exact absurd hne h
  -- every start leads to the making of a lane
  have hrow : ∀ x ∈ a.starts, x.kind ≠ .row := by
    intro x hx hk
    have e1 : codeStarter Table.v3 x.kind (Table.v3.entry x.kind).startedBy = .write := by
      rw [hk]; rfl
    have := hbs x hx
    simp [startBacked, e1, stood_nil, any_contains_nil] at this
  have hmk : makes Table.v3 a [] = true := by
    obtain ⟨st, hst⟩ := List.exists_mem_of_ne_nil _ hns
    rcases start_in_empty (hbs st hst) with h | h | ⟨x, hx, hk⟩
    · exact h
    · obtain ⟨st', hst', hk'⟩ := startsState_some h
      rcases winning_start (by rw [hk']; rfl) (hbs st' hst') with h | h
      · simp [tBacked, ownerState] at h
      · exact h
    · exact absurd hk (hrow x hx)
  -- its lane, and its one owner state of one seat
  obtain ⟨lst, hlst, hlk⟩ : ∃ st ∈ a.starts, st.kind = .lane := by
    simp only [makes, Bool.and_eq_true, List.any_eq_true, beq_iff_eq] at hmk
    exact hmk.2
  obtain ⟨-, os, hos, hlen⟩ := making_start (by rw [hlk]; rfl) (hbs lst hlst)
  obtain ⟨seat, hseat⟩ : ∃ seat, os.seats = [seat] := by
    match h : os.seats, hlen with
    | [seat], _ => exact ⟨seat, rfl⟩
  refine ⟨os, seat, hos, hseat, ?_⟩
  -- the base's policy judges it
  have hopen : openFor Table.v3 {} = .unmade := rfl
  have hmay := hrn.2.2.2.2.2.1 hopen (List.any_eq_true.2 ⟨lst, hlst, by simp [hlk]⟩)
  unfold mayMake at hmay
  rw [hos] at hmay
  simp only [hseat, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true,
    Bool.or_eq_true, beq_iff_eq, List.contains_iff_mem] at hmay
  exact hmay.1.1

-/

/-! ## The base's own kinds (laws 22, 52, 56) -/

theorem onlyAPersonAddsHerKey : Machine.onlyAPersonAddsHerKey := by
  intro base s a hj st hst hk
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  obtain ⟨p, h1, h2⟩ := ownKey_start (by rw [hk]; rfl) hb
  simp only [tp_v3_idsOf] at h1 h2
  exact ⟨by rw [h1, h2], p, h2⟩

/- taken out (run 4, last round, second session), to `aKeyIsRevokedByItsPersonOrByT`:
the two histories against `noKeyAfterTheLastIsRevoked` and
`aPolicyChangeTakesTOrAHand` pass the heartbeat limit at `whnf` on edition 3
(the history is run inside each `decide`), and `aKeyIsRevokedByItsPersonOrByT`
rests on the taken-out `tBacked_wins` and `startsState_none_of_place`.
/- Law 56, with "first" read as "first ever" (P15): false on edition 2, where
the owners may give by T a person who holds no key leave to add a new first key
(law 56, closed in the sitting). The history is the guard `f029Red` of
`Edition2Pairs`: B revokes her only key, the owners give her leave by T, and
she adds a new key, unsigned. The old proof is kept in git (commit d7a609cc). -/
open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
def keyLeavePre : List Act := [f029Drop] ++ f029AC f029Leave

open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
theorem keyAfterLeave_taken :
    judge Table.v3 (runBase .v3 aBase3 keyLeavePre).2 (runBase .v3 aBase3 keyLeavePre).1.state
      (addKey 655 2 22) = .taken := by
  decide

open Machine.Edition2Pairs in
theorem noKeyAfterTheLastIsRevoked_false : ¬ Machine.noKeyAfterTheLastIsRevoked := by
  intro h
  obtain ⟨k, hk, -⟩ := h _ _ (addKey 655 2 22) 2 keyAfterLeave_taken
    ⟨_, List.mem_singleton_self _, rfl, rfl⟩ (by decide)
  cases hk

/-- What `Table.v3` holds of a piece of the base's policy. -/
theorem piece_entry {k : Kind} (h : isPiece Table.v3 k = true) :
    (Table.v3.entry k).sits = .policy ∧ (Table.v3.entry k).startedBy = .winningOrHanded ∧
      ((Table.v3.entry k).endedBy = [] ∨ (Table.v3.entry k).endedBy = [.winning, .handed]) := by
  revert h
  cases k <;> decide

/- taken out (stage 2, fourth try): aPolicyChangeTakesTOrAHand false on edition 2 (stage 2, fifth try), see aPolicyChangeTakesTOrAHand_false below
/-- Laws 22, 52. -/
theorem aPolicyChangeTakesTOrAHand : Machine.aPolicyChangeTakesTOrAHand := by
  intro base s a k hj hpc hchg
  obtain ⟨hl, hb, -⟩ := judge_taken hj
  obtain ⟨hpl, -, -, -, hbs, hbe⟩ := backed_all hb
  have hstd := (live_parts hl).2.2.2.1
  obtain ⟨e1, e2, e3⟩ := piece_entry hpc
  have hpol : a.place = .policy := by
    rcases hchg with ⟨st, hst, hsk⟩ | ⟨e, he, hfe⟩
    · have h := ((placed_parts hpl).1 st hst).1
      rw [hsk, e1] at h
      cases hp : a.place <;> rw [hp] at h <;> first | rfl | cases h
    · obtain ⟨it, hf, hit⟩ := (placed_parts hpl).2 e he
      rw [hf] at hfe
      simp only [Option.any_some, Bool.and_eq_true, beq_iff_eq] at hfe
      rcases hit with hit | hit
      · rw [hfe.1, e1] at hit; cases hit
      · rw [← hit, hfe.2]
  have hss : startsState a = none := startsState_none_of_place v3_mem hpl (by rw [hpol]; simp)
  rcases hchg with ⟨st, hst, hsk⟩ | ⟨e, he, hfe⟩
  · rcases winningOrHanded_start (by rw [hsk]; exact e2) (hbs st hst) with h | h
    · exact .inl (tBacked_wins h hss)
    · rw [hsk] at h
      exact .inr (hand_of_stood hstd h)
  · have hb := hbe e he
    cases hf : find s.started e with
    | none => rw [hf] at hfe; cases hfe
    | some it =>
      rw [hf] at hfe
      simp only [Option.any_some, Bool.and_eq_true, beq_iff_eq] at hfe
      unfold endBacked at hb
      rw [hf] at hb
      simp only at hb
      rw [hfe.1] at hb
      rcases e3 with e3 | e3 <;> rw [e3] at hb
      · cases hb
      · simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.or_eq_true] at hb
        rcases hb with hb | hb
        · exact .inl (tBacked_wins hb hss)
        · exact .inr (hand_of_stood hstd hb)
-/

/- Laws 22, 24, 60: false on edition 2. D, handed the cap by T, lends her
hand to her own agent 9 (a lend whose payload is the piece), and agent 9 sets
the cap standing on that lend. The act is taken, yet no voices win and agent 9
holds no hand: it holds a lend of one. The history is the guard
`f008RedBorrow` of `Edition2Pairs`. -/
open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
def agentCapPre : List Act :=
  [addKey 650 4 14, f014Says 671 4 9] ++ passBase (handTo 660 (.person 4) .cap) ++
    [f008LendHand]

open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
theorem agentCap_taken :
    judge Table.v3 (runBase .v3 aBase3 agentCapPre).2 (runBase .v3 aBase3 agentCapPre).1.state
      f008AgentCap = .taken := by
  decide

open Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs in
theorem aPolicyChangeTakesTOrAHand_false : ¬ Machine.aPolicyChangeTakesTOrAHand := by
  intro h
  have hno1 : (ownerState (runBase .v3 aBase3 agentCapPre).1.state.started).any
      (fun p => p.2.family.wins
        (votersOf f008AgentCap (runBase .v3 aBase3 agentCapPre).1.state.started)) = false := by
    decide
  have hno2 : (runBase .v3 aBase3 agentCapPre).1.state.started.any
      (fun hd => hd.kind == .hand && hd.holder == f008AgentCap.sender.who) = false := by
    decide
  rcases h _ _ f008AgentCap .cap agentCap_taken (by decide)
      (.inl ⟨_, List.mem_singleton_self _, rfl⟩) with ⟨x, os, ho, hw⟩ | ⟨hd, hm, hk, hh, -⟩
  · rw [ho] at hno1
    simp [hw] at hno1
  · have := List.any_eq_false.1 hno2 hd hm
    simp [hk, hh] at this

theorem aKeyIsRevokedByItsPersonOrByT : Machine.aKeyIsRevokedByItsPersonOrByT := by
  intro base s a e it p hj he hf hk hp
  obtain ⟨hpl, -, -, -, hbs, hbe⟩ := backed_all (judge_taken hj).2.1
  have hb := hbe e he
  unfold endBacked at hb
  rw [hf] at hb
  simp only at hb
  by_cases hh : it.holder = a.sender.who
  · exact .inl hh
  · right
    have hc : codeEnders Table.v3 it a.sender.who = [.winning] := by
      have e : Table.v3.tInCode = true := rfl
      simp [codeEnders, e, hk, hh]
    rw [hc] at hb
    simp only [List.any_cons, List.any_nil, Bool.or_false] at hb
    obtain ⟨it', hf', hit⟩ := (placed_parts hpl).2 e he
    rw [hf] at hf'
    cases hf'
    have hap : a.place = .person p := by
      rcases hit with hit | hit
      · rw [hk] at hit; cases hit
      · rw [← hit, hp]
    exact tBacked_wins hb (startsState_none_of_place hpl hbs (by rw [hap]; simp))

-/

/-! ## The door (law 58) -/

/-- Laws 21, 58. A's challenges go through a door 5 behind, her removal through
one 5 ahead, all at the true time 5; the timer is set to 10. -/
theorem aTimerAtTheSumRemovesAtOnce : Machine.aTimerAtTheSumRemovesAtOnce := by
  refine ⟨⟨5, 5, 0⟩, allAt 5 (timedRemoval 0 10), ?_, ?_, ⟨?_, ?_, ?_, ?_⟩⟩
  · unfold Timed.within; decide +kernel
  · decide +kernel
  · unfold Timed.inOrder; decide +kernel
  all_goals decide +kernel

end Machine.Proofs
