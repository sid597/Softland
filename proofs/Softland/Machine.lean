/-!
# The machine, and the kinds of sentence about it

A machine is its states, its acts, and what one act does to a state. A history
is a list of acts, oldest first. `inside` marks the acts that can be sent from
inside, with no deploy. Every sentence below is about all histories from inside.

No library is used here: each proof is by unfolding and induction.
-/

namespace Softland

/-- States `σ`, acts `α`, what one act does to a state (the act is judged by
the state before it), the state at the first start, and which acts can be sent
from inside. -/
structure Machine (σ α : Type) where
  step : σ → α → σ
  birth : σ
  inside : α → Prop

namespace Machine

variable {σ α : Type} (m : Machine σ α)

/-- The state after a history, from a given state. -/
def run (s : σ) (h : List α) : σ := h.foldl m.step s

theorem run_append (s : σ) (h₁ h₂ : List α) :
    m.run s (h₁ ++ h₂) = m.run (m.run s h₁) h₂ := by
  simp [run, List.foldl_append]

/-- A history from inside: every act in it can be sent from inside. -/
abbrev Inside (h : List α) : Prop := ∀ a ∈ h, m.inside a

/-- `t` can be reached from `s` by a history from inside. -/
abbrev Reach (s t : σ) : Prop := ∃ h, m.Inside h ∧ m.run s h = t

theorem reach_refl (s : σ) : m.Reach s s := by
  refine ⟨[], ?_, rfl⟩
  intro a ha
  cases ha

theorem reach_step (s : σ) (a : α) (ha : m.inside a) : m.Reach s (m.step s a) := by
  refine ⟨[a], ?_, rfl⟩
  intro b hb
  have hba : b = a := by simpa using hb
  rw [hba]
  exact ha

theorem reach_trans {s t u : σ} (h₁ : m.Reach s t) (h₂ : m.Reach t u) : m.Reach s u := by
  obtain ⟨a, ha, rfl⟩ := h₁
  obtain ⟨b, hb, rfl⟩ := h₂
  refine ⟨a ++ b, ?_, m.run_append s a b⟩
  intro x hx
  rcases List.mem_append.mp hx with hx | hx
  · exact ha x hx
  · exact hb x hx

/-! ## The sentences -/

/-- **Never.** No history from inside, starting at `s`, ends in `P`. -/
abbrev Never (s : σ) (P : σ → Prop) : Prop := ∀ t, m.Reach s t → ¬ P t

/-- **Can.** Some history from inside, starting at `s`, ends in `P`. -/
abbrev Can (s : σ) (P : σ → Prop) : Prop := ∃ t, m.Reach s t ∧ P t

/-- **Can always.** Wherever a history from inside has led from `s`, `P` can
still be reached. -/
abbrev CanAlways (s : σ) (P : σ → Prop) : Prop := ∀ t, m.Reach s t → m.Can t P

/-- `P` stays once reached: no history from inside leaves it. A thing on the
record is of this kind. -/
abbrev Stays (P : σ → Prop) : Prop := ∀ s t, P s → m.Reach s t → P t

/-- "Never" is "cannot". -/
theorem never_iff_not_can (s : σ) (P : σ → Prop) : m.Never s P ↔ ¬ m.Can s P :=
  ⟨fun h ⟨t, ht, hp⟩ => h t ht hp, fun h t ht hp => h ⟨t, ht, hp⟩⟩

/-- "Can always" is "never never": a thing can always still be reached exactly
when it never becomes unreachable. This is the "not not" of a record that only
grows. -/
theorem canAlways_iff_never_never (s : σ) (P : σ → Prop) :
    m.CanAlways s P ↔ m.Never s (fun t => m.Never t P) := by
  constructor
  · intro h t ht hn
    obtain ⟨u, hu, hp⟩ := h t ht
    exact hn u hu hp
  · intro h t ht
    apply Classical.byContradiction
    intro hc
    exact h t ht (fun u hu hp => hc ⟨u, hu, hp⟩)

/-- Goals combine when the first one stays once reached: can always `P` and
can always `Q` give can always both. -/
theorem canAlways_and {s : σ} {P Q : σ → Prop} (hP : m.Stays P)
    (hp : m.CanAlways s P) (hq : m.CanAlways s Q) :
    m.CanAlways s (fun x => P x ∧ Q x) := by
  intro t ht
  obtain ⟨u, hu, hpu⟩ := hp t ht
  obtain ⟨v, hv, hqv⟩ := hq u (m.reach_trans ht hu)
  exact ⟨v, m.reach_trans hu hv, hP u v hpu hv, hqv⟩

/-! ## Lockouts and steps that cannot be undone -/

/-- A goal that can be reached at `s` and is lost at `t` is lost across a step
that cannot be undone: there is no way back from `t` to `s`. -/
theorem lost_only_one_way {s t : σ} {P : σ → Prop}
    (hc : m.Can s P) (hl : m.Never t P) : ¬ m.Reach t s := by
  intro hts
  obtain ⟨u, hu, hp⟩ := hc
  exact hl u (m.reach_trans hts hu) hp

/-- Every step can be undone, as far as the states can tell. -/
abbrev Undoable : Prop := ∀ s t, m.Reach s t → m.Reach t s

/-- Where every step can be undone, what can be reached can always be reached. -/
theorem canAlways_of_undoable (hu : m.Undoable) {s : σ} {P : σ → Prop}
    (hc : m.Can s P) : m.CanAlways s P := by
  intro t ht
  obtain ⟨u, hsu, hp⟩ := hc
  exact ⟨u, m.reach_trans (hu s t ht) hsu, hp⟩

/-- Where every step can be undone there is no lockout: each goal is either
never reachable or always reachable. -/
theorem never_or_canAlways_of_undoable (hu : m.Undoable) (s : σ) (P : σ → Prop) :
    m.Never s P ∨ m.CanAlways s P := by
  by_cases hc : m.Can s P
  · exact Or.inr (m.canAlways_of_undoable hu hc)
  · exact Or.inl ((m.never_iff_not_can s P).mpr hc)

/-! ## Invariants: the reason behind every "never" -/

/-- A set of states that every act from inside keeps. -/
abbrev Invariant (I : σ → Prop) : Prop := ∀ x a, I x → m.inside a → I (m.step x a)

theorem invariant_run {I : σ → Prop} (hI : m.Invariant I) :
    ∀ (h : List α) (s : σ), I s → m.Inside h → I (m.run s h) := by
  intro h
  induction h with
  | nil => intro s hs _; exact hs
  | cons a h ih =>
    intro s hs hin
    exact ih (m.step s a) (hI s a hs (hin a (by simp)))
      (fun b hb => hin b (by simp [hb]))

/-- Every "never" has a reason that can be written down: a set of states that
holds the start, that every act from inside keeps, and that excludes `P`. And
any such set proves the "never". -/
theorem never_iff_invariant (s : σ) (P : σ → Prop) :
    m.Never s P ↔ ∃ I : σ → Prop, I s ∧ m.Invariant I ∧ ∀ x, I x → ¬ P x := by
  constructor
  · intro h
    refine ⟨fun t => m.Reach s t, m.reach_refl s, ?_, h⟩
    intro x a hx ha
    have hx' : m.Reach s x := hx
    exact m.reach_trans hx' (m.reach_step x a ha)
  · rintro ⟨I, hs, hI, hP⟩ t ⟨h, hin, rfl⟩
    exact hP _ (m.invariant_run hI h s hs hin)

/-! ## More acts from inside -/

/-- The same machine with more acts allowed from inside. A deploy that opens
an act to the inside is a widening. -/
def widen (more : α → Prop) : Machine σ α :=
  { m with inside := fun a => m.inside a ∨ more a }

theorem widen_run (more : α → Prop) (s : σ) (h : List α) :
    (m.widen more).run s h = m.run s h := rfl

theorem reach_widen (more : α → Prop) {s t : σ} (h : m.Reach s t) :
    (m.widen more).Reach s t := by
  obtain ⟨l, hl, rfl⟩ := h
  exact ⟨l, fun a ha => Or.inl (hl a ha), rfl⟩

/-- More acts from inside can only break a "never": one that holds with more
acts holds with fewer. -/
theorem never_of_never_widen (more : α → Prop) {s : σ} {P : σ → Prop}
    (h : (m.widen more).Never s P) : m.Never s P :=
  fun t ht => h t (m.reach_widen more ht)

/-- More acts from inside keep every "can". -/
theorem can_widen (more : α → Prop) {s : σ} {P : σ → Prop} (h : m.Can s P) :
    (m.widen more).Can s P := by
  obtain ⟨t, ht, hp⟩ := h
  exact ⟨t, m.reach_widen more ht, hp⟩

/-! "Can always" goes neither way: more acts can break it and can make it.
Two machines of two states show it. -/

/-- One good state (`true`) and a trap (`false`). From inside only the act
`true` can be sent, and it keeps the state. -/
def trap : Machine Bool Bool where
  step := fun s a => s && a
  birth := true
  inside := fun a => a = true

/-- More acts can break a "can always": the added act leads to a state with no
way back. -/
theorem canAlways_can_break :
    trap.CanAlways true (fun x => x = true) ∧
      ¬ (trap.widen (fun _ => True)).CanAlways true (fun x => x = true) := by
  constructor
  · intro t ht
    obtain ⟨h, hin, rfl⟩ := ht
    have hI : trap.Invariant (fun x => x = true) := by
      intro x a hx ha
      have hx' : x = true := hx
      have ha' : a = true := ha
      subst hx'
      subst ha'
      exact (rfl : (true && true) = true)
    exact ⟨_, trap.reach_refl _, trap.invariant_run hI h true rfl hin⟩
  · intro hca
    have hreach : (trap.widen (fun _ => True)).Reach true false :=
      (trap.widen (fun _ => True)).reach_step true false (Or.inr trivial)
    obtain ⟨u, hu, hp⟩ := hca false hreach
    obtain ⟨h, _, rfl⟩ := hu
    have stuck : ∀ (l : List Bool) (s : Bool), s = false →
        (trap.widen (fun _ => True)).run s l = false := by
      intro l
      induction l with
      | nil => intro s hs; exact hs
      | cons a l ih =>
        intro s hs
        show (trap.widen (fun _ => True)).run ((trap.widen (fun _ => True)).step s a) l = false
        apply ih
        subst hs
        rfl
    have hp' : (trap.widen (fun _ => True)).run false h = true := hp
    rw [stuck h false rfl] at hp'
    cases hp'

/-- A machine in which nothing can be sent from inside. -/
def still : Machine Bool Bool where
  step := fun s a => s || a
  birth := false
  inside := fun _ => False

/-- More acts can make a "can always". -/
theorem canAlways_can_be_made :
    ¬ still.CanAlways false (fun x => x = true) ∧
      (still.widen (fun _ => True)).CanAlways false (fun x => x = true) := by
  constructor
  · intro hca
    obtain ⟨u, hu, hp⟩ := hca false (still.reach_refl false)
    obtain ⟨h, hin, rfl⟩ := hu
    cases h with
    | nil =>
      have hp' : false = true := hp
      cases hp'
    | cons a l => exact hin a (by simp)
  · intro t _
    refine ⟨(still.widen (fun _ => True)).step t true,
      (still.widen (fun _ => True)).reach_step t true (Or.inr trivial), ?_⟩
    show (t || true) = true
    cases t <;> rfl

/-! ## Reaching is a closure -/

/-- All that can be reached from a set of states. -/
abbrev reachFrom (X : σ → Prop) : σ → Prop := fun t => ∃ s, X s ∧ m.Reach s t

theorem subset_reachFrom (X : σ → Prop) (s : σ) (hs : X s) : m.reachFrom X s :=
  ⟨s, hs, m.reach_refl s⟩

theorem reachFrom_mono {X Y : σ → Prop} (hXY : ∀ s, X s → Y s) (t : σ)
    (ht : m.reachFrom X t) : m.reachFrom Y t := by
  obtain ⟨s, hs, hst⟩ := ht
  exact ⟨s, hXY s hs, hst⟩

/-- Closing twice is closing once. -/
theorem reachFrom_idem (X : σ → Prop) (t : σ) :
    m.reachFrom (m.reachFrom X) t ↔ m.reachFrom X t := by
  constructor
  · rintro ⟨u, ⟨s, hs, hsu⟩, hut⟩
    exact ⟨s, hs, m.reach_trans hsu hut⟩
  · intro h
    exact m.subset_reachFrom (m.reachFrom X) t h

end Machine

end Softland
