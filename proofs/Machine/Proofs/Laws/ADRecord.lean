import Machine.Proofs.Laws.ADCode
import Machine.LawsPairs

/-!
# Sections A and B of the laws: the record (laws 1 to 4) and judging (laws 5
to 9, 54)

`aVerdictReadsOnlyThePersonsItNames` is in `ADPersons.lean`. One statement
of section A is false as it is written: `aSecondRunGivesTheSameTables`, where
a store holds two lanes under one number (`aSecondRunGivesTheSameTables_false`).
-/

namespace Machine.Proofs.Laws.AD
open Machine

/-! ## What a verdict of `Table.v3` reads of the base -/

/-- The verdict of `Table.v3`, given the policy that it reads. -/
def judgeWith (s : State) (a : Act) (pol : Policy) : Verdict :=
  if !liveWith Table.v3.staleInLive a s.started s.ended then .refused .live
  else if !Backed a s.started s.ended (judgingPoint Table.v3 s a) pol.toSignIns Table.v3 then
    .refused (if placed Table.v3 a s.started then .backed else .code)
  else
    match refuser a (viewOf Table.v3 s a) (openFor Table.v3 s) pol
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code with
    | some w => .refused w
    | none => .taken

theorem judge_v3 (base : BaseRecord) (s : State) (a : Act) :
    judge Table.v3 base s a = judgeWith s a (policyFor base s a) := rfl

/-- A line's step reads the base only through the verdict. -/
theorem lineStep_congr {t : Table} {base base' : BaseRecord} {l : Line} {a : Act}
    (h : judge t base l.state a = judge t base' l.state a) :
    l.step t base a = l.step t base' a := by
  simp only [Line.step, Line.answer, h]

theorem at_last {b : BaseRecord} {p : Policy} {n : Nat} (h : b.length ≤ n) :
    BaseRecord.at (b ++ [p]) n = p := by
  unfold BaseRecord.at
  have : min n ((b ++ [p]).length - 1) = b.length := by simp; omega
  rw [this]
  simp

theorem at_single (p : Policy) (n : Nat) : BaseRecord.at [p] n = p := by
  unfold BaseRecord.at
  simp

/-- The base's record ends with the policy of its line's state. -/
theorem runBase_last (t : Table) (s : State) (h : List Act) :
    ∃ b, (runBase t s h).2 = b ++ [policyOf (runBase t s h).1.state] := by
  unfold runBase
  suffices key : ∀ (h : List Act) (x : Line × BaseRecord),
      (∃ b, x.2 = b ++ [policyOf x.1.state]) →
      ∃ b, (h.foldl (baseStep t) x).2 = b ++ [policyOf (h.foldl (baseStep t) x).1.state] from
    key h _ ⟨[], rfl⟩
  intro h
  induction h with
  | nil => intro x hx; exact hx
  | cons a h ih => intro x _; exact ih _ ⟨x.2, rfl⟩

/-! ## A step, a level, and the record -/

/-- An act that starts something besides an owner state does not rest on
silence: its level is the act's own. -/
theorem levelAt_of_start {t : Table} {s : State} {now : Stamp} {a : Act} {st : Start}
    (hst : st ∈ a.starts) (hk : st.kind ≠ .ownerState) :
    levelAt t s now a = a.level t s.started := by
  unfold levelAt
  split
  · rename_i hc
    exfalso
    simp only [Bool.and_eq_true] at hc
    have hr := hc.2
    unfold restsOnSilence at hr
    split at hr
    · rename_i x os _
      unfold bySilence at hr
      split at hr
      · cases hr
      · rename_i os' hss
        simp only [Bool.and_eq_true, beq_iff_eq] at hr
        have hlen : a.starts.length = 1 := hr.1.1.1.2
        obtain ⟨st', hst', hk'⟩ := startsState_some (by rw [hss]; rfl)
        obtain ⟨x, hx⟩ := List.length_eq_one_iff.1 hlen
        rw [hx, List.mem_singleton] at hst hst'
        subst hst hst'
        exact hk hk'
    · cases hr
  · rfl

/-- `held` keeps what it found. -/
theorem held_step {t : Table} {base : BaseRecord} {l : Line} {a : Act} {i : ActId} {j : Judged}
    (h : l.held i = some j) : (l.step t base a).held i = some j := by
  unfold Line.held at h ⊢
  rw [lineStep_record]
  cases l.answer t base a <;> simp [List.find?_append, h]

theorem held_runL {t : Table} {base : BaseRecord} {i : ActId} {j : Judged} :
    ∀ (h : List Act) (l : Line), l.held i = some j → (runL t base l h).held i = some j
  | [], _, hl => hl
  | a :: h, l, hl => by
    rw [runL_cons]
    exact held_runL h _ (held_step hl)

/-- After an act whose id is its sender's own, the line holds that id. -/
theorem held_after {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) : ((l.step t base a).held a.id).isSome := by
  cases hh : l.held a.id with
  | some j => rw [held_step hh]; rfl
  | none =>
    have hans : ∃ v, l.answer t base a = .judged v := by
      unfold Line.answer
      simp only [ht, hok, Bool.not_true, Bool.false_eq_true, ite_false, hh]
      split
      · exact ⟨_, rfl⟩
      · exact ⟨_, rfl⟩
    obtain ⟨v, hv⟩ := hans
    unfold Line.held at hh ⊢
    rw [lineStep_record, hv]
    simp [List.find?_append, hh, hok]

theorem held_of_mem {t : Table} {base : BaseRecord} {a : Act}
    (ht : t.idsOnce = true) (hok : a.idOk = true) :
    ∀ (h : List Act) (l : Line), a ∈ h → ((runL t base l h).held a.id).isSome
  | [], _, hm => by cases hm
  | x :: h, l, hm => by
    rw [runL_cons]
    rcases List.mem_cons.1 hm with rfl | hm
    · obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 (held_after (l := l) (base := base) ht hok)
      rw [held_runL h _ hj]; rfl
    · exact held_of_mem ht hok h _ hm

end Machine.Proofs.Laws.AD

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AD

/-! ## A. The record -/

/-- Laws 2, 54. -/
theorem everyJudgedActIsKept : Machine.Laws.everyJudgedActIsKept := by
  intro t base l a v h
  rw [lineStep_record, h]

/-- Laws 1, 2, 4. -/
theorem theStateIsAFoldOfTheTakenActs : Machine.Laws.theStateIsAFoldOfTheTakenActs := by
  intro t base s h
  let F : Line → State := fun l =>
    (l.record.filter (fun j => j.verdict == .taken)).foldl (fun st j => st.take j.act j.point) s
  suffices key : ∀ (h : List Act) (l : Line), l.state = F l → (runL t base l h).state = F (runL t base l h)
    from key h ⟨s, []⟩ rfl
  intro h
  induction h with
  | nil => intro l hl; exact hl
  | cons a h ih =>
    intro l hl
    rw [runL_cons]
    refine ih _ ?_
    unfold Line.step
    cases hans : l.answer t base a with
    | judged v =>
      simp only [F, List.filter_append, List.foldl_append]
      cases v with
      | taken =>
        simp only [List.filter_cons, List.filter_nil, beq_self_eq_true, ite_true,
          List.foldl_cons, List.foldl_nil]
        exact congrArg (fun z => State.take z a (judgingPoint t l.state a)) hl
      | refused w =>
        simp only [List.filter_cons, List.filter_nil, List.foldl_nil, List.append_nil]
        simp only [reduceCtorEq, beq_iff_eq, ite_false, Bool.false_eq_true, List.foldl_nil,
          List.append_nil]
        exact hl
    | again v => exact hl
    | used => exact hl

/-- Laws 7, 57. -/
theorem aTakenActWritesOnlyAtItsOnePlace : Machine.Laws.aTakenActWritesOnlyAtItsOnePlace := by
  intro t base s a hb hj
  have hj' : judge t base s a = .taken := hj
  rw [step_taken hj']
  have hjp : judgingPoint t s a = a.stamp.later (reachedOf s a.place) := by
    simp [judgingPoint, hb]
  refine ⟨rfl, ?_, fun pl hpl => reachedOf_take_ne s a _ hpl⟩
  rw [reachedOf_take_self, hjp]
  simp only [Stamp.later]
  congr 1 <;> omega

/-- Law 7. -/
theorem anActIsJudgedAtTheLaterOfItsStampAndItsPlace :
    Machine.Laws.anActIsJudgedAtTheLaterOfItsStampAndItsPlace := by
  intro s a
  simp [judgingPoint, Table.v3]

/-- Laws 3, 7, 30, 32. -/
theorem aVerdictReadsTheBaseAtItsJudgingPoint :
    Machine.Laws.aVerdictReadsTheBaseAtItsJudgingPoint := by
  intro base base' s a h
  rw [judge_v3, judge_v3, h]

/-- Laws 4, 42, 54. -/
theorem aResendChangesNothing : Machine.Laws.aResendChangesNothing := by
  intro t base s h a ht hok hmem
  rw [run_snoc]
  obtain ⟨j, hj⟩ := Option.isSome_iff_exists.1 (held_of_mem (base := base) ht hok h ⟨s, []⟩ hmem)
  rw [← run_eq] at hj
  unfold Line.step
  have : (run t base s h).answer t base a =
      (if j.act.sent == a.sent then .again j.verdict else .used) := by
    simp [Line.answer, ht, hok, hj]
  rw [this]
  by_cases hs : (j.act.sent == a.sent) = true <;> simp [hs]

/-! ### Law 4 with two lanes under one number -/

/-- The lane of three, with part 6 at base point 9. -/
def AD.lane3At9 : State := { Machine.Pairs.lane3 with reached := [(.part 6, { base := 9 })] }

/-- The base, and a store that holds two lanes under the number 2: the lane of
three, and the same lane with part 6 at base point 9. -/
def AD.twoUnderOne : Whole :=
  ⟨(⟨Machine.aBase3, []⟩, [policyOf Machine.aBase3]),
    [(2, ⟨Machine.Pairs.lane3, []⟩), (2, ⟨AD.lane3At9, []⟩)]⟩

/-- A's row into part 6 through way 8 arrives before the base ends way 8. -/
def AD.rowFirst : List Arrival :=
  [.lane 2 Machine.LawsPairs.early8] ++ (Machine.Pairs.passBase Machine.Pairs.endWay).map .base

/-- The same, after. -/
def AD.rowLast : List Arrival :=
  (Machine.Pairs.passBase Machine.Pairs.endWay).map .base ++ [.lane 2 Machine.LawsPairs.early8]

/-- **False as written.** `Store.step` steps every lane under the number, and
`Whole.pointsExist` asks the base point of the first alone. The second lane
judges A's row at base point 9, which the base does not have: in one order it
reads the base's first point and takes the row, in the other its newest point,
where way 8 is ended, and refuses it. -/
theorem aSecondRunGivesTheSameTables_false : ¬ Machine.Laws.aSecondRunGivesTheSameTables := by
  intro H
  have := H Table.v3 AD.twoUnderOne AD.rowFirst AD.rowLast (by decide +kernel)
    (by
      intro n
      have e : ∀ l : List Act, l.filterMap (fun _ => (none : Option Act)) = [] := by
        intro l; induction l <;> simp_all
      by_cases hn : 2 = n <;>
        simp [AD.rowFirst, AD.rowLast, Arrival.laneAct?, List.filterMap_append, List.filterMap_map,
          Function.comp_def, hn, e])
    (by decide +kernel) (by decide +kernel)
  have hv := congrArg (fun w : Whole => w.lanes.map (fun e => e.2.verdicts)) this
  exact absurd hv (by decide +kernel)

/-! ## B. Judging -/

/-- Laws 3, 7, 30. -/
theorem theBaseJudgesAnActByItsNewestPolicy : Machine.Laws.theBaseJudgesAnActByItsNewestPolicy := by
  intro s h a
  have e : runBase Table.v3 s (h ++ [a]) = baseStep Table.v3 (runBase Table.v3 s h) a := by
    unfold runBase; rw [List.foldl_append]; rfl
  rw [e]
  show (runBase Table.v3 s h).1.step Table.v3 (runBase Table.v3 s h).2
      (a.atBasePoint (runBase Table.v3 s h).2.length) = _
  apply lineStep_congr
  apply aVerdictReadsTheBaseAtItsJudgingPoint
  obtain ⟨b, hb⟩ := runBase_last Table.v3 s h
  generalize (runBase Table.v3 s h) = x at hb ⊢
  unfold policyFor
  rw [at_single, hb, at_last]
  rw [anActIsJudgedAtTheLaterOfItsStampAndItsPlace]
  simp only [Stamp.later, Act.atBasePoint, List.length_append, List.length_singleton]
  omega

/-- Laws 9, 30. -/
theorem anActComesThroughALiveSignInWay : Machine.Laws.anActComesThroughALiveSignInWay := by
  intro base s a hj
  obtain ⟨-, h2, -⟩ := backed_all (judge_taken hj).2.1
  rcases h2 with h | ⟨-, h⟩ | h
  · exact .inl h
  · exact .inr (.inl h)
  · exact .inr (.inr h)

/-- Laws 9, 13, 39. -/
theorem aTakenRowMeetsEveryRule : Machine.Laws.aTakenRowMeetsEveryRule := by
  intro base s a hj st hst hk
  have hr := refuser_none_iff.1 (judge_taken hj).2.2
  have h3 : 3 ≤ levelAt Table.v3 s (judgingPoint Table.v3 s a) a := by
    rw [levelAt_of_start hst (by rw [hk]; decide)]
    exact start_level hst (by rw [hk]; rfl)
  have hru := hr.2.2.2.2.2.2.2.2 h3
  simp only [ruled, List.any_eq_false, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
    List.any_eq_true, not_and, not_or, not_exists] at hru
  obtain ⟨hpart, hglob⟩ := hru st hst hk
  have hbs : Table.v3.code.rulesBySee = true := rfl
  have hga : Table.v3.code.globalByAct = true := rfl
  have hrows : (viewOf Table.v3 s a).rows = s.rowsFor a.sender.who a.place := rfl
  rw [hbs, hrows] at hpart
  rw [hbs, hga] at hglob
  have hrs : ∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) →
      r ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf := by
    intro it hit r h1 h2 h3 h4
    refine List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [h1, h2, h3]⟩, ?_⟩
    simp [ruleOf, h4]
  have hv : (viewOf Table.v3 s a).rules = rulesOf Table.v3 s a.place := rfl
  refine ⟨fun it hit r h1 h2 h3 h4 => ?_, fun hns => ?_, fun r hr' => ?_⟩
  · have := hpart r
    rw [hv] at this
    have hm : r ∈ rulesOf Table.v3 s a.place := by
      dsimp only [rulesOf]
      split
      · exact List.mem_append_left _ (hrs it hit r h1 h2 h3 h4)
      · exact hrs it hit r h1 h2 h3 h4
    simpa using this hm
  · have := hpart (.stale .latest)
    rw [hv] at this
    have hm : Rule.stale .latest ∈ rulesOf Table.v3 s a.place := by
      dsimp only [rulesOf]
      have hany : ((s.started.filter (fun it =>
          it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf).any
            Rule.isStale = false := by
        rw [List.any_eq_false]
        intro r hr
        obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
        obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
        simp only [Bool.and_eq_true, beq_iff_eq] at hc
        have hp : it.payload = .body (.rule r) := by
          unfold ruleOf at hro
          split at hro
          · rename_i r' hp; cases hro; exact hp
          · cases hro
        simp [hns it hit r hc.1.1 hc.1.2 hc.2 hp]
      simp only [show Table.v3.staleIsARule = true from rfl, hany, Bool.not_false, Bool.and_self,
        ite_true]
      exact List.mem_append_right _ (List.mem_singleton.2 rfl)
    simpa using this hm
  · simpa using hglob r hr'

/-- Laws 9, 50. -/
theorem aTakenWriteIsWithinTheLimitInForce : Machine.Laws.aTakenWriteIsWithinTheLimitInForce := by
  intro base s a hj ⟨st, hst, hk⟩
  have hr := refuser_none_iff.1 (judge_taken hj).2.2
  have h2 : 2 ≤ levelAt Table.v3 s (judgingPoint Table.v3 s a) a := by
    have hne : st.kind ≠ .ownerState := by rcases hk with h | h | h | h <;> rw [h] <;> decide
    rw [levelAt_of_start hst hne]
    rcases hk with h | h | h | h
    · have := start_level (t := Table.v3) (started := s.started) hst (by rw [h]; rfl); omega
    · exact start_level hst (by rw [h]; rfl)
    · exact start_level hst (by rw [h]; rfl)
    · exact start_level hst (by rw [h]; rfl)
  have hl := hr.2.2.2.2.2.2.2.1 h2
  have hvl : (viewOf Table.v3 s a).limit = s.limitOf a.place := rfl
  have hvc : (viewOf Table.v3 s a).count = countFor Table.v3 s a := rfl
  rw [hvl, hvc] at hl
  change ∀ n, limitInForce (s.limitOf a.place) (policyFor base s a).cap = some n → _ at hl
  refine ⟨fun c hc => ?_, fun m hm => ?_⟩
  · cases hlim : s.limitOf a.place with
    | none => exact hl c (by simp [limitInForce, hlim, hc])
    | some x =>
      have := hl (min x c) (by simp [limitInForce, hlim, hc])
      omega
  · cases hcap : (policyFor base s a).cap with
    | none => exact hl m (by simp [limitInForce, hm, hcap])
    | some y =>
      have := hl (min m y) (by simp [limitInForce, hm, hcap])
      omega

/-- Law 9. -/
theorem aGlobalRuleLooksOnlyAtTheAct : Machine.Laws.aGlobalRuleLooksOnlyAtTheAct := by
  intro base s a hj st hst hk
  have hb := (backed_parts (judge_taken hj).2.1).2.1 st hst
  have hp := (startBacked_parts hb).2
  have hga : Table.v3.code.globalByAct = true := rfl
  unfold payloadOk at hp
  rw [hk] at hp
  cases hpl : st.payload with
  | names c u => rw [hpl] at hp; cases hp
  | body b =>
    rw [hpl] at hp
    cases b with
    | rule r =>
      simp only [hga, Bool.not_true, Bool.false_or] at hp
      exact ⟨r, rfl, hp⟩
    | _ => cases hp

/-- Laws 42, 54. -/
theorem anIdComesFromItsSenderAndItsCause : Machine.Laws.anIdComesFromItsSenderAndItsCause := by
  intro base l a h
  obtain ⟨hok, -, -, -⟩ := answer_taken_parts (rfl : Table.v3.idsOnce = true) h
  unfold Act.idOk at hok
  simp only [Bool.and_eq_true, beq_iff_eq] at hok
  obtain ⟨hs, hm⟩ := hok
  refine ⟨hs, fun hc => ?_, fun c hc => ?_⟩
  · rw [hc] at hm
    cases hid : a.id with
    | picked w n =>
      refine ⟨n, ?_⟩
      rw [hid] at hs
      simp only [ActId.sender] at hs
      rw [hs]
    | caused w x => rw [hid] at hm; cases hm
  · rw [hc] at hm
    cases hid : a.id with
    | picked w n => rw [hid] at hm; cases hm
    | caused w x =>
      rw [hid] at hm hs
      simp only [ActId.sender] at hs
      simp only [beq_iff_eq] at hm
      rw [hs, hm]

end Machine.Proofs.Laws
