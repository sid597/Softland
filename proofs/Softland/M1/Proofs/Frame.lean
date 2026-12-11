import Softland.M1.Proofs.State

/-!
# M1 proofs: the frame of a step (I1)

RUN 2, 11 December 2026. What one step of M1 does to a state, for every state,
reached or not: I1 of `pages/joint-check-m1.md` ("the frame"). A step changes
no layer but the one its act is on (`step_get_ne`); it puts its act, with its
verdict, at the end of that layer's line and adds nothing else to any line
(`step_line`); a refused act changes nothing but that line (`step_refused`);
who is here changes only at an entry (`effect_here`). Within a layer, no
effect touches the line (`effect_line`), only a write changes what a layer
says (`effect_says`), and only seven kinds of act touch what a layer says or
rests on (`Act.shapes`, `effect_keeps`).

No library is used beyond Lean's own.
-/
namespace Softland.M1

theorem addGrant_cases (s : St) (L : Layer) (w q : Party) (dd : D) (over : Option Thing) (lent : Bool) :
    addGrant s L w q dd over lent = s ∨ ∃ g : Grant, g.to = q ∧ g.deed = dd ∧
      addGrant s L w q dd over lent = s.set L { s.get L with grants := (s.get L).grants ++ [g] } := by
  unfold addGrant
  dsimp only
  split
  · exact Or.inl rfl
  · exact Or.inr ⟨_, rfl, rfl, rfl⟩

/-- What a voice does: it sets its own layer to one that keeps the line, what it says,
what it rests on and its point; whoever holds after it held before or is the one let in;
and every "may" after it is one that was there, but for what it hangs on. -/
theorem voiceEffect_cases (s : St) (w : Party) (L : Layer) (v : Vc) :
    ∃ ls, voiceEffect s w L v = s.set L ls ∧
      ls.line = (s.get L).line ∧ ls.says = (s.get L).says ∧ ls.below = (s.get L).below ∧
      ls.point = (s.get L).point ∧
      (∀ p ∈ ls.holders, p ∈ (s.get L).holders ∨ v = .letIn p) ∧
      (∀ g ∈ ls.grants, ∃ g' ∈ (s.get L).grants, g'.to = g.to ∧ g'.deed = g.deed) := by
  unfold voiceEffect
  cases v with
  | letIn p =>
    simp only
    split
    · refine ⟨_, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
      · intro r hr
        simp only [letInLS, prune_holders, dropMotion] at hr
        rcases (mem_insertP _ _ _).mp hr with h | h
        · exact Or.inr (by rw [h])
        · exact Or.inl h
      · intro g hg
        have hg' := prune_grants_sub _ g hg
        simp only [dropMotion, List.mem_map, List.mem_filter] at hg'
        obtain ⟨g', ⟨hg'm, _⟩, rfl⟩ := hg'
        exact ⟨g', hg'm, rfl, rfl⟩
    · refine ⟨_, rfl, rfl, rfl, rfl, rfl, fun p hp => Or.inl hp, fun g hg => ⟨g, hg, rfl, rfl⟩⟩
  | setNumber n =>
    simp only
    split
    · exact ⟨_, rfl, rfl, rfl, rfl, rfl, fun p hp => Or.inl hp, fun g hg => ⟨g, hg, rfl, rfl⟩⟩
    · exact ⟨_, rfl, rfl, rfl, rfl, rfl, fun p hp => Or.inl hp, fun g hg => ⟨g, hg, rfl, rfl⟩⟩
  | endHolding p =>
    simp only
    split
    · refine ⟨_, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
      · intro r hr
        simp only [endHoldingLS, prune_holders, dropMotion] at hr
        exact Or.inl (List.mem_of_mem_erase hr)
      · intro g hg
        have := prune_grants_sub _ g hg
        exact ⟨g, this, rfl, rfl⟩
    · exact ⟨_, rfl, rfl, rfl, rfl, rfl, fun p hp => Or.inl hp, fun g hg => ⟨g, hg, rfl, rfl⟩⟩

theorem closeEffect_cases (s : St) (w : Party) (L : Layer) :
    ∃ ls, closeEffect s w L = s.set L ls ∧
      ls.line = (s.get L).line ∧ ls.says = (s.get L).says ∧ ls.below = (s.get L).below ∧
      ls.point = (s.get L).point ∧
      (∀ p ∈ ls.holders, p ∈ (s.get L).holders) ∧
      (∀ g ∈ ls.grants, g ∈ (s.get L).grants) := by
  unfold closeEffect
  simp only
  split
  · refine ⟨_, rfl, rfl, rfl, rfl, rfl, ?_, ?_⟩
    · intro p hp; simp at hp
    · intro g hg
      have := prune_grants_sub _ g hg
      exact (List.mem_filter.mp this).1
  · exact ⟨_, rfl, rfl, rfl, rfl, rfl, fun p hp => hp, fun g hg => hg⟩


/-- Every layer but `L` is as it was. -/
def OnlyAt (s t : St) (L : Layer) : Prop := ∀ M, M ≠ L → t.get M = s.get M

theorem OnlyAt.refl (s : St) (L : Layer) : OnlyAt s s L := fun _ _ => rfl
theorem OnlyAt.trans {s t u : St} {L : Layer} (h1 : OnlyAt s t L) (h2 : OnlyAt t u L) : OnlyAt s u L :=
  fun M hM => (h2 M hM).trans (h1 M hM)
theorem OnlyAt.set (s : St) (L : Layer) (ls : LS) : OnlyAt s (s.set L ls) L :=
  fun _ hM => St.get_set_ne s ls hM
theorem OnlyAt.modify (s : St) (L : Layer) (f : LS → LS) : OnlyAt s (s.modify L f) L :=
  fun _ hM => St.get_modify_ne s f hM

theorem OnlyAt.addGrant (s : St) (L : Layer) (w q : Party) (dd : D) (over : Option Thing) (lent : Bool) :
    OnlyAt s (addGrant s L w q dd over lent) L := by
  rcases addGrant_cases s L w q dd over lent with h | ⟨g, _, _, h⟩ <;> rw [h]
  · exact OnlyAt.refl s L
  · exact OnlyAt.set _ _ _

theorem effect_onlyAt (s : St) (a : Act) : OnlyAt s (effect s a) a.line := by
  cases a with
  | give w L q dd over i => exact OnlyAt.addGrant s L w q dd over false
  | lend w L q dd over i => exact OnlyAt.addGrant s L w q dd over true
  | voice w L v i =>
    obtain ⟨ls, h, -⟩ := voiceEffect_cases s w L v
    show OnlyAt s (voiceEffect s w L v) L
    rw [h]; exact OnlyAt.set _ _ _
  | close w L i =>
    obtain ⟨ls, h, -⟩ := closeEffect_cases s w L
    show OnlyAt s (closeEffect s w L) L
    rw [h]; exact OnlyAt.set _ _ _
  | enter w =>
    intro M hM
    exact St.get_modify_ne _ _ hM
  | letAnswer w L g i =>
    simp only [effect]
    have h1 := OnlyAt.addGrant s L w g .see none true
    split
    · exact h1.trans (OnlyAt.set _ _ _)
    · exact h1
  | write => exact OnlyAt.modify _ _ _
  | endMay => exact OnlyAt.set _ _ _
  | leave => exact OnlyAt.set _ _ _
  | make => exact OnlyAt.modify _ _ _
  | restOn => exact OnlyAt.modify _ _ _
  | stopResting => exact OnlyAt.modify _ _ _
  | stay => exact OnlyAt.modify _ _ _
  | follow => exact OnlyAt.modify _ _ _
  | bringUp => exact OnlyAt.modify _ _ _
  | begin => exact OnlyAt.refl _ _
  | ask => exact OnlyAt.refl _ _
  | askAbout => exact OnlyAt.refl _ _
  | reply => exact OnlyAt.refl _ _
  | replyCode => exact OnlyAt.refl _ _
  | extra => exact OnlyAt.refl _ _

/-- What `F` reads of each layer is as it was. -/
def Keeps {α : Type} (F : LS → α) (s t : St) : Prop := ∀ M, F (t.get M) = F (s.get M)

theorem Keeps.refl {α : Type} (F : LS → α) (s : St) : Keeps F s s := fun _ => rfl
theorem Keeps.trans {α : Type} {F : LS → α} {s t u : St} (h1 : Keeps F s t) (h2 : Keeps F t u) :
    Keeps F s u := fun M => (h2 M).trans (h1 M)
theorem Keeps.set {α : Type} {F : LS → α} (s : St) (L : Layer) (ls : LS) (h : F ls = F (s.get L)) :
    Keeps F s (s.set L ls) := by
  intro M
  rw [St.get_set]
  split
  · subst M; exact h
  · rfl
theorem Keeps.modify {α : Type} {F : LS → α} (s : St) (L : Layer) (f : LS → LS) (h : ∀ x, F (f x) = F x) :
    Keeps F s (s.modify L f) := Keeps.set s L _ (h _)

/-- The acts that change what a layer says or what it rests on: a write, an entry, a
making, and the four acts on what a layer rests on. -/
def Act.shapes : Act → Bool
  | .write .. | .enter _ | .make .. | .restOn .. | .stopResting .. | .stay .. | .follow .. => true
  | _ => false

/-- Every other act keeps, in every layer, the line, what it says and what it rests on. -/
theorem effect_keeps {α : Type} (F : LS → α)
    (hF : ∀ ls ls' : LS, ls'.line = ls.line → ls'.says = ls.says → ls'.below = ls.below → F ls' = F ls)
    (s : St) (a : Act) (ha : a.shapes = false) : Keeps F s (effect s a) := by
  have hAdd : ∀ L w q dd over lent, Keeps F s (addGrant s L w q dd over lent) := by
    intro L w q dd over lent
    rcases addGrant_cases s L w q dd over lent with h | ⟨g, _, _, h⟩ <;> rw [h]
    · exact Keeps.refl F s
    · exact Keeps.set _ _ _ (hF _ _ rfl rfl rfl)
  cases a with
  | give w L q dd over i => exact hAdd L w q dd over false
  | lend w L q dd over i => exact hAdd L w q dd over true
  | voice w L v i =>
    obtain ⟨ls, h, h1, h2, h3, -⟩ := voiceEffect_cases s w L v
    show Keeps F s (voiceEffect s w L v)
    rw [h]; exact Keeps.set _ _ _ (hF _ _ h1 h2 h3)
  | close w L i =>
    obtain ⟨ls, h, h1, h2, h3, -⟩ := closeEffect_cases s w L
    show Keeps F s (closeEffect s w L)
    rw [h]; exact Keeps.set _ _ _ (hF _ _ h1 h2 h3)
  | letAnswer w L g i =>
    simp only [effect]
    have h1 := hAdd L w g .see none true
    split
    · exact h1.trans (Keeps.set _ _ _ (hF _ _ rfl rfl rfl))
    · exact h1
  | endMay => exact Keeps.set _ _ _ (hF _ _ rfl rfl rfl)
  | leave => exact Keeps.set _ _ _ (hF _ _ rfl rfl rfl)
  | bringUp => exact Keeps.modify _ _ _ (fun _ => hF _ _ rfl rfl rfl)
  | begin => exact Keeps.refl _ _
  | ask => exact Keeps.refl _ _
  | askAbout => exact Keeps.refl _ _
  | reply => exact Keeps.refl _ _
  | replyCode => exact Keeps.refl _ _
  | extra => exact Keeps.refl _ _
  | write => simp [Act.shapes] at ha
  | enter => simp [Act.shapes] at ha
  | make => simp [Act.shapes] at ha
  | restOn => simp [Act.shapes] at ha
  | stopResting => simp [Act.shapes] at ha
  | stay => simp [Act.shapes] at ha
  | follow => simp [Act.shapes] at ha

/-- **No effect touches a line**: the step alone puts the act on its line. -/
theorem effect_line (s : St) (a : Act) : Keeps LS.line s (effect s a) := by
  cases h : a.shapes
  · exact effect_keeps LS.line (fun _ _ h1 _ _ => h1) s a h
  · cases a with
    | enter w =>
      intro M
      show ((({ s with here := insertP w s.here } : St).modify _ _).get M).line = _
      rw [St.get_modify]; split
      · subst M; rfl
      · rfl
    | write => exact Keeps.modify _ _ _ (fun _ => rfl)
    | make => exact Keeps.modify _ _ _ (fun _ => rfl)
    | restOn => exact Keeps.modify _ _ _ (fun _ => rfl)
    | stopResting => exact Keeps.modify _ _ _ (fun _ => rfl)
    | stay => exact Keeps.modify _ _ _ (fun _ => rfl)
    | follow => exact Keeps.modify _ _ _ (fun _ => rfl)
    | _ => simp [Act.shapes] at h

/-- Only a write changes what a layer says. -/
theorem effect_says (s : St) (a : Act) (hw : ∀ w L ch i, a ≠ .write w L ch i) :
    Keeps LS.says s (effect s a) := by
  cases h : a.shapes
  · exact effect_keeps LS.says (fun _ _ _ h2 _ => h2) s a h
  · cases a with
    | enter w =>
      intro M
      show ((({ s with here := insertP w s.here } : St).modify _ _).get M).says = _
      rw [St.get_modify]; split
      · subst M; rfl
      · rfl
    | write w L ch i => exact absurd rfl (hw w L ch i)
    | make => exact Keeps.modify _ _ _ (fun _ => rfl)
    | restOn => exact Keeps.modify _ _ _ (fun _ => rfl)
    | stopResting => exact Keeps.modify _ _ _ (fun _ => rfl)
    | stay => exact Keeps.modify _ _ _ (fun _ => rfl)
    | follow => exact Keeps.modify _ _ _ (fun _ => rfl)
    | _ => simp [Act.shapes] at h

theorem effect_write_says (s : St) (w : Party) (L M : Layer) (ch : List (Thing × S)) (i : Nat) :
    ((effect s (.write w L ch i)).get M).says =
      if M = L then applyCh (s.get L).says ch else (s.get M).says := by
  show ((s.modify L _).get M).says = _
  rw [St.get_modify]; split <;> rfl

/-- Who is here changes only at an entry. -/
theorem effect_here (s : St) (a : Act) (ha : ∀ w, a ≠ .enter w) : (effect s a).here = s.here := by
  cases a with
  | enter w => exact absurd rfl (ha w)
  | give w L q dd over i =>
    rcases addGrant_cases s L w q dd over false with h | ⟨g, _, _, h⟩
    · show (addGrant s L w q dd over false).here = _; rw [h]
    · show (addGrant s L w q dd over false).here = _; rw [h]; rfl
  | lend w L q dd over i =>
    rcases addGrant_cases s L w q dd over true with h | ⟨g, _, _, h⟩
    · show (addGrant s L w q dd over true).here = _; rw [h]
    · show (addGrant s L w q dd over true).here = _; rw [h]; rfl
  | voice w L v i =>
    obtain ⟨ls, h, -⟩ := voiceEffect_cases s w L v
    show (voiceEffect s w L v).here = _; rw [h]; rfl
  | close w L i =>
    obtain ⟨ls, h, -⟩ := closeEffect_cases s w L
    show (closeEffect s w L).here = _; rw [h]; rfl
  | letAnswer w L g i =>
    simp only [effect]
    have : (addGrant s L w g .see none true).here = s.here := by
      rcases addGrant_cases s L w g .see none true with h | ⟨g, _, _, h⟩ <;> rw [h]; rfl
    split
    · exact this
    · exact this
  | _ => rfl

theorem effect_enter_here (s : St) (w : Party) : (effect s (.enter w)).here = insertP w s.here := rfl

/-! ## The step -/

theorem step_eq (c : Code) (s : St) (a : Act) :
    step c s a = (if judge c s a then effect s a else s).modify a.line
      (fun ls => { ls with line := ls.line ++ [⟨a, judge c s a⟩] }) := rfl

/-- **I1, the frame**: a step leaves every layer but its act's own as it was. -/
theorem step_get_ne (c : Code) (s : St) (a : Act) {M : Layer} (h : M ≠ a.line) :
    (step c s a).get M = s.get M := by
  rw [step_eq, St.get_modify_ne _ _ h]
  split
  · exact effect_onlyAt s a M h
  · rfl

theorem step_line (c : Code) (s : St) (a : Act) (M : Layer) :
    ((step c s a).get M).line =
      (s.get M).line ++ (if M = a.line then [⟨a, judge c s a⟩] else []) := by
  rw [step_eq, St.get_modify]
  have hl : ((if judge c s a then effect s a else s).get M).line = (s.get M).line := by
    split
    · exact effect_line s a M
    · rfl
  by_cases hM : M = a.line
  · simp only [hM, ite_true]
    rw [← hM, hl]
  · simp only [hM, ite_false, List.append_nil]
    exact hl

/-- A refused act changes nothing but its own line. -/
theorem step_refused (c : Code) (s : St) (a : Act) (h : judge c s a = false) :
    step c s a = s.modify a.line (fun ls => { ls with line := ls.line ++ [⟨a, false⟩] }) := by
  rw [step_eq, h]; rfl

theorem onLine_step (c : Code) (s : St) (a b : Act) :
    onLine (step c s a) b = true ↔ onLine s b = true ∨ b = a := by
  unfold onLine
  rw [step_line]
  by_cases hb : b = a
  · subst hb; simp
  · by_cases hl : b.line = a.line
    · have hb' : ¬ a = b := fun e => hb e.symm
      simp [hl, hb, hb']
    · simp [hl, hb]
/-! ## What a layer says -/

theorem step_says (c : Code) (s : St) (a : Act) (M : Layer) :
    ((step c s a).get M).says = ((if judge c s a then effect s a else s).get M).says := by
  rw [step_eq, St.get_modify]
  split
  · subst M; rfl
  · rfl

/-- What a layer says at a thing moves only by a heard write that names the thing. -/
theorem says_step_of_ne (c : Code) (s : St) (a : Act) (L : Layer) (x : Thing)
    (h : saysB (step c s a) L x ≠ saysB s L x) :
    ∃ w ch i, a = .write w L ch i ∧ judge c s a = true ∧ ∃ e ∈ ch, e.1 = x := by
  unfold saysB at h
  rw [step_says] at h
  by_cases hj : judge c s a = true
  · simp only [hj, ite_true] at h
    cases a with
    | write w L' ch i =>
      rw [effect_write_says] at h
      by_cases hL : L = L'
      · subst hL
        refine ⟨w, ch, i, rfl, hj, ?_⟩
        apply Classical.byContradiction
        intro hn
        apply h
        simp only [ite_true]
        exact lookupS_applyCh_of_not_mem x ch _ (fun e he hx => hn ⟨e, he, hx⟩)
      · simp [hL] at h
    | _ =>
      exfalso; apply h
      rw [effect_says s _ (by intro _ _ _ _ h; cases h)]
  · simp [hj] at h

end Softland.M1
