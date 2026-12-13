/-! Checks for the note "one line, read three ways". Scratch, core Lean only.
    1. A "for all" across two lines has a least restrictive floor exactly when the law
       does not tie the two lines together. A shared count has none.
    2. The state a store must keep is what remains: every store that answers right keeps
       at least that, and that alone is enough.
    3. A "for all" asked as of a point is settled by the past up to that point.
    4. A requirement that asks only for voices stays met; one that asks for a silence does not.
    5. Three layers that fit two by two and agree on all they share, with no picture that
       fits all three. Along a chain this cannot happen. -/

namespace Keepers

/-! ## 1. Across two lines -/
section division
variable {A B : Type}

/-- a floor for two lines: each gate reads its own past only -/
structure Floor (A B : Type) where
  g1 : List A → Prop
  g2 : List B → Prop
  nil1 : g1 []
  nil2 : g2 []

/-- it breaks no never: every pair of pasts it lets happen is lawful -/
def Safe (K : List A → List B → Prop) (F : Floor A B) : Prop :=
  ∀ u v, F.g1 u → F.g2 v → K u v

/-- `G` lets happen no more than `F` -/
def Le (G F : Floor A B) : Prop := (∀ u, G.g1 u → F.g1 u) ∧ (∀ v, G.g2 v → F.g2 v)

/-- the law does not tie the lines together: what each may do alone, they may do together -/
def Splits (K : List A → List B → Prop) : Prop := ∀ u v, K u [] → K [] v → K u v

theorem least_restrictive_iff_splits (K : List A → List B → Prop) (h0 : K [] []) :
    (∃ F : Floor A B, Safe K F ∧ ∀ G : Floor A B, Safe K G → Le G F) ↔ Splits K := by
  constructor
  · rintro ⟨F, hF, hmax⟩ u v hu hv
    have s1 : Safe K (⟨fun u => K u [], fun v => v = [], h0, rfl⟩ : Floor A B) := by
      intro u v hu hv
      have hv' : v = [] := hv
      subst hv'
      exact hu
    have s2 : Safe K (⟨fun u => u = [], fun v => K [] v, rfl, h0⟩ : Floor A B) := by
      intro u v hu hv
      have hu' : u = [] := hu
      subst hu'
      exact hv
    exact hF u v ((hmax _ s1).1 u hu) ((hmax _ s2).2 v hv)
  · intro hs
    refine ⟨⟨fun u => K u [], fun v => K [] v, h0, h0⟩, ?_, ?_⟩
    · intro u v hu hv; exact hs u v hu hv
    · intro G hG
      exact ⟨fun u hu => hG u [] hu G.nil2, fun v hv => hG [] v G.nil1 hv⟩

/-- one thing to spend between two lines -/
def OneToSpend (u v : List Unit) : Prop := u.length + v.length ≤ 1

/-- it has no least restrictive floor: each way of dividing it is a floor, none is the largest -/
theorem shared_count_has_none :
    ¬ ∃ F : Floor Unit Unit, Safe OneToSpend F ∧ ∀ G : Floor Unit Unit, Safe OneToSpend G → Le G F := by
  intro h
  have hs := (least_restrictive_iff_splits OneToSpend (by unfold OneToSpend; decide)).mp h
  have h2 := hs [()] [()] (by unfold OneToSpend; decide) (by unfold OneToSpend; decide)
  exact absurd h2 (by unfold OneToSpend; decide)

/-- the two ways of dividing it are both floors -/
theorem give_it_to_line_one :
    Safe OneToSpend (⟨fun u => u.length ≤ 1, fun v => v = [], by decide, rfl⟩ : Floor Unit Unit) := by
  intro u v hu hv
  have hv' : v = [] := hv
  subst hv'
  have hu' : u.length ≤ 1 := hu
  show u.length + ([] : List Unit).length ≤ 1
  simpa using hu'

theorem give_it_to_line_two :
    Safe OneToSpend (⟨fun u => u = [], fun v => v.length ≤ 1, rfl, by decide⟩ : Floor Unit Unit) := by
  intro u v hu hv
  have hu' : u = [] := hu
  subst hu'
  have hv' : v.length ≤ 1 := hv
  show ([] : List Unit).length + v.length ≤ 1
  simpa using hv'
end division

/-! ## 2. The state is what remains -/
section state
variable {A O S : Type}

/-- what a past still allows and still answers: the outcome after every later run -/
def remains (out : List A → O) (p : List A) : List A → O := fun w => out (p ++ w)

/-- a store: a state, a step for each act, a reading of the state -/
structure Store (A O S : Type) where
  init : S
  step : S → A → S
  read : S → O

def Store.run (M : Store A O S) (p : List A) : S := p.foldl M.step M.init

/-- the store answers as the law says, after every past -/
def Realises (M : Store A O S) (out : List A → O) : Prop := ∀ p, M.read (M.run p) = out p

/-- (a) Every store that answers right keeps at least what remains:
    two pasts that it puts in one state have the same remainder. -/
theorem keeps_at_least (M : Store A O S) (out : List A → O) (h : Realises M out)
    (p q : List A) (e : M.run p = M.run q) : remains out p = remains out q := by
  funext w
  show out (p ++ w) = out (q ++ w)
  rw [← h (p ++ w), ← h (q ++ w)]
  have e' : p.foldl M.step M.init = q.foldl M.step M.init := e
  simp only [Store.run, List.foldl_append, e']

/-- (b) What remains is itself a store: its state is a function of the past alone. -/
def remStore (out : List A → O) : Store A O (List A → O) where
  init := out
  step := fun r a => fun w => r (a :: w)
  read := fun r => r []

theorem fold_rem (r : List A → O) (p : List A) :
    p.foldl (fun r a => fun w => r (a :: w)) r = fun w => r (p ++ w) := by
  induction p generalizing r with
  | nil => rfl
  | cons a p ih => simp only [List.foldl_cons]; rw [ih]; rfl

theorem state_is_what_remains (out : List A → O) (p : List A) :
    (remStore out).run p = remains out p := fold_rem out p

theorem what_remains_is_enough (out : List A → O) : Realises (remStore out) out := by
  intro p
  have h : (remStore out).run p = fun w => out (p ++ w) := fold_rem out p
  show ((remStore out).run p) [] = out p
  rw [h]; simp
end state

/-! ## 3. As of a point -/

/-- a question about a line's whole past, asked "as of point n", is settled by its first n acts:
    nothing that lands later changes the answer -/
theorem sealed {A O : Type} (q : List A → O) (n : Nat) (l later : List A) (h : n ≤ l.length) :
    q ((l ++ later).take n) = q (l.take n) := by
  rw [List.take_append_of_le_length h]

/-! ## 4. Voices and silences -/

/-- a requirement that only asks for voices, once met, stays met whatever else arrives -/
theorem met_stays_met {P : Type} (Φ : (P → Bool) → Bool)
    (mono : ∀ W W' : P → Bool, (∀ p, W p = true → W' p = true) → Φ W = true → Φ W' = true)
    (W V : P → Bool) (h : Φ W = true) : Φ (fun p => W p || V p) = true :=
  mono W _ (fun p hp => by simp [hp]) h

/-- "the first two voices, and no word from the third": met, then not met -/
def twoAndNoVeto (W : Fin 3 → Bool) : Bool := W 0 && W 1 && !W 2

theorem silence_is_not_kept :
    twoAndNoVeto (fun p => p != 2) = true ∧ twoAndNoVeto (fun _ => true) = false := by
  decide

/-! ## 5. Fitting two by two -/
section knowing

def LA (x y : Bool) : Bool := x == y     -- layer A: "x and y go together"
def LB (y z : Bool) : Bool := y == z     -- layer B: "y and z go together"
def LC (x z : Bool) : Bool := x != z     -- layer C: "x and z do not"

/-- any two of the three can be held together -/
theorem pairs_fit :
    (∃ x y z : Bool, (LA x y && LB y z) = true) ∧
    (∃ x y z : Bool, (LA x y && LC x z) = true) ∧
    (∃ x y z : Bool, (LB y z && LC x z) = true) :=
  ⟨⟨true, true, true, rfl⟩, ⟨true, true, false, rfl⟩, ⟨true, false, false, rfl⟩⟩

/-- on the one thing each pair shares, both allow every value: there is no disagreement to find -/
theorem overlaps_agree :
    (∀ y : Bool, (∃ x, LA x y = true) ∧ (∃ z, LB y z = true)) ∧
    (∀ x : Bool, (∃ y, LA x y = true) ∧ (∃ z, LC x z = true)) ∧
    (∀ z : Bool, (∃ y, LB y z = true) ∧ (∃ x, LC x z = true)) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro b <;> cases b
  · exact ⟨⟨false, rfl⟩, ⟨false, rfl⟩⟩
  · exact ⟨⟨true, rfl⟩, ⟨true, rfl⟩⟩
  · exact ⟨⟨false, rfl⟩, ⟨true, rfl⟩⟩
  · exact ⟨⟨true, rfl⟩, ⟨false, rfl⟩⟩
  · exact ⟨⟨false, rfl⟩, ⟨true, rfl⟩⟩
  · exact ⟨⟨true, rfl⟩, ⟨false, rfl⟩⟩

/-- and still no one picture fits all three -/
theorem no_whole : ∀ x y z : Bool, (LA x y && LB y z && LC x z) = false := by
  intro x y z; cases x <;> cases y <;> cases z <;> rfl

/-- Along a chain this cannot happen. Layers R, S, T, each sharing one thing with the next and
    nothing else: if neighbours agree on what they share, every row of the first is part of a
    picture that fits all three. -/
theorem chain_glues {X Y Z W : Type} (R : X → Y → Prop) (S : Y → Z → Prop) (T : Z → W → Prop)
    (rs : ∀ y, (∃ x, R x y) → ∃ z, S y z)
    (st : ∀ z, (∃ y, S y z) → ∃ w, T z w) :
    ∀ x y, R x y → ∃ z w, R x y ∧ S y z ∧ T z w := by
  intro x y h
  obtain ⟨z, hz⟩ := rs y ⟨x, h⟩
  obtain ⟨w, hw⟩ := st z ⟨y, hz⟩
  exact ⟨z, w, h, hz, hw⟩
end knowing

#print axioms least_restrictive_iff_splits
#print axioms shared_count_has_none
#print axioms give_it_to_line_one
#print axioms give_it_to_line_two
#print axioms keeps_at_least
#print axioms state_is_what_remains
#print axioms what_remains_is_enough
#print axioms sealed
#print axioms met_stays_met
#print axioms silence_is_not_kept
#print axioms pairs_fit
#print axioms overlaps_agree
#print axioms no_whole
#print axioms chain_glues

end Keepers
