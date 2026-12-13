/-! The mathematics under Softland, as theorems. Scratch, core Lean only.
    1. The floor is determined by the laws (a greatest fixed point).
    2. The range: any narrowing that leaves the protected moves alone keeps the laws.
    3. Restriction commutes with answering, for every positive view and every reading.
    4. Deciding together: simple games.
    5. Order across lines and retries: views that factor through the right free structure. -/

namespace SoftMath

/-! ## 1. The floor is determined by the laws -/
section floor
variable {A ι : Type}
variable (N : List A → Prop) (G : ι → List A → Prop)

/-- histories are newest first: `a :: h` is `h` followed by `a` -/
def Closed (W : List A → Prop) : Prop := ∀ a h, W (a :: h) → W h

/-- A set of histories keeps the laws: no never is broken, and from every history in it
    each thing that must stay possible can still be reached without leaving the set. -/
def Lawful (W : List A → Prop) : Prop :=
  (∀ h, W h → N h) ∧ Closed W ∧ (∀ h, W h → ∀ i, ∃ e, W (e ++ h) ∧ G i (e ++ h))

/-- the union of every lawful set -/
def Wmax (h : List A) : Prop := ∃ W, Lawful N G W ∧ W h

/-- it is itself lawful -/
theorem Wmax_lawful : Lawful N G (Wmax N G) := by
  refine ⟨?_, ?_, ?_⟩
  · rintro h ⟨W, hW, hh⟩; exact hW.1 h hh
  · rintro a h ⟨W, hW, hh⟩; exact ⟨W, hW, hW.2.1 a h hh⟩
  · rintro h ⟨W, hW, hh⟩ i
    obtain ⟨e, he, hg⟩ := hW.2.2 h hh i
    exact ⟨e, ⟨W, hW, he⟩, hg⟩

/-- and it contains every lawful set: it is the largest, so it is unique -/
theorem Wmax_largest {W : List A → Prop} (hW : Lawful N G W) : ∀ h, W h → Wmax N G h :=
  fun h hh => ⟨W, hW, hh⟩

/-- what a gate lets happen -/
inductive Reach (acc : List A → A → Prop) : List A → Prop where
  | nil : Reach acc []
  | step {h a} : Reach acc h → acc h a → Reach acc (a :: h)

/-- the floor: take an act exactly when the history stays inside the largest lawful set -/
def floorGate (h : List A) (a : A) : Prop := Wmax N G (a :: h)

/-- the laws can be kept at all exactly when the empty history is in the largest lawful set;
    then what the floor lets happen is exactly that set -/
theorem floor_reach (h0 : Wmax N G []) (h : List A) :
    Reach (floorGate N G) h ↔ Wmax N G h := by
  constructor
  · intro hr
    induction hr with
    | nil => exact h0
    | step _ hacc _ => exact hacc
  · intro hw
    induction h with
    | nil => exact .nil
    | cons a h ih => exact .step (ih ((Wmax_lawful N G).2.1 a h hw)) hw

/-- Least restrictive: a gate that breaks no never and never corners itself
    takes nothing that the floor refuses. -/
theorem floor_least_restrictive (acc : List A → A → Prop)
    (hl : Lawful N G (Reach acc)) {h : List A} {a : A}
    (hr : Reach acc h) (ha : acc h a) : floorGate N G h a :=
  Wmax_largest N G hl (a :: h) (.step hr ha)

/-! ## 2. The range -/

/-- a run of protected moves, starting from `h` -/
inductive PPath (P : List A → A → Prop) (h : List A) : List A → Prop where
  | nil : PPath P h []
  | step {e a} : PPath P h e → P (e ++ h) a → PPath P h (a :: e)

/-- Take ANY set of histories inside the largest lawful one: whatever rules, in whatever
    language, written by whoever. If it never refuses a protected move, it keeps the laws. -/
theorem any_narrowing_is_lawful (P : List A → A → Prop)
    (hreach : ∀ h, Wmax N G h → ∀ i, ∃ e, PPath P h e ∧ G i (e ++ h))
    (T : List A → Prop)
    (hsub : ∀ h, T h → Wmax N G h) (hcl : Closed T)
    (hprot : ∀ h a, T h → P h a → T (a :: h)) : Lawful N G T := by
  refine ⟨fun h hh => (Wmax_lawful N G).1 h (hsub h hh), hcl, ?_⟩
  intro h hh i
  obtain ⟨e, hp, hg⟩ := hreach h (hsub h hh) i
  have ht : T (e ++ h) := by
    clear hg
    induction hp with
    | nil => exact hh
    | step _ hP ih => exact hprot _ _ ih hP
  exact ⟨e, ht, hg⟩
end floor

/-! ## 3. Restriction commutes with answering -/
section views
variable {T K : Type}

/-- views built without "not", "count" or "replace" -/
inductive Q (T : Type) where
  | rel (n : Nat)
  | union (a b : Q T)
  | select (p : T → Bool) (a : Q T)
  | map (f : T → T) (a : Q T)
  | join (f : T → T → Option T) (a b : Q T)

def joinRow [Mul K] (f : T → T → Option T) (t1 : T) (k1 : K) : List (T × K) → List (T × K)
  | [] => []
  | (t2, k2) :: bs =>
    match f t1 t2 with
    | some t => (t, k1 * k2) :: joinRow f t1 k1 bs
    | none => joinRow f t1 k1 bs

def joinWith [Mul K] (f : T → T → Option T) : List (T × K) → List (T × K) → List (T × K)
  | [], _ => []
  | (t1, k1) :: as, bs => joinRow f t1 k1 bs ++ joinWith f as bs

/-- every row carries a mark `k : K`; a joined row carries the product of the marks it used -/
def eval [Mul K] (db : Nat → List (T × K)) : Q T → List (T × K)
  | .rel n => db n
  | .union a b => eval db a ++ eval db b
  | .select p a => (eval db a).filter (fun r => p r.1)
  | .map f a => (eval db a).map (fun r => (f r.1, r.2))
  | .join f a b => joinWith f (eval db a) (eval db b)

/-- keep the rows a reading lets through -/
def keep (vis : K → Bool) (l : List (T × K)) : List (T × K) := l.filter (fun r => vis r.2)

@[simp] theorem keep_nil (vis : K → Bool) : keep vis ([] : List (T × K)) = [] := rfl

@[simp] theorem keep_cons (vis : K → Bool) (t : T) (k : K) (l : List (T × K)) :
    keep vis ((t, k) :: l) = if vis k then (t, k) :: keep vis l else keep vis l := by
  simp [keep, List.filter_cons]

theorem keep_append (vis : K → Bool) (a b : List (T × K)) :
    keep vis (a ++ b) = keep vis a ++ keep vis b := by
  simp [keep, List.filter_append]

theorem keep_select (vis : K → Bool) (p : T → Bool) : ∀ l : List (T × K),
    keep vis (l.filter (fun r => p r.1)) = (keep vis l).filter (fun r => p r.1)
  | [] => rfl
  | (t, k) :: l => by
    have ih := keep_select vis p l
    cases hp : p t <;> cases h : vis k <;> simp [hp, h, ih]

theorem keep_map (vis : K → Bool) (g : T → T) : ∀ l : List (T × K),
    keep vis (l.map (fun r => (g r.1, r.2))) = (keep vis l).map (fun r => (g r.1, r.2))
  | [] => rfl
  | (t, k) :: l => by
    have ih := keep_map vis g l
    cases h : vis k <;> simp [h, ih]

theorem keep_joinRow_true [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) (t1 : T) (k1 : K) (h1 : vis k1 = true) :
    ∀ bs : List (T × K), keep vis (joinRow f t1 k1 bs) = joinRow f t1 k1 (keep vis bs)
  | [] => by simp [joinRow]
  | (t2, k2) :: bs => by
    have ih := keep_joinRow_true vis hv f t1 k1 h1 bs
    cases hf : f t1 t2 <;> cases h2 : vis k2 <;> simp [joinRow, hf, h2, h1, hv, ih]

theorem keep_joinRow_false [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) (t1 : T) (k1 : K) (h1 : vis k1 = false) :
    ∀ bs : List (T × K), keep vis (joinRow f t1 k1 bs) = []
  | [] => by simp [joinRow]
  | (t2, k2) :: bs => by
    have ih := keep_joinRow_false vis hv f t1 k1 h1 bs
    cases hf : f t1 t2 <;> simp [joinRow, hf, h1, hv, ih]

theorem keep_joinWith [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) :
    ∀ (as bs : List (T × K)),
      keep vis (joinWith f as bs) = joinWith f (keep vis as) (keep vis bs)
  | [], bs => by simp [joinWith]
  | (t1, k1) :: as, bs => by
    have ih := keep_joinWith vis hv f as bs
    cases h1 : vis k1
    · simp [joinWith, keep_append, keep_joinRow_false vis hv f t1 k1 h1, h1, ih]
    · simp [joinWith, keep_append, keep_joinRow_true vis hv f t1 k1 h1, h1, ih]

/-- THE SQUARE. For every positive view and every reading that turns products into "and":
    the part of the answer that the reading lets through
      = the answer computed on the part of the record that the reading lets through. -/
theorem keep_eval [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db : Nat → List (T × K)) :
    ∀ q : Q T, keep vis (eval db q) = eval (fun n => keep vis (db n)) q
  | .rel n => rfl
  | .union a b => by
    simp [eval, keep_append, keep_eval vis hv db a, keep_eval vis hv db b]
  | .select p a => by
    simp only [eval]; rw [← keep_eval vis hv db a]; exact keep_select vis p _
  | .map f a => by
    simp only [eval]; rw [← keep_eval vis hv db a]; exact keep_map vis f _
  | .join f a b => by
    simp only [eval]; rw [← keep_eval vis hv db a, ← keep_eval vis hv db b]
    exact keep_joinWith vis hv f _ _

/-- So: two records that agree on what a reading lets through give that reading
    the same answer, for every positive view. -/
theorem no_interference [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db db' : Nat → List (T × K)) (h : ∀ n, keep vis (db n) = keep vis (db' n)) (q : Q T) :
    keep vis (eval db q) = keep vis (eval db' q) := by
  rw [keep_eval vis hv db q, keep_eval vis hv db' q]
  have e : (fun n => keep vis (db n)) = (fun n => keep vis (db' n)) := funext h
  rw [e]
end views

/-! ### Three readings of the same square: who, when, what still stands -/

/-- who may see a row: a set of readers; a joined row is seen by those who see both -/
def Readers (P : Type) := P → Bool
instance {P : Type} : Mul (Readers P) := ⟨fun a b p => a p && b p⟩

/-- when a row came to be: a joined row is as late as its latest part -/
structure Stamp where
  n : Nat
instance : Mul Stamp := ⟨fun a b => ⟨max a.n b.n⟩⟩

/-- which grants a row rests on: a joined row rests on both lists -/
structure Rests (G : Type) where
  l : List G
instance {G : Type} : Mul (Rests G) := ⟨fun a b => ⟨a.l ++ b.l⟩⟩

instance {K₁ K₂ : Type} [Mul K₁] [Mul K₂] : Mul (K₁ × K₂) := ⟨fun a b => (a.1 * b.1, a.2 * b.2)⟩

theorem who_reads {P : Type} (p : P) (a b : Readers P) : (a * b) p = (a p && b p) := rfl

theorem when_reads (n : Nat) (a b : Stamp) :
    decide ((a * b).n ≤ n) = (decide (a.n ≤ n) && decide (b.n ≤ n)) := by
  show decide (max a.n b.n ≤ n) = _
  simp [Nat.max_le]

theorem stands_reads {G : Type} (v : G → Bool) (a b : Rests G) :
    (a * b).l.all v = (a.l.all v && b.l.all v) := by
  show (a.l ++ b.l).all v = _
  simp [List.all_append]

/-- S34 in one line: as reader `p`, as of point `n`, with only the grants `v` still standing.
    Nothing outside that part of the record can change what `p` is shown. -/
theorem S34 {T P G : Type} (p : P) (n : Nat) (v : G → Bool)
    (db db' : Nat → List (T × (Readers P × Stamp × Rests G)))
    (h : ∀ m, keep (fun k => k.1 p && (decide (k.2.1.n ≤ n) && k.2.2.l.all v)) (db m)
            = keep (fun k => k.1 p && (decide (k.2.1.n ≤ n) && k.2.2.l.all v)) (db' m))
    (q : Q T) :
    keep (fun k => k.1 p && (decide (k.2.1.n ≤ n) && k.2.2.l.all v)) (eval db q)
      = keep (fun k => k.1 p && (decide (k.2.1.n ≤ n) && k.2.2.l.all v)) (eval db' q) := by
  refine no_interference _ ?_ db db' h q
  intro a b
  have h1 := who_reads p a.1 b.1
  have h2 := when_reads n a.2.1 b.2.1
  have h3 := stands_reads v a.2.2 b.2.2
  show ((a.1 * b.1) p && (decide ((a.2.1 * b.2.1).n ≤ n) && (a.2.2 * b.2.2).l.all v)) = _
  rw [h1, h2, h3]
  cases a.1 p <;> cases b.1 p <;> cases decide (a.2.1.n ≤ n) <;> cases decide (b.2.1.n ≤ n) <;>
    cases a.2.2.l.all v <;> cases b.2.2.l.all v <;> rfl

/-- The boundary. With "not", the square fails: a hidden row changes what the reader is shown.
    Rows of `A` that have no partner in `B`. -/
def diff (A B : List (Nat × Bool)) : List (Nat × Bool) :=
  A.filter (fun r => !(B.any (fun r' => r'.1 == r.1)))

theorem not_breaks_the_square :
    keep id (diff [(1, true)] [(1, false)]) ≠ diff (keep id [(1, true)]) (keep id [(1, false)]) := by
  decide

/-! ## 4. Deciding together -/

theorem countP_disjoint (O : List Nat) (X Y : Nat → Bool)
    (hd : ∀ o, ¬ (X o = true ∧ Y o = true)) : O.countP X + O.countP Y ≤ O.length := by
  induction O with
  | nil => simp
  | cons o O ih =>
    rw [List.countP_cons, List.countP_cons, List.length_cons]
    have h1 := hd o
    cases hX : X o <;> cases hY : Y o
    · simp <;> omega
    · simp <;> omega
    · simp <;> omega
    · exact absurd ⟨hX, hY⟩ h1

/-- more than half: two groups with no owner in common cannot both decide. Any size. -/
theorem no_split (O : List Nat) (X Y : Nat → Bool) (k : Nat)
    (hd : ∀ o, ¬ (X o = true ∧ Y o = true)) (hk : O.length < 2 * k)
    (hX : k ≤ O.countP X) (hY : k ≤ O.countP Y) : False := by
  have := countP_disjoint O X Y hd
  omega

/-- Two owners, ANY rule (`w a b`: does the group with owner 1 iff `a`, owner 2 iff `b`, decide).
    If two groups with no one in common can never both decide, and some group or the rest
    can always decide, then one of the two owners decides alone. -/
theorem two_owners (w : Bool → Bool → Bool)
    (noSplit : ∀ a b a' b', w a b = true → w a' b' = true → ((a && a') || (b && b')) = true)
    (noStick : ∀ a b, w a b = true ∨ w (!a) (!b) = true) :
    (∀ a b, w a b = a) ∨ (∀ a b, w a b = b) := by
  have hff : w false false = false := by
    cases h : w false false
    · rfl
    · have := noSplit false false false false h h; simp at this
  have htt : w true true = true := by
    rcases noStick false false with h | h
    · rw [hff] at h; cases h
    · exact h
  rcases noStick true false with h | h
  · have hft : w false true = false := by
      cases h' : w false true
      · rfl
      · have := noSplit true false false true h h'; simp at this
    left; intro a b; cases a <;> cases b <;> simp [hff, htt, h, hft]
  · have h' : w false true = true := h
    have htf : w true false = false := by
      cases h'' : w true false
      · rfl
      · have := noSplit true false false true h'' h'; simp at this
    right; intro a b; cases a <;> cases b <;> simp [hff, htt, h', htf]

/-- An even number of equal owners: no number `k` both forbids a split and never sticks. -/
theorem even_equal_owners (m k : Nat) :
    ¬ (2 * m < 2 * k ∧ ∀ c, c ≤ 2 * m → (k ≤ c ∨ k ≤ 2 * m - c)) := by
  rintro ⟨h1, h2⟩
  have := h2 m (by omega)
  omega

/-- An odd number of equal owners: exactly one number does both, the bare majority. -/
theorem odd_equal_owners (m k : Nat) :
    (2 * m + 1 < 2 * k ∧ ∀ c, c ≤ 2 * m + 1 → (k ≤ c ∨ k ≤ 2 * m + 1 - c)) ↔ k = m + 1 := by
  constructor
  · rintro ⟨h1, h2⟩
    have := h2 m (by omega)
    omega
  · intro hk
    subst hk
    exact ⟨by omega, fun c hc => by omega⟩

/-! ## 5. Order across lines, and retries -/
section order
variable {S A : Type} (step : S → A → S)

/-- swap two neighbouring acts that are independent (on different lines, neither names the other) -/
inductive Swap (ind : A → A → Prop) : List A → List A → Prop where
  | swap (l r : List A) (a b : A) : ind a b → Swap ind (l ++ a :: b :: r) (l ++ b :: a :: r)

inductive Same (ind : A → A → Prop) : List A → List A → Prop where
  | refl (x : List A) : Same ind x x
  | step {x y z : List A} : Swap ind x y → Same ind y z → Same ind x z

/-- A view that commutes on independent acts gives one answer for every order of arrival. -/
theorem one_answer (ind : A → A → Prop)
    (hc : ∀ s a b, ind a b → step (step s a) b = step (step s b) a)
    {x y : List A} (h : Same ind x y) : ∀ s, x.foldl step s = y.foldl step s := by
  induction h with
  | refl x => intro s; rfl
  | step hs _ ih =>
    intro s
    rw [← ih s]
    cases hs with
    | swap l r a b hab => simp [List.foldl_append, hc _ a b hab]

/-- A view whose step is idempotent is not changed by a retry. -/
theorem retry_safe (hi : ∀ s a, step (step s a) a = step s a) (l r : List A) (a : A) (s : S) :
    (l ++ a :: a :: r).foldl step s = (l ++ a :: r).foldl step s := by
  simp [List.foldl_append, hi]
end order

/-! ## 6. What remains after what has happened -/

/-- what may still follow a history `h`, inside a set of histories `W` -/
def after {A : Type} (W : List A → Prop) (h : List A) : List A → Prop := fun e => W (e ++ h)

/-- the record acts: following `h` and then `e` is following `e ++ h` -/
theorem after_after {A : Type} (W : List A → Prop) (h e : List A) :
    after (after W h) e = after W (e ++ h) := by
  funext x; simp [after, List.append_assoc]

/-- the floor takes an act exactly when nothing more is needed for it to lie in the
    largest lawful set: the gate is that set divided by the past -/
theorem floor_is_what_remains {A ι : Type} (N : List A → Prop) (G : ι → List A → Prop)
    (h : List A) (a : A) : floorGate N G h a ↔ after (Wmax N G) h [a] := Iff.rfl

/-- a requirement says which sets of warrants are enough. `res Φ W` is what is still needed
    once the warrants `W` are in. -/
def res {P : Type} (Φ : (P → Bool) → Bool) (W : P → Bool) : (P → Bool) → Bool :=
  fun V => Φ (fun p => W p || V p)

/-- warrants can come in parts: what is left after `W₁` and then `W₂`
    is what is left after both together -/
theorem res_res {P : Type} (Φ : (P → Bool) → Bool) (W₁ W₂ : P → Bool) :
    res (res Φ W₁) W₂ = res Φ (fun p => W₁ p || W₂ p) := by
  funext V; simp [res, Bool.or_assoc]

/-- and in any order -/
theorem res_comm {P : Type} (Φ : (P → Bool) → Bool) (W₁ W₂ : P → Bool) :
    res (res Φ W₁) W₂ = res (res Φ W₂) W₁ := by
  funext V
  show Φ (fun p => W₁ p || (W₂ p || V p)) = Φ (fun p => W₂ p || (W₁ p || V p))
  congr 1; funext p
  cases W₁ p <;> cases W₂ p <;> cases V p <;> rfl

/-- nothing more is needed exactly when the warrants in hand are enough -/
theorem res_done {P : Type} (Φ : (P → Bool) → Bool) (W : P → Bool) :
    res Φ W (fun _ => false) = Φ W := by
  simp [res]

/-- the change of a view `v` behind a permission `c`, from (c, v) to (c', v') -/
theorem gated_change (c c' v v' : Int) :
    c' * v' - c * v = c' * (v' - v) + (c' - c) * v := by
  rw [Int.mul_sub, Int.sub_mul]; omega

/-- the same with the old permission in front; this one needs the third term -/
theorem gated_change_old (c c' v v' : Int) :
    c' * v' - c * v = c * (v' - v) + (c' - c) * v + (c' - c) * (v' - v) := by
  rw [Int.mul_sub, Int.sub_mul, Int.sub_mul, Int.mul_sub, Int.mul_sub]; omega

/-- with the new permission in front AND the third term, a grant counts its own tick twice -/
theorem new_in_front_with_third_term_is_wrong :
    ¬ (∀ c c' v v' : Int,
        c' * v' - c * v = c' * (v' - v) + (c' - c) * v + (c' - c) * (v' - v)) := by
  intro h
  exact absurd (h 0 1 0 1) (by decide)

#print axioms res_res
#print axioms res_comm
#print axioms gated_change
#print axioms gated_change_old
#print axioms new_in_front_with_third_term_is_wrong
#print axioms Wmax_lawful
#print axioms floor_reach
#print axioms floor_least_restrictive
#print axioms any_narrowing_is_lawful
#print axioms keep_eval
#print axioms no_interference
#print axioms S34
#print axioms not_breaks_the_square
#print axioms no_split
#print axioms two_owners
#print axioms even_equal_owners
#print axioms odd_equal_owners
#print axioms one_answer
#print axioms retry_safe

end SoftMath
