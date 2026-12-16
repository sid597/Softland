import Machine.Proofs.Ed4.Reached_Proofs
import Machine.NextAct
import Machine.Laws.U_NonInterference

/-!
# More invariants of reached states, and one read-set of the judge
(run 5, stage 1, change 2)

Proved here:

- `voicesSitInNoSlot t` (stated in `Reached.lean`), for every table whose kinds
  last as in `Table.v3`, from `everyItemHasItsShape`: a voice lasts while its
  source does, so its shape puts it in no slot;
- `voicesSlotless`, K339's invariant under the name its try gave it
  (`.lake/scratch/try5/aVoiceIsUsedUpByTheActItLetsThrough.lean`), said of the
  line the next act arrives at (`nextActAt Table.v5`).

Stated, not proved: `judgeReadsOnlyWhatSheSees` (the second lemma that
`tries/nonInterferenceForNamesNotHidden.md` names).
-/

namespace Machine.Proofs.Ed4.Reached

open Machine Machine.Contract Machine.Laws

theorem voice_shaped_slot {it : Item} (h : it.shaped = true) (hk : it.kind = .voice) :
    it.slot = none := by
  have hl : (Table.v3.entry .voice).lasts = .whileSource := rfl
  unfold Item.shaped at h
  rw [hk, hl] at h
  simp only [Bool.and_eq_true, Option.isNone_iff_eq_none] at h
  exact h.2

theorem voicesSitInNoSlot_of {t : Table}
    (hl : ∀ k, (t.entry k).lasts = (Table.v3.entry k).lasts) : voicesSitInNoSlot t :=
  fun s hs it hit hk => voice_shaped_slot (everyItemHasItsShape_of hl s hs it hit) hk

theorem voicesSitInNoSlot_v3 : voicesSitInNoSlot Table.v3 := voicesSitInNoSlot_of (fun _ => rfl)

theorem voicesSitInNoSlot_v5 : voicesSitInNoSlot Table.v5 := voicesSitInNoSlot_of (fun _ => rfl)

/-- **(K339)** Every voice of the line the next act arrives at sits in no
slot: the try's `voicesSlotless`, here through `voicesSitInNoSlot_v5`. -/
theorem voicesSlotless : ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    ∀ it ∈ l.state.started, it.kind = .voice → it.slot = none := by
  intro b l a hna
  have hr : Reached Table.v5 l.state := by
    rcases hna with ⟨hr, -⟩ | ⟨hr, -⟩
    · exact ⟨b, l, Or.inl hr, rfl⟩
    · exact ⟨b, l, Or.inr hr, rfl⟩
  exact voicesSitInNoSlot_v5 _ hr

/-- **Stated (run 5, change 2), not proved.** The judge of a person's act
reads only what is not hidden from her (law 28): two reached lines under one
base record that differ only in what is hidden from person `p`
(`Line.differOnlyInHiddenUnder`), whose fixed-path acts are alike but for the
count before each (`Sent.butBefore`), give the same verdict to an act she
sends that names nothing hidden from her in either. -/
def judgeReadsOnlyWhatSheSees (t : Table) : Prop :=
  ∀ (b : BaseRecord) (l₁ l₂ : Line) (p : Nat) (a : Act),
    ReachedLane t b l₁ → ReachedLane t b l₂ → a.sender.who = .person p →
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) p l₁ l₂ = true →
    Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent →
    l₁.state.namesNothingHiddenUnder (b.flatMap (·.agents)) p a = true →
    l₂.state.namesNothingHiddenUnder (b.flatMap (·.agents)) p a = true →
    judge t b l₁.state a = judge t b l₂.state a

end Machine.Proofs.Ed4.Reached
