/-! One algebra. Things can be done one after another (`mul`), compared (`le`: "is within"),
    and divided: `res a b` is the most that may follow `a` and stay within `b`;
    `lres b x` is the most that may come before `x` and stay within `b`.
    Everything below is proved once, for every such algebra. Scratch, core Lean only. -/

namespace SoftAlg

class LawAlg (Q : Type) where
  le : Q → Q → Prop
  mul : Q → Q → Q
  one : Q
  res : Q → Q → Q
  lres : Q → Q → Q
  inf : Q → Q → Q
  le_refl : ∀ a, le a a
  le_trans : ∀ a b c, le a b → le b c → le a c
  assoc₁ : ∀ a b c, le (mul (mul a b) c) (mul a (mul b c))
  assoc₂ : ∀ a b c, le (mul a (mul b c)) (mul (mul a b) c)
  mul_one₁ : ∀ a, le (mul a one) a
  mul_one₂ : ∀ a, le a (mul a one)
  adj : ∀ a x b, le (mul a x) b ↔ le x (res a b)
  adjL : ∀ a x b, le (mul a x) b ↔ le a (lres b x)
  le_inf : ∀ x b c, le x (inf b c) ↔ le x b ∧ le x c

open LawAlg

section theory
variable {Q : Type} [LawAlg Q]

theorem mono_right (a : Q) {x y : Q} (h : le x y) : le (mul a x) (mul a y) :=
  (adj a x (mul a y)).mpr (le_trans _ _ _ h ((adj a y (mul a y)).mp (le_refl _)))

theorem mono_left (x : Q) {a a' : Q} (h : le a a') : le (mul a x) (mul a' x) :=
  (adjL a x (mul a' x)).mpr (le_trans _ _ _ h ((adjL a' x (mul a' x)).mp (le_refl _)))

/-- 1. What remains is itself allowed: the least restrictive rule keeps the law. -/
theorem remains_is_allowed (a b : Q) : le (mul a (res a b)) b :=
  (adj a (res a b) b).mpr (le_refl _)

/-- 2. And nothing allowed is left out of it. -/
theorem nothing_left_out (a x b : Q) (h : le (mul a x) b) : le x (res a b) :=
  (adj a x b).mp h

/-- 3. The past can be taken in parts. -/
theorem parts (a b c x : Q) : le x (res (mul a b) c) ↔ le x (res b (res a c)) := by
  constructor
  · intro h
    have h1 : le (mul (mul a b) x) c := (adj _ _ _).mpr h
    have h2 : le (mul a (mul b x)) c := le_trans _ _ _ (assoc₂ a b x) h1
    exact (adj b x _).mp ((adj a _ c).mp h2)
  · intro h
    have h2 : le (mul a (mul b x)) c := (adj a _ c).mpr ((adj b x _).mpr h)
    exact (adj _ _ _).mp (le_trans _ _ _ (assoc₁ a b x) h2)

/-- 4. "May this follow?" and "is what came before enough?" are one question. -/
theorem gate_is_grounds (a x b : Q) : le x (res a b) ↔ le a (lres b x) :=
  (adj a x b).symm.trans (adjL a x b)

/-- 5. Under two laws at once, what remains is what remains under each. -/
theorem two_laws (a b c x : Q) :
    le x (res a (inf b c)) ↔ le x (res a b) ∧ le x (res a c) := by
  constructor
  · intro h
    have h1 := (le_inf _ _ _).mp ((adj a x _).mpr h)
    exact ⟨(adj a x b).mp h1.1, (adj a x c).mp h1.2⟩
  · rintro ⟨h1, h2⟩
    exact (adj a x _).mp ((le_inf _ _ _).mpr ⟨(adj a x b).mpr h1, (adj a x c).mpr h2⟩)

/-- 6. Nothing more is needed exactly when what is in hand is enough. -/
theorem done (a b : Q) : le one (res a b) ↔ le a b := by
  constructor
  · intro h; exact le_trans _ _ _ (mul_one₂ a) ((adj a one b).mpr h)
  · intro h; exact (adj a one b).mp (le_trans _ _ _ (mul_one₁ a) h)

/-- 7. What keeps a law can be done again: doing nothing keeps it, and so does doing it twice. -/
theorem keeps_nothing (a : Q) : le one (res a a) := (done a a).mpr (le_refl a)

theorem keeps_twice (a : Q) : le (mul (res a a) (res a a)) (res a a) := by
  apply (adj a _ a).mp
  have h1 : le (mul a (res a a)) a := remains_is_allowed a a
  exact le_trans _ _ _ (assoc₂ a _ _) (le_trans _ _ _ (mono_left _ h1) h1)

/-- 8. Where doing nothing is the most there is, doing more only narrows. -/
theorem only_narrows (top : ∀ a : Q, le a one) (a b : Q) : le (mul a b) a :=
  le_trans _ _ _ (mono_right a (top b)) (mul_one₁ a)

/-- 9. Where order does not matter for doing, it does not matter for what remains. -/
theorem any_order (comm : ∀ a b : Q, le (mul a b) (mul b a)) (a b c x : Q) :
    le x (res a (res b c)) ↔ le x (res b (res a c)) := by
  constructor
  · intro h
    have h1 : le x (res (mul b a) c) := (parts b a c x).mpr h
    have h2 : le (mul (mul a b) x) c :=
      le_trans _ _ _ (mono_left x (comm a b)) ((adj _ _ _).mpr h1)
    exact (parts a b c x).mp ((adj _ _ _).mp h2)
  · intro h
    have h1 : le x (res (mul a b) c) := (parts a b c x).mpr h
    have h2 : le (mul (mul b a) x) c :=
      le_trans _ _ _ (mono_left x (comm b a)) ((adj _ _ _).mpr h1)
    exact (parts b a c x).mp ((adj _ _ _).mp h2)
end theory

/-! ## The places where it lives -/

class Mon (M : Type) where
  op : M → M → M
  e : M
  assoc : ∀ a b c, op (op a b) c = op a (op b c)
  op_e : ∀ a, op a e = a
  e_op : ∀ a, op e a = a

/-- sets of things from any monoid -/
instance powLaw (M : Type) [Mon M] : LawAlg (M → Prop) where
  le X Y := ∀ m, X m → Y m
  mul X Y := fun m => ∃ u v, X u ∧ Y v ∧ m = Mon.op u v
  one := fun m => m = Mon.e
  res X Z := fun v => ∀ u, X u → Z (Mon.op u v)
  lres Z Y := fun u => ∀ v, Y v → Z (Mon.op u v)
  inf X Y := fun m => X m ∧ Y m
  le_refl _ _ h := h
  le_trans _ _ _ h1 h2 m h := h2 m (h1 m h)
  assoc₁ X Y Z := by
    rintro m ⟨w, z, ⟨u, v, hu, hv, hw⟩, hz, hm⟩
    exact ⟨u, Mon.op v z, hu, ⟨v, z, hv, hz, rfl⟩, by rw [hm, hw, Mon.assoc]⟩
  assoc₂ X Y Z := by
    rintro m ⟨u, t, hu, ⟨v, z, hv, hz, ht⟩, hm⟩
    exact ⟨Mon.op u v, z, ⟨u, v, hu, hv, rfl⟩, hz, by rw [hm, ht, Mon.assoc]⟩
  mul_one₁ X := by
    rintro m ⟨u, v, hu, hv, hm⟩
    have hv' : v = Mon.e := hv
    rw [hm, hv', Mon.op_e]; exact hu
  mul_one₂ X := fun m hm => ⟨m, Mon.e, hm, rfl, (Mon.op_e m).symm⟩
  adj X Y Z := by
    constructor
    · intro h v hv u hu; exact h _ ⟨u, v, hu, hv, rfl⟩
    · rintro h m ⟨u, v, hu, hv, hm⟩; rw [hm]; exact h v hv u hu
  adjL X Y Z := by
    constructor
    · intro h u hu v hv; exact h _ ⟨u, v, hu, hv, rfl⟩
    · rintro h m ⟨u, v, hu, hv, hm⟩; rw [hm]; exact h u hu v hv
  le_inf X Y Z := by
    constructor
    · intro h; exact ⟨fun m hm => (h m hm).1, fun m hm => (h m hm).2⟩
    · rintro ⟨h1, h2⟩ m hm; exact ⟨h1 m hm, h2 m hm⟩

/-- histories, newest first: `op u v` is `u` and then `v` -/
instance (A : Type) : Mon (List A) where
  op u v := v ++ u
  e := []
  assoc a b c := (List.append_assoc c b a).symm
  op_e _ := rfl
  e_op a := List.append_nil a

/-- sets of warrants, put together by union -/
instance (P : Type) : Mon (P → Bool) where
  op u v := fun p => u p || v p
  e := fun _ => false
  assoc a b c := by funext p; exact Bool.or_assoc _ _ _
  op_e a := by funext p; exact Bool.or_false _
  e_op a := by funext p; exact Bool.false_or _

/-- amounts: `le a b` says `a` covers `b`; what remains of `b` after `a` is `b - a` -/
instance : LawAlg Nat where
  le a b := b ≤ a
  mul a b := a + b
  one := 0
  res a b := b - a
  lres b x := b - x
  inf b c := max b c
  le_refl a := Nat.le_refl a
  le_trans _ _ _ h1 h2 := Nat.le_trans h2 h1
  assoc₁ a b c := by show a + (b + c) ≤ (a + b) + c; omega
  assoc₂ a b c := by show (a + b) + c ≤ a + (b + c); omega
  mul_one₁ a := by show a ≤ a + 0; omega
  mul_one₂ a := by show a + 0 ≤ a; omega
  adj a x b := by show b ≤ a + x ↔ b - a ≤ x; omega
  adjL a x b := by show b ≤ a + x ↔ b - x ≤ a; omega
  le_inf x b c := by show max b c ≤ x ↔ b ≤ x ∧ c ≤ x; exact Nat.max_le

/-- sets of readers, or any yes/no scope: together means both -/
instance readersLaw (P : Type) : LawAlg (P → Bool) where
  le a b := ∀ p, a p = true → b p = true
  mul a b := fun p => a p && b p
  one := fun _ => true
  res a b := fun p => !a p || b p
  lres b x := fun p => !x p || b p
  inf a b := fun p => a p && b p
  le_refl _ _ h := h
  le_trans _ _ _ h1 h2 p h := h2 p (h1 p h)
  assoc₁ a b c := by
    intro p
    show ((a p && b p) && c p) = true → (a p && (b p && c p)) = true
    cases a p <;> cases b p <;> cases c p <;> simp
  assoc₂ a b c := by
    intro p
    show (a p && (b p && c p)) = true → ((a p && b p) && c p) = true
    cases a p <;> cases b p <;> cases c p <;> simp
  mul_one₁ a := by
    intro p
    show (a p && true) = true → a p = true
    cases a p <;> simp
  mul_one₂ a := by
    intro p
    show a p = true → (a p && true) = true
    cases a p <;> simp
  adj a x b := by
    show (∀ p, (a p && x p) = true → b p = true) ↔ (∀ p, x p = true → (!a p || b p) = true)
    constructor <;> intro h p <;> have := h p <;> revert this <;>
      cases a p <;> cases x p <;> cases b p <;> simp
  adjL a x b := by
    show (∀ p, (a p && x p) = true → b p = true) ↔ (∀ p, a p = true → (!x p || b p) = true)
    constructor <;> intro h p <;> have := h p <;> revert this <;>
      cases a p <;> cases x p <;> cases b p <;> simp
  le_inf x b c := by
    show (∀ p, x p = true → (b p && c p) = true) ↔
      ((∀ p, x p = true → b p = true) ∧ (∀ p, x p = true → c p = true))
    constructor
    · intro h
      exact ⟨fun p hp => by have := h p hp; revert this; cases b p <;> cases c p <;> simp,
             fun p hp => by have := h p hp; revert this; cases b p <;> cases c p <;> simp⟩
    · rintro ⟨h1, h2⟩ p hp
      rw [h1 p hp, h2 p hp]; rfl

/-- several of these side by side are again one of these -/
instance prodLaw (Q₁ Q₂ : Type) [LawAlg Q₁] [LawAlg Q₂] : LawAlg (Q₁ × Q₂) where
  le a b := le a.1 b.1 ∧ le a.2 b.2
  mul a b := (mul a.1 b.1, mul a.2 b.2)
  one := (one, one)
  res a b := (res a.1 b.1, res a.2 b.2)
  lres b x := (lres b.1 x.1, lres b.2 x.2)
  inf a b := (inf a.1 b.1, inf a.2 b.2)
  le_refl _ := ⟨le_refl _, le_refl _⟩
  le_trans _ _ _ h1 h2 := ⟨le_trans _ _ _ h1.1 h2.1, le_trans _ _ _ h1.2 h2.2⟩
  assoc₁ _ _ _ := ⟨assoc₁ _ _ _, assoc₁ _ _ _⟩
  assoc₂ _ _ _ := ⟨assoc₂ _ _ _, assoc₂ _ _ _⟩
  mul_one₁ _ := ⟨mul_one₁ _, mul_one₁ _⟩
  mul_one₂ _ := ⟨mul_one₂ _, mul_one₂ _⟩
  adj a x b := by
    show (le (mul a.1 x.1) b.1 ∧ le (mul a.2 x.2) b.2) ↔
      (le x.1 (res a.1 b.1) ∧ le x.2 (res a.2 b.2))
    rw [adj, adj]
  adjL a x b := by
    show (le (mul a.1 x.1) b.1 ∧ le (mul a.2 x.2) b.2) ↔
      (le a.1 (lres b.1 x.1) ∧ le a.2 (lres b.2 x.2))
    rw [adjL, adjL]
  le_inf x b c := by
    show (le x.1 (inf b.1 c.1) ∧ le x.2 (inf b.2 c.2)) ↔
      ((le x.1 b.1 ∧ le x.2 b.2) ∧ (le x.1 c.1 ∧ le x.2 c.2))
    rw [le_inf, le_inf]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3, h4⟩; exact ⟨⟨h1, h3⟩, h2, h4⟩
    · rintro ⟨⟨h1, h3⟩, h2, h4⟩; exact ⟨⟨h1, h2⟩, h3, h4⟩

/-! ## One theorem, read in each place -/

/-- acts: what may follow the history `h₁` then `h₂`, inside the law `W` -/
example {A : Type} (H₁ H₂ W X : List A → Prop) :
    le X (res (mul H₁ H₂) W) ↔ le X (res H₂ (res H₁ W)) := parts H₁ H₂ W X

/-- warrants: what is still needed for `Φ` once `W₁` and then `W₂` are in -/
example {P : Type} (W₁ W₂ Φ X : (P → Bool) → Prop) :
    le X (res (mul W₁ W₂) Φ) ↔ le X (res W₂ (res W₁ Φ)) := parts W₁ W₂ Φ X

/-- amounts: what is still owed of `c` after `a` and then `b` -/
example (a b c x : Nat) : le x (res (mul a b) c) ↔ le x (res b (res a c)) := parts a b c x

/-- readers: who may still be shown a thing drawn from `a` and then `b` -/
example {P : Type} (a b c x : P → Bool) :
    le x (res (mul a b) c) ↔ le x (res b (res a c)) := parts a b c x

/-- all four at once -/
example {A P : Type}
    (a b c x : (List A → Prop) × (((P → Bool) → Prop) × (Nat × (P → Bool)))) :
    le x (res (mul a b) c) ↔ le x (res b (res a c)) := parts a b c x

/-- for one history `h`, what may follow it inside `W` is just: the `v` with `h` then `v` in `W` -/
theorem after_one {A : Type} (h : List A) (W : List A → Prop) (v : List A) :
    res (fun m => m = h) W v ↔ W (v ++ h) := by
  constructor
  · intro hh; exact hh h rfl
  · intro hw u hu; rw [hu]; exact hw

/-- for the warrants in hand `w`, what is still needed for `Φ` is: the `v` with `w ∪ v` enough -/
theorem still_needed {P : Type} (w : P → Bool) (Φ : (P → Bool) → Prop) (v : P → Bool) :
    res (fun m => m = w) Φ v ↔ Φ (fun p => w p || v p) := by
  constructor
  · intro hh; exact hh w rfl
  · intro hw u hu; rw [hu]; exact hw

/-- readers and amounts only narrow -/
example {P : Type} (a b : P → Bool) : le (mul a b) a := only_narrows (fun _ _ _ => rfl) a b
example (a b : Nat) : le (mul a b) a := only_narrows (fun a => Nat.zero_le a) a b

/-- warrants may come in any order -/
example {P : Type} (W₁ W₂ Φ X : (P → Bool) → Prop) :
    le X (res W₁ (res W₂ Φ)) ↔ le X (res W₂ (res W₁ Φ)) := by
  apply any_order
  rintro X Y m ⟨u, v, hu, hv, hm⟩
  refine ⟨v, u, hv, hu, ?_⟩
  rw [hm]; funext p; exact Bool.or_comm _ _

#print axioms parts
#print axioms gate_is_grounds
#print axioms two_laws
#print axioms keeps_twice
#print axioms only_narrows
#print axioms any_order
#print axioms after_one
#print axioms still_needed

end SoftAlg
