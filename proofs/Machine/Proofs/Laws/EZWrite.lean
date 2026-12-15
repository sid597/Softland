import Machine.Proofs.Laws.EZReading
import Machine.Proofs.Laws.EZLimits

/-!
# A write that names no row is taken (section G of `Machine/Laws.lean`; laws
29, 39)

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- Laws 29, 39. -/
theorem aWriteThatNamesNoRowIsTaken : Machine.Laws.aWriteThatNamesNoRowIsTaken := by
  intro base s a it q n st v d b hopen hfi hh hst hq hw hsys hre hc hway hpl hss hse hso hk hpay
    hslot hsrc hhang hrep hnew hcap hlim hrules hglob
  have hstr : Table.v3.staleInLive = .never := rfl
  -- what the act stands on
  have hstood : stood a s.started = [it] := by
    unfold stood
    rw [hso]
    simp only [List.filterMap_cons, List.filterMap_nil, hfi]
    simp [hh]
  -- Live
  have hlive : liveWith Table.v3.staleInLive a s.started s.ended = true := by
    rw [hstr]
    have hn : (s.started.map (·.id)).contains st.id = false := by
      simp only [List.contains_eq_mem, decide_eq_false_iff_not, List.mem_map, not_exists, not_and]
      intro x hx he
      exact hnew x hx he
    simp [liveWith, hss, hse, hso, distinct, hst, namesOk, hrep]
    exact hnew
  -- Backed
  have hentry : Table.v3.entry st.kind = Table.v3.entry .row := by rw [hk]
  have hplaced : placed Table.v3 a s.started = true := by
    simp [placed, hss, hse, hk, hpl, show (Table.v3.entry .row).sits = .part from rfl, Sits.admits]
  have hsb : startBacked Table.v3 a s.started s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) st = true := by
    unfold startBacked
    rw [hentry]
    simp only [show (Table.v3.entry .row).baseOnly = false from rfl,
      show (Table.v3.entry .row).lasts = .untilReplaced from rfl,
      show (Table.v3.entry .row).naming = .may from rfl,
      show (Table.v3.entry .row).startedBy = .write from rfl]
    simp [hhang, hslot, hrep, payloadOk, hk, hpay, hsrc, hstood, hpl, hq, hw]
  have hbacked : Backed a s.started s.ended (judgingPoint Table.v3 s a)
      (signInsFor Table.v3 base s a) Table.v3 = true := by
    have hms : mustSign Table.v3 a s.started = false := by simp [mustSign, hpl]
    have hca : caused Table.v3 a s.started = true := by simp [caused, hc, hre]
    have hways : (signInsFor Table.v3 base s a).ways.contains a.sender.verifier = true := by
      show (policyFor base s a).toSignIns.ways.contains a.sender.verifier = true
      simpa using hway
    simp only [Backed, hplaced, hms, hca, hways, hss, hse, hso, Bool.true_and, Bool.and_true,
      Bool.or_true, Bool.not_false, Bool.true_or, List.all_cons, List.all_nil, hsb]
    simp [hfi, hh]
  -- no refuser
  have hrow : ∀ x ∈ a.starts, x = st := by intro x hx; rw [hss] at hx; simpa using hx
  have hruled : ruled a (viewOf Table.v3 s a) (base.at (judgingPoint Table.v3 s a).base)
      Table.v3.code = false := by
    unfold ruled
    rw [hss]
    simp only [List.any_cons, List.any_nil, Bool.or_false, hk, beq_self_eq_true, Bool.true_and,
      Bool.or_eq_false_iff]
    refine ⟨?_, ?_⟩
    · refine List.any_eq_false.2 fun r hr => ?_
      show ¬ (Rule.objects true r st (s.rowsFor a.sender.who a.place) = true)
      change r ∈ rulesOf Table.v3 s a.place at hr
      unfold rulesOf at hr
      dsimp only at hr
      have hdef : Rule.objects true (Rule.stale Table.v3.stale) st (s.rowsFor a.sender.who a.place)
          = false := withoutReplacesBothWritesAreKept.1 _ _ _ hrep
      have hown : ∀ r ∈ (s.started.filter (fun it =>
          it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf,
          Rule.objects true r st (s.rowsFor a.sender.who a.place) = false := by
        intro r hr
        obtain ⟨x, hx, hro⟩ := List.mem_filterMap.1 hr
        simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hx
        have hp : x.payload = .body (.rule r) := by
          unfold ruleOf at hro; split at hro
          · cases hro; assumption
          · cases hro
        exact hrules x hx.1 r hx.2.1.1 hx.2.1.2 hp
      split at hr
      · rcases List.mem_append.1 hr with hr | hr
        · simp [hown r hr]
        · simp only [List.mem_singleton] at hr; subst hr; simp [hdef]
      · simp [hown r hr]
    · refine List.any_eq_false.2 fun r hr => ?_
      show ¬ (Rule.objects true r st none = true)
      simp [hglob r hr]
  have hrf : refuser a (viewOf Table.v3 s a) (openFor Table.v3 s)
      (base.at (judgingPoint Table.v3 s a).base)
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code = none := by
    refine refuser_none_iff.2 ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [hss, hse, hso, show Table.v3.code.maxAct = 16 from rfl]
    · intro _; left; simp [hss]
    · intro _
      obtain ⟨sl, hsl⟩ := Option.isSome_iff_exists.1 hslot
      simp [oncePerSlot, hss, hsl]
    · simp [checkedStates, statesOf, hss, hk, show Table.v3.code.eachStart = true from rfl]
    · simp [addsOwners, hss, hk]
    · intro _ hl; simp [hss, hk] at hl
    · intro ho
      exfalso
      unfold openFor at ho
      split at ho
      · cases ho
      · exact hopen ho
    · intro _ m hm
      have : (viewOf Table.v3 s a).count + a.starts.length = countFor Table.v3 s a + 1 := by
        simp [viewOf, hss]
      rw [this]
      rcases limitInForce_some hm with h | h
      · exact hlim m h
      · exact hcap m h
    · intro _; exact hruled
  exact judge_taken_iff.2 ⟨hlive, hbacked, hrf⟩

end Machine.Proofs.Laws
