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
  have h0 := (refuser_none_iff.1 (judge_taken hj).2.2).2.2.2.2.1 ho
  have h1 : 1 ≤ a.level Table.page s.started :=
    start_level hst (by rw [hk]; rfl)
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

/-- Laws 3, 30. The record after the end of way 8 holds way 7 alone at its
newest point, and that is the point the second act is judged at. -/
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
  obtain ⟨r, hs1⟩ : ∃ r, s1 = ⟨aBase.started, [89], r⟩ := by
    refine ⟨(aBase.take e' (judgingPoint t aBase e')).reached, ?_⟩
    show (step t r1 aBase e').1 = _
    rw [step_taken h1]
    show State.mk (aBase.started ++ e.starts.map _) ([] ++ e.ends) _ = _
    rw [hes, hee]
    rw [List.map_nil, List.append_nil, List.nil_append]
    rfl
  obtain ⟨hb, -, -⟩ := backed_parts (judge_taken h2).2.1
  rcases hb with hb | hb
  · exact hw hb
  · have hsi : (signInsFor t (r1 ++ [policyOf s1]) s1 a').ways = (policyOf s1).ways := rfl
    rw [hsi, hs1] at hb
    have hways : ∀ r, (policyOf ⟨aBase.started, [89], r⟩).ways = [7] := fun r => rfl
    rw [hways] at hb
    change a.sender.verifier ∈ [7] at hb
    rw [hv] at hb
    simp at hb

/-- Laws 7, 32. -/
theorem aRevokedKeyStillSigns : Machine.aRevokedKeyStillSigns := by
  refine ⟨bKey, signedVoice, 2, 12, ?_⟩
  decide +kernel

/-- Law 32. -/
theorem aVoiceNeedsAKeyHeldAtTheJudgingPoint : Machine.aVoiceNeedsAKeyHeldAtTheJudgingPoint := by
  rintro base s v p k hw hk hsig ⟨st, hst, hkind⟩ hno hj
  obtain ⟨-, b2, -⟩ := backed_parts (judge_taken hj).2.1
  have h := b2 st hst
  simp only [startBacked, Bool.and_eq_true] at h
  obtain ⟨c, -, -, h⟩ := voice_payload hkind h.1.2
  rcases h with h | h
  · have : voiceSigned Table.machine s.started c = true := by
      unfold voiceSigned
      rw [hsig]
      rfl
    rw [this] at h
    cases h
  · apply hno
    have hsi : signInsFor Table.machine base s v =
        (base.at (judgingPoint Table.machine s v).base).toSignIns := rfl
    rw [hsi] at h
    simpa [signed, hw, hk] using h

/-- Laws 5, 21. -/
theorem captureByATimeStampAhead : Machine.captureByATimeStampAhead := by
  refine ⟨hCapture 10, ?_⟩
  decide +kernel

/-- Laws 21, 30. -/
theorem removalBelowTByARevokedSignInWay : Machine.removalBelowTByARevokedSignInWay := by
  refine ⟨revoke, hRevoked ++ [removeBC [363] 10], ?_⟩
  decide +kernel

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
