import Machine.Proofs.Floor

/-!
# Items 5 to 8: what can happen under the page as written

The fifteen statements of `MACHINE.md` §16 items 5 to 8. Twelve say that a
history exists, and the history is the one of `Machine/Pairs.lean`, run here by
the kernel. Three hold for every act and state: `noVoiceInAClosedLane`,
`theBaseAtItsOwnPositionDoesNot`, `aVoiceNeedsAKeyHeldAtTheJudgingPoint`.
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-! ## 5. The writer who cannot see -/

/-- Laws 7, 29, 36, 40. -/
theorem theWriterWhoCannotSee : Machine.theWriterWhoCannotSee := by
  rintro ⟨J, h1, h2⟩
  have h := h2 b5 lane3 hSeen₁ hSeen₂ blindRow 4 rfl (by decide +kernel)
  rw [h1, h1] at h
  exact absurd h (by decide +kernel)

/-- Laws 36, 40. -/
theorem herReceiptTellsThePartsClock : Machine.herReceiptTellsThePartsClock := by
  refine ⟨b5, hSeen₁, hSeen₂, blindRow, 4, ?_⟩
  decide +kernel

/-! ## 6. Authority seams -/

/-- Laws 22, 28. -/
theorem globalRulesChangeBelowT : Machine.globalRulesChangeBelowT := by
  refine ⟨[hand, newRule], ?_⟩
  decide +kernel

/-- Laws 28, 32, 33. -/
theorem anothersKeyIsWritten : Machine.anothersKeyIsWritten := by
  refine ⟨[writeKey], ?_⟩
  decide +kernel

/-- Laws 2, 17. -/
theorem aVoiceSurvivesAChangeOfOwners : Machine.aVoiceSurvivesAChangeOfOwners := by
  let keep := fun (v : List Id) => ownerAct 612 (me 2) 100 (os3 2) v
  refine ⟨[], [voice 613 2 102 (keep []) (some 100), voice 614 3 103 (keep []) (some 100)],
    [voice 615 2 102 (close 610 (me 1) none) none],
    voice 611 1 101 (close 610 (me 1) none) none, keep [613, 614],
    close 610 (me 1) none [611, 615], ?_⟩
  decide +kernel

/-- Laws 20, 47. -/
theorem noVoiceInAClosedLane : Machine.noVoiceInAClosedLane := by
  rintro base s a ho ⟨st, hst, hk⟩ hj
  have ho' : openFor Table.page s = .closed := ho
  have h0 := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.2.2.2.1 ho'
  -- the judge reads `t.idsOf a`; the page's table makes no ids, so it is `a`
  have hid : Table.page.idsOf a = a := Contract.idsOf_of_not_madeIds rfl a
  rw [hid] at h0
  have h1 : 1 ≤ a.level Table.page s.started :=
    start_level hst (by rw [hk]; rfl)
  have h2 : levelAt Table.page s (judgingPoint Table.page s a) a = a.level Table.page s.started :=
    rfl
  omega

/-- Laws 17, 18. -/
theorem onePersonReachesTAlone : Machine.onePersonReachesTAlone := by
  refine ⟨hTwice.take 3, 630, os4, 1, ?_⟩
  decide +kernel

/-! ## 7. The base and doors -/

/-- Laws 3, 30. -/
theorem theBaseReadsItsOwnPast : Machine.theBaseReadsItsOwnPast := by
  refine ⟨revoke, late, ?_⟩
  decide +kernel

/- Laws 3, 30. `theBaseAtItsOwnPositionDoesNot`, taken out (run 5, older, tier 1): on edition 4
the theorem hits the `whnf` heartbeat limit (200000, and still at 2000000 after 60 s): the first
`rfl` (`hrun`, `runBase` against two `judge`s) or the `hways` one unfolds `step`/`judge`, which
now carry `usedBy`, the line and the deploy. Mended below up to there (`State.mk` with five
fields, `usedBy aBase e' = []` by `decide +kernel` over `aBase`'s items); it needs `hrun` and
`hways` through a lemma for each step, the history not evaluated. Listed in `Check.lean`.

The record after the end of way 8 holds way 7 alone at its
newest point, and that is the point the second act is judged at. -/
/-
theorem theBaseAtItsOwnPositionDoesNot : Machine.theBaseAtItsOwnPositionDoesNot := by
  intro e a hes hee hv hw h
  let t : Table := { Table.page with baseAtOwnPosition := true }
  let e' : Act := { e with stamp := { e.stamp with base := 1 } }
  let a' : Act := { a with stamp := { a.stamp with base := 2 } }
  let r1 : BaseRecord := [policyOf aBase]
  let s1 : State := (step t r1 aBase e').1
  have hrun : (runBase t aBase [e, a]).1.verdicts =
      [judge t r1 aBase e', judge t (r1 ++ [policyOf s1]) s1 a'] := rfl
  change (runBase t aBase [e, a]).1.verdicts = _ at h
  rw [hrun, List.cons.injEq, List.cons.injEq] at h
  obtain ⟨h1, h2, -⟩ := h
  have hu : usedBy aBase e' = [] := by
    have hs : e'.starts = [] := hes
    unfold usedBy
    have hv : ∀ i, (find aBase.started i).any (fun it => it.kind == .voice &&
        (match it.payload with | .names c _ => c == contentOf e' | _ => false)) = false := by
      intro i
      cases hf : find aBase.started i with
      | none => rfl
      | some it =>
        have hnv : ∀ it ∈ aBase.started, (it.kind == .voice) = false := by decide +kernel
        simp [hnv it (find_mem hf)]
    simp [hs, hv]
  obtain ⟨r, sn, ln, hs1⟩ : ∃ r sn ln, s1 = ⟨aBase.started, [89], r, sn, ln⟩ := by
    refine ⟨?r, ?sn, ?ln, ?_⟩
    show (step t r1 aBase e').1 = _
    rw [step_taken h1]
    show State.mk (aBase.started ++ e.starts.map _) ([] ++ e.ends ++ usedBy aBase e') _ _ _ = _
    rw [hes, hee, hu]
    rw [List.map_nil, List.append_nil, List.nil_append]
  obtain ⟨hb, -, -⟩ := backed_parts (judge_taken h2).2.1
  rcases hb with hb | ⟨hb, -⟩ | hb
  · exact hw hb
  · cases hb
  · have hsi : (signInsFor t (r1 ++ [policyOf s1]) s1 a').ways = (policyOf s1).ways := rfl
    rw [hsi, hs1] at hb
    have hways : ∀ r sn, (policyOf ⟨aBase.started, [89], r, sn⟩).ways = [7] := fun r sn => rfl
    rw [hways] at hb
    change a.sender.verifier ∈ [7] at hb
    rw [hv] at hb
    simp at hb
-/

/-- Laws 7, 32. -/
theorem aRevokedKeyStillSigns : Machine.aRevokedKeyStillSigns := by
  refine ⟨bKey, signedVoice, 2, 12, ?_⟩
  decide +kernel

/- Law 32, `aVoiceNeedsAKeyHeldAtTheJudgingPoint`: stuck on edition 2, listed in
`Check.lean`. The run-2 proof read "a voice sits on the fixed path" from
`placed`. `placed` now also admits a start that hangs where its source sits
(a lend sits with what it is lent from), and a voice lasts `whileSource`, so it
hangs: its source is an ownership item, and for an arbitrary state nothing
the judge reads puts that item on the fixed path. A voice in a part has
`mustSign = false`, so the key is not asked. The run-2 proof, kept: -/
/-
-- Law 32. A voice sits on the fixed path, and there every act is signed
-- where signatures are on.
theorem aVoiceNeedsAKeyHeldAtTheJudgingPoint : Machine.aVoiceNeedsAKeyHeldAtTheJudgingPoint := by
  rintro base s v p k hw hk hsig ⟨st, hst, hkind⟩ hno hj
  obtain ⟨hpl, -, hsign, -, -, -⟩ := backed_all (judge_taken hj).2.1
  have hfix : v.place = .fixed := by
    have h := ((placed_parts hpl).1 st hst).1
    have he : (Table.v3.entry .voice).sits = .fixed := rfl
    rw [hkind, he] at h
    cases hp : v.place <;> rw [hp] at h <;> first | rfl | cases h
  have hm : mustSign Table.v3 v s.started = true := by
    have hlm : Table.v3.lanesAreMade = true := rfl
    have hsf : Table.v3.signFixed = true := rfl
    unfold signaturesOn inBase at hsig
    unfold mustSign
    simp only [hfix, hw, hsf, hlm] at hsig ⊢
    by_cases hu : unmade s.started = true
    · have : ownerState s.started = none := by
        unfold unmade at hu
        unfold ownerState
        simp only [Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
          not_or] at hu
        have : s.started.filter (fun it => it.kind == .ownerState) = [] := by
          rw [List.filter_eq_nil_iff]
          intro it hit
          simp [(hu it hit).2]
        simp [this]
      simp [hu, this] at hsig
    · simp only [Bool.not_eq_true] at hu
      simp only [hu] at hsig ⊢
      simpa using hsig
  apply hno
  have h := hsign hm
  have hsi : signInsFor Table.v3 base s v =
      (base.at (judgingPoint Table.v3 s v).base).toSignIns := rfl
  rw [hsi] at h
  simpa [signed, hw, hk] using h

-/

/-- Laws 5, 21. -/
theorem captureByATimeStampAhead : Machine.captureByATimeStampAhead := by
  refine ⟨hCapture 10, ?_⟩
  decide +kernel

/- taken out (run 4, last round): the kernel times out on this `decide +kernel`
(the history is run four times over in one term) and the module passes 16 GB;
`removalBelowTByARevokedSignInWay` is listed as stuck in `Check.lean`.
/-- Laws 21, 30. -/
theorem removalBelowTByARevokedSignInWay : Machine.removalBelowTByARevokedSignInWay := by
  refine ⟨passBase endWay, hRevoked ++ [removeBC [363] 10], ?_⟩
  decide +kernel
-/

/-! ## 8. Stale -/

/-- Law 39. -/
theorem staleLatestOrNotReplaced : Machine.staleLatestOrNotReplaced := by
  refine ⟨[r1, r2, r3 501], ?_⟩
  decide +kernel

/-- Law 39. -/
theorem staleLatestOrAllLive : Machine.staleLatestOrAllLive := by
  refine ⟨[r1, r2, r3 502], ?_⟩
  decide +kernel

end Machine.Proofs
