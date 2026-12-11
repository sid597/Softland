import Softland.M1.Proofs.Frame

/-!
# M1 proofs: what holds at every state a history reaches

RUN 2, 11 December 2026. Four invariants of M1 at d5, each proved to hold at
the first start and to be kept by every step (from inside or not), so that
they hold after every history (`inv_run`, `inv_of_reach`):

* `SaysReplayed`: **I2** of `pages/joint-check-m1.md`. What a layer says is,
  as a list, the replay of the heard acts of its line.
* `StaysOnLine`: the part of **I10** that the sentences here need. Where a
  layer stays at point `n` of a layer it rests on, `n` is at most the length
  of that layer's line (so the newest act on a line is never read by a stay).
* `HereRule`: the part of **I4** they need. The first person is here, and a
  person whose entry is on its line is here.
* `PresentHere`: what **I12** leans on, for every layer and not only G. A
  person who holds a layer, or was given or lent anything in it, is here.

No library is used beyond Lean's own.
-/
namespace Softland.M1

/-- The layers at the first start: G, the first person's own, and no other. -/
theorem birth_get (L : Layer) :
    birth.get L =
      if L = .ground then
        ({ line := [⟨beginAct firstPerson bound0, true⟩], says := [(.bound, .value bound0)],
           holders := [firstPerson] } : LS)
      else if L = .own firstPerson then
        ({ holders := [firstPerson], below := [(.ground, none)] } : LS)
      else {} := by
  unfold birth birthWith St.get
  simp only [find_insertL]
  by_cases h1 : L = .ground
  · subst h1; simp
  · by_cases h2 : L = .own firstPerson
    · subst h2; simp
    · have h1' : ¬ Layer.ground = L := fun e => h1 e.symm
      have h2' : ¬ Layer.own firstPerson = L := fun e => h2 e.symm
      simp [h1, h2, h1', h2']

theorem birth_here : birth.here = [firstPerson] := rfl

/-! ## I2: what a layer says is its line replayed -/

/-- **I2.** In every layer, what it says is the replay of the heard acts of its
line (for G, from the first start's act). -/
def SaysReplayed (s : St) : Prop := ∀ L, (s.get L).says = replay (s.get L).line []

theorem saysReplayed_birth : SaysReplayed birth := by
  intro L
  rw [birth_get]
  split
  · rfl
  · split <;> rfl

theorem judge_begin (c : Code) (s : St) (w f : Party) (b : Nat) : judge c s (.begin w f b) = false := by
  simp [judge, judgeRule]

theorem saysReplayed_step (c : Code) (s : St) (a : Act) (h : SaysReplayed s) :
    SaysReplayed (step c s a) := by
  intro L
  rw [step_says, step_line]
  by_cases hL : L = a.line
  · subst hL
    simp only [ite_true]
    rw [replay_append, ← h a.line]
    simp only [replay]
    by_cases hj : judge c s a = true
    · simp only [hj, ite_true]
      cases a with
      | write w L ch i => rw [effect_write_says]; simp [Act.line]
      | begin w f b => simp [judge_begin] at hj
      | _ => rw [effect_says s _ (by intro _ _ _ _ h; cases h)]
    · simp [hj]
  · simp only [hL, ite_false, List.append_nil]
    split
    · rw [effect_onlyAt s a L hL]; exact h L
    · exact h L


/-! ## Part of I10: a point where a layer stays is on the line it stays on -/

theorem effect_below (s : St) (a : Act) (L B : Layer) (n : Nat)
    (h : (B, some n) ∈ ((effect s a).get L).below) :
    (B, some n) ∈ (s.get L).below ∨ n ≤ (s.get B).line.length := by
  cases hs : a.shapes
  · left
    rw [effect_keeps LS.below (fun _ _ _ _ h3 => h3) s a hs L] at h
    exact h
  · cases a with
    | write w L' ch i =>
      left
      have := Keeps.modify (F := LS.below) s L' (fun ls => { ls with says := applyCh ls.says ch }) (fun _ => rfl) L
      rw [← this]; exact h
    | enter w =>
      left
      change (B, some n) ∈ ((({ s with here := insertP w s.here } : St).modify _ _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · simp at h
      · exact h
    | make w L' i =>
      left
      change (B, some n) ∈ ((s.modify L' _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · simp at h
      · exact h
    | restOn w L' B' i =>
      left
      change (B, some n) ∈ ((s.modify L' _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · subst L; simpa using h
      · exact h
    | stopResting w L' B' i =>
      left
      change (B, some n) ∈ ((s.modify L' _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · subst L; exact (List.mem_filter.mp h).1
      · exact h
    | stay w L' B' b i =>
      change (B, some n) ∈ ((s.modify L' _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · subst L
        simp only [setStay, List.mem_map] at h
        obtain ⟨e, he, hee⟩ := h
        by_cases hb : e.1 = B'
        · right
          simp only [hb, beq_self_eq_true, ite_true, Prod.mk.injEq, Option.some.injEq] at hee
          obtain ⟨rfl, rfl⟩ := hee
          exact pointOf_le s _ b
        · left
          have : (e.1 == B') = false := by simpa using hb
          simp only [this] at hee
          rw [← hee]; exact he
      · exact Or.inl h
    | follow w L' B' i =>
      left
      change (B, some n) ∈ ((s.modify L' _).get L).below at h
      rw [St.get_modify] at h
      split at h
      · subst L
        simp only [setStay, List.mem_map] at h
        obtain ⟨e, he, hee⟩ := h
        by_cases hb : e.1 = B'
        · simp [hb] at hee
        · have : (e.1 == B') = false := by simpa using hb
          simp only [this] at hee
          rw [← hee]; exact he
      · exact h
    | _ => simp [Act.shapes] at hs

/-- **Part of I10.** Where a layer stays at point `n` of a layer it rests on, `n`
is at most the length of that layer's line. -/
def StaysOnLine (s : St) : Prop :=
  ∀ L B n, (B, some n) ∈ (s.get L).below → n ≤ (s.get B).line.length

theorem staysOnLine_birth : StaysOnLine birth := by
  intro L B n h
  rw [birth_get] at h
  split at h
  · simp at h
  · split at h <;> simp at h

theorem step_below (c : Code) (s : St) (a : Act) (M : Layer) :
    ((step c s a).get M).below = ((if judge c s a then effect s a else s).get M).below := by
  rw [step_eq, St.get_modify]
  split
  · subst M; rfl
  · rfl

theorem line_length_le_step (c : Code) (s : St) (a : Act) (M : Layer) :
    (s.get M).line.length ≤ ((step c s a).get M).line.length := by
  rw [step_line]; simp

theorem staysOnLine_step (c : Code) (s : St) (a : Act) (h : StaysOnLine s) :
    StaysOnLine (step c s a) := by
  intro L B n hm
  rw [step_below] at hm
  refine Nat.le_trans ?_ (line_length_le_step c s a B)
  split at hm
  · rcases effect_below s a L B n hm with h1 | h1
    · exact h L B n h1
    · exact h1
  · exact h L B n hm


/-! ## Who is here (part of I4), and who is here in G (part of I12) -/

theorem judgeRule_of_judge {c : Code} {s : St} {a : Act} (h : judge c s a = true) :
    judgeRule c s a = true := by
  simp only [judge, Bool.and_eq_true] at h
  exact h.2

/-- The party holds the layer, or a "may" in it was given or lent to her. -/
def Present (ls : LS) (p : Party) : Prop := p ∈ ls.holders ∨ ∃ g ∈ ls.grants, g.to = p

theorem present_of_set {s : St} {L M : Layer} {ls : LS} {p : Party}
    (h : Present ((s.set L ls).get M) p) (hL : M = L → Present ls p → Present (s.get L) p ∨ Q) :
    Present (s.get M) p ∨ Q := by
  rw [St.get_set] at h
  split at h
  · subst M; exact hL rfl h
  · exact Or.inl h

theorem not_person_of_borrows {q : Party} (h : q.borrows = true) : q.isPerson = false := by
  cases q with
  | mk k n => cases k <;> simp_all [Party.borrows, Party.isPerson]

/-- **Whoever a heard act makes present in a layer** was present there before, or her
entry was on its line, or the act is her entry. -/
theorem effect_present (c : Code) (s : St) (a : Act) (hj : judge c s a = true)
    (L : Layer) (p : Party) (hp : p.isPerson = true) (h : Present ((effect s a).get L) p) :
    Present (s.get L) p ∨ onLine s (entryOf p) = true ∨ a = .enter p := by
  have hr := judgeRule_of_judge hj
  have addG : ∀ L' w q dd over lent, (q = p → onLine s (entryOf p) = true) →
      Present ((addGrant s L' w q dd over lent).get L) p →
      Present (s.get L) p ∨ onLine s (entryOf p) = true ∨ a = .enter p := by
    intro L' w q dd over lent hq h
    rcases addGrant_cases s L' w q dd over lent with he | ⟨g, hgq, _, he⟩
    · rw [he] at h; exact Or.inl h
    · rw [he] at h
      rcases present_of_set (Q := onLine s (entryOf p) = true ∨ a = .enter p) h (by
        intro hM hpr
        rcases hpr with hh | ⟨g', hg', hto⟩
        · exact Or.inl (Or.inl hh)
        · rcases List.mem_append.mp hg' with hg' | hg'
          · exact Or.inl (Or.inr ⟨g', hg', hto⟩)
          · simp at hg'; subst hg'
            exact Or.inr (Or.inl (hq (hgq.symm.trans hto)))) with h1 | h1
      · exact Or.inl h1
      · exact Or.inr h1
  cases a with
  | give w L' q dd over i =>
    apply addG L' w q dd over false _ h
    intro hq; subst hq
    simp only [judgeRule, hp, ite_true, Bool.and_eq_true] at hr
    exact hr.1.1.2
  | lend w L' q dd over i =>
    apply addG L' w q dd over true _ h
    intro hq; subst hq
    simp only [judgeRule, Bool.and_eq_true] at hr
    rw [not_person_of_borrows hr.1.1] at hp
    cases hp
  | letAnswer w L' g i =>
    simp only [effect] at h
    have hg : g = p → onLine s (entryOf p) = true := by
      intro hq; subst hq
      simp only [judgeRule, Bool.and_eq_true, beq_iff_eq] at hr
      have hk := hr.2
      cases g with
      | mk k n => simp [Party.isPerson] at hp; subst hp; simp at hk
    split at h
    · rename_i gr _
      apply addG L' w g .see none true hg
      rw [St.get_set] at h
      split at h
      · subst L; exact h
      · exact h
    · exact addG L' w g .see none true hg h
  | voice w L' v i =>
    obtain ⟨ls, he, -, -, -, -, hh, hg⟩ := voiceEffect_cases s w L' v
    change Present ((voiceEffect s w L' v).get L) p at h
    rw [he] at h
    rcases present_of_set (Q := onLine s (entryOf p) = true ∨ Act.voice w L' v i = .enter p) h (by
      intro _ hpr
      rcases hpr with hh' | ⟨g', hg', hto⟩
      · rcases hh p hh' with h1 | h1
        · exact Or.inl (Or.inl h1)
        · subst h1
          simp only [judgeRule, Bool.and_eq_true] at hr
          exact Or.inr (Or.inl hr.2.2)
      · obtain ⟨g'', hg'', hto', -⟩ := hg g' hg'
        exact Or.inl (Or.inr ⟨g'', hg'', hto'.trans hto⟩)) with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  | close w L' i =>
    obtain ⟨ls, he, -, -, -, -, hh, hg⟩ := closeEffect_cases s w L'
    change Present ((closeEffect s w L').get L) p at h
    rw [he] at h
    rcases present_of_set (Q := False) h (by
      intro _ hpr
      rcases hpr with hh' | ⟨g', hg', hto⟩
      · exact Or.inl (Or.inl (hh p hh'))
      · exact Or.inl (Or.inr ⟨g', hg g' hg', hto⟩)) with h1 | h1
    · exact Or.inl h1
    · exact h1.elim
  | endMay w L' q dd over src i =>
    change Present ((s.set L' _).get L) p at h
    rcases present_of_set (Q := False) h (by
      intro _ hpr
      rcases hpr with hh' | ⟨g', hg', hto⟩
      · exact Or.inl (Or.inl hh')
      · have := prune_grants_sub _ g' hg'
        exact Or.inl (Or.inr ⟨g', (List.mem_filter.mp this).1, hto⟩)) with h1 | h1
    · exact Or.inl h1
    · exact h1.elim
  | leave w L' i =>
    change Present ((s.set L' _).get L) p at h
    rcases present_of_set (Q := False) h (by
      intro _ hpr
      rcases hpr with hh' | ⟨g', hg', hto⟩
      · exact Or.inl (Or.inl (List.mem_of_mem_erase hh'))
      · have := prune_grants_sub _ g' hg'
        exact Or.inl (Or.inr ⟨g', this, hto⟩)) with h1 | h1
    · exact Or.inl h1
    · exact h1.elim
  | enter w =>
    change Present ((({ s with here := insertP w s.here } : St).modify _ _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L
      rcases h with hh | ⟨g', hg', hto⟩
      · simp at hh; subst hh; exact Or.inr (Or.inr rfl)
      · exact Or.inl (Or.inr ⟨g', hg', hto⟩)
    · exact Or.inl h
  | make w L' i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L
      rcases h with hh | ⟨g', hg', hto⟩
      · simp at hh; subst hh
        simp only [judgeRule, Bool.and_eq_true] at hr
        exact Or.inr (Or.inl hr.1.1.2)
      · exact Or.inl (Or.inr ⟨g', hg', hto⟩)
    · exact Or.inl h
  | write w L' ch i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | restOn w L' B i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | stopResting w L' B i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | stay w L' B b i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | follow w L' B i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | bringUp w L' b i =>
    change Present ((s.modify L' _).get L) p at h
    rw [St.get_modify] at h
    split at h
    · subst L; exact Or.inl h
    · exact Or.inl h
  | begin => exact Or.inl h
  | ask => exact Or.inl h
  | askAbout => exact Or.inl h
  | reply => exact Or.inl h
  | replyCode => exact Or.inl h
  | extra => exact Or.inl h


theorem step_here (c : Code) (s : St) (a : Act) :
    (step c s a).here = (if judge c s a then effect s a else s).here := by
  rw [step_eq]; rfl

/-- Nobody who is here stops being here. -/
theorem here_step (c : Code) (s : St) (a : Act) (p : Party) (h : p ∈ s.here) :
    p ∈ (step c s a).here := by
  rw [step_here]
  split
  · cases a with
    | enter w => rw [effect_enter_here]; exact (mem_insertP _ _ _).mpr (Or.inr h)
    | _ => rw [effect_here s _ (by intro _ h; cases h)]; exact h
  · exact h

theorem here_step_enter (c : Code) (s : St) (w : Party) (hj : judge c s (.enter w) = true) :
    w ∈ (step c s (.enter w)).here := by
  rw [step_here, hj]; simp only [ite_true]; rw [effect_enter_here]
  exact (mem_insertP _ _ _).mpr (Or.inl rfl)

theorem step_present (c : Code) (s : St) (a : Act) (L : Layer) (p : Party) :
    Present ((step c s a).get L) p ↔ Present ((if judge c s a then effect s a else s).get L) p := by
  rw [step_eq, St.get_modify]
  split
  · subst L; exact Iff.rfl
  · exact Iff.rfl

/-- **Part of I4.** The first person is here, and every person whose entry is on its
line is here. -/
def HereRule (s : St) : Prop :=
  firstPerson ∈ s.here ∧ ∀ p, p.isPerson = true → onLine s (entryOf p) = true → p ∈ s.here

/-- **Part of I6, I8 and I12.** Every person who holds a layer, or was given anything
in it, is here. -/
def PresentHere (s : St) : Prop :=
  ∀ L p, p.isPerson = true → Present (s.get L) p → p ∈ s.here

theorem hereRule_birth : HereRule birth := by
  refine ⟨by simp [birth_here], ?_⟩
  intro p _ hp
  by_cases hf : p = firstPerson
  · subst hf; simp [birth_here]
  · exfalso
    have he : entryOf p = .enter p := by simp [entryOf, hf]
    rw [he] at hp
    have hl : (Act.enter p).line ≠ .ground := by simp [Act.line]
    have ho : (Act.enter p).line ≠ .own firstPerson := by
      simp only [Act.line, ne_eq, Layer.own.injEq]; exact hf
    simp [onLine, birth_get, hl, ho] at hp

theorem presentHere_birth : PresentHere birth := by
  intro L p _ h
  rw [birth_get] at h
  rw [birth_here]
  split at h
  · rcases h with h | ⟨g, hg, _⟩
    · simpa using h
    · simp at hg
  · split at h
    · rcases h with h | ⟨g, hg, _⟩
      · simpa using h
      · simp at hg
    · rcases h with h | ⟨g, hg, _⟩
      · simp at h
      · simp at hg

theorem hereB_iff (s : St) (p : Party) : hereB s p = true ↔ p.borrows = true ∨ p ∈ s.here := by
  simp [hereB]

theorem hereRule_step (c : Code) (s : St) (a : Act) (h : HereRule s) : HereRule (step c s a) := by
  refine ⟨here_step c s a _ h.1, ?_⟩
  intro p hp hl
  rcases (onLine_step c s a _).mp hl with hl | hl
  · exact here_step c s a p (h.2 p hp hl)
  · by_cases hf : p = firstPerson
    · subst hf; exact here_step c s a _ h.1
    · have he : entryOf p = .enter p := by simp [entryOf, hf]
      rw [he] at hl; subst hl
      cases hj : judge c s (.enter p)
      · have hj' : onLine s (.enter p) = true ∨ hereB s p = true := by
          cases h1 : onLine s (.enter p) <;> cases h2 : hereB s p <;>
            simp_all [judge, judgeRule, Act.startsIt]
        rcases hj' with hj | hj
        · exact here_step c s _ p (h.2 p hp (by rw [he]; exact hj))
        · rcases (hereB_iff s p).mp hj with hb | hb
          · rw [not_person_of_borrows hb] at hp; cases hp
          · exact here_step c s _ p hb
      · exact here_step_enter c s p hj

theorem presentHere_step (c : Code) (s : St) (a : Act) (hr : HereRule s) (h : PresentHere s) :
    PresentHere (step c s a) := by
  intro L p hp hpr
  rw [step_present] at hpr
  split at hpr
  · rename_i hj
    rcases effect_present c s a hj L p hp hpr with h1 | h1 | h1
    · exact here_step c s a p (h L p hp h1)
    · exact here_step c s a p (hr.2 p hp h1)
    · subst h1; exact here_step_enter c s p hj
  · exact here_step c s a p (h L p hp hpr)


/-- The invariants proved here, together. -/
def Inv (s : St) : Prop := SaysReplayed s ∧ StaysOnLine s ∧ HereRule s ∧ PresentHere s

theorem inv_birth : Inv birth :=
  ⟨saysReplayed_birth, staysOnLine_birth, hereRule_birth, presentHere_birth⟩

/-- Every step keeps them, from inside or not. -/
theorem inv_step (c : Code) (s : St) (a : Act) (h : Inv s) : Inv (step c s a) :=
  ⟨saysReplayed_step c s a h.1, staysOnLine_step c s a h.2.1, hereRule_step c s a h.2.2.1,
    presentHere_step c s a h.2.2.1 h.2.2.2⟩

/-- They hold at every state that a history from inside reaches, and at every state that
any history reaches. -/
theorem inv_run (c : Code) (h : List Act) : ∀ s, Inv s → Inv (h.foldl (step c) s) := by
  induction h with
  | nil => intro s hs; exact hs
  | cons a h ih => intro s hs; exact ih _ (inv_step c s a hs)

theorem inv_of_reach (c : Code) {s : St} (h : (machine c).Reach birth s) : Inv s := by
  obtain ⟨l, _, rfl⟩ := h
  exact inv_run c l birth inv_birth
end Softland.M1
