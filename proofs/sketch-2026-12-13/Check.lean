/-! Check.lean: a check of the game form in Emergence.lean, a corrected game form,
    and the square for the whole view language (join AND guarded "not" together).
    Scratch, core Lean only. -/

namespace Check

/-! ## A. The game form as written in Emergence.lean, and what defeats it -/

/-- copied word for word from Emergence.lean -/
inductive ForcesGoal {S : Type} (Adv P : S → S → Prop) (W G : S → Prop) : S → Prop where
  | reached {s} : W s → G s → ForcesGoal Adv P W G s
  | step {s s'} : W s → P s s' → ForcesGoal Adv P W G s' →
      (∀ s_adv, Adv s s_adv → ForcesGoal Adv P W G s_adv) → ForcesGoal Adv P W G s

/-- If the adversary has any move that changes nothing, and the goal does not already hold,
    then the goal can never be "forced" in that sense. -/
theorem noop_blocks {S : Type} {Adv P : S → S → Prop} {W G : S → Prop} {s : S}
    (hloop : Adv s s) (hng : ¬ G s) : ¬ ForcesGoal Adv P W G s := by
  intro hf
  have key : ∀ t, ForcesGoal Adv P W G t → t = s → False := by
    intro t ht
    induction ht with
    | reached _ hg => intro h; subst h; exact hng hg
    | step _ _ _ _ _ ihAdv => intro h; subst h; exact ihAdv _ hloop rfl
  exact key s hf rfl

/-- A three-line world. The state is how many steps remain. The honest side can step down.
    The adversary can only do something that changes nothing. -/
def advNoop : Nat → Nat → Prop := fun s s' => s' = s
def stepDown : Nat → Nat → Prop := fun s s' => s = s' + 1
def atZero : Nat → Prop := fun s => s = 0

/-- In that world the honest side plainly can get to zero, yet "forced" is false everywhere
    above zero, for every region `W`. -/
theorem never_forced (W : Nat → Prop) (n : Nat) :
    ¬ ForcesGoal advNoop stepDown W atZero (n + 1) :=
  noop_blocks (show advNoop (n + 1) (n + 1) from rfl) (fun h => Nat.succ_ne_zero n h)

/-! ## B. A game form that survives it -/

/-- any number of adversary moves, one after another -/
inductive Star {S : Type} (R : S → S → Prop) : S → S → Prop where
  | refl (s : S) : Star R s s
  | tail {s t u : S} : Star R s t → R t u → Star R s u

/-- The honest side reaches the goal within `n` moves of its own, whatever the adversary
    does in between and however often. -/
def Wins {S : Type} (Adv P : S → S → Prop) (G : S → Prop) : Nat → S → Prop
  | 0, s => G s
  | n + 1, s => G s ∨ ∀ s1, Star Adv s s1 → (G s1 ∨ ∃ s2, P s1 s2 ∧ Wins Adv P G n s2)

/-- A count that honest moves can always lower and adversary moves can never raise
    is enough to win, against every adversary. -/
theorem rank_wins {S : Type} (Adv P : S → S → Prop) (W G : S → Prop) (ρ : S → Nat)
    (hAdv : ∀ s s', W s → Adv s s' → W s' ∧ ρ s' ≤ ρ s)
    (hP : ∀ s, W s → ρ s ≠ 0 → ∃ s', P s s' ∧ W s' ∧ ρ s' < ρ s)
    (hG : ∀ s, W s → ρ s = 0 → G s) :
    ∀ n s, W s → ρ s ≤ n → Wins Adv P G n s := by
  have keeps : ∀ s s1, Star Adv s s1 → W s → W s1 ∧ ρ s1 ≤ ρ s := by
    intro s s1 h
    induction h with
    | refl => intro hw; exact ⟨hw, Nat.le_refl _⟩
    | tail _ hr ih =>
      intro hw
      obtain ⟨hwt, hle⟩ := ih hw
      obtain ⟨hwu, hle'⟩ := hAdv _ _ hwt hr
      exact ⟨hwu, Nat.le_trans hle' hle⟩
  intro n
  induction n with
  | zero => intro s hw hle; exact hG s hw (by omega)
  | succ n ih =>
    intro s hw hle
    refine Or.inr ?_
    intro s1 hstar
    obtain ⟨hw1, hle1⟩ := keeps s s1 hstar hw
    by_cases h0 : ρ s1 = 0
    · exact Or.inl (hG s1 hw1 h0)
    · obtain ⟨s2, hp, hw2, hlt⟩ := hP s1 hw1 h0
      exact Or.inr ⟨s2, hp, ih s2 hw2 (by omega)⟩

/-- In the same three-line world this form is satisfied: from `n`, within `n` honest moves. -/
theorem three_line_world_wins (n : Nat) : Wins advNoop stepDown atZero n n :=
  rank_wins advNoop stepDown (fun _ => True) atZero (fun s => s)
    (fun s s' _ h => by
      have e : s' = s := h
      exact ⟨trivial, by rw [e]; exact Nat.le_refl _⟩)
    (fun s _ h0 => ⟨s - 1, by show s = s - 1 + 1; omega, trivial, by omega⟩)
    (fun s _ h0 => h0)
    n n trivial (Nat.le_refl n)

/-! ## C. The square for the whole view language: join and guarded "not" together -/
section square
variable {T K : Type}

inductive Q (T : Type) where
  | rel (n : Nat)
  | union (a b : Q T)
  | select (p : T → Bool) (a : Q T)
  | map (f : T → T) (a : Q T)
  | join (f : T → T → Option T) (a b : Q T)
  | minus (same : T → T → Bool) (a b : Q T)     -- rows of `a` with no partner in `b`

def joinRow [Mul K] (f : T → T → Option T) (t1 : T) (k1 : K) : List (T × K) → List (T × K)
  | [] => []
  | (t2, k2) :: bs =>
    match f t1 t2 with
    | some t => (t, k1 * k2) :: joinRow f t1 k1 bs
    | none => joinRow f t1 k1 bs

def joinWith [Mul K] (f : T → T → Option T) : List (T × K) → List (T × K) → List (T × K)
  | [], _ => []
  | (t1, k1) :: as, bs => joinRow f t1 k1 bs ++ joinWith f as bs

/-- rows of `A` that have no partner in `B`; each keeps its own mark -/
def without (same : T → T → Bool) (A B : List (T × K)) : List (T × K) :=
  A.filter (fun ra => !(B.any (fun rb => same ra.1 rb.1)))

def eval [Mul K] (db : Nat → List (T × K)) : Q T → List (T × K)
  | .rel n => db n
  | .union a b => eval db a ++ eval db b
  | .select p a => (eval db a).filter (fun r => p r.1)
  | .map f a => (eval db a).map (fun r => (f r.1, r.2))
  | .join f a b => joinWith f (eval db a) (eval db b)
  | .minus same a b => without same (eval db a) (eval db b)

def keep (vis : K → Bool) (l : List (T × K)) : List (T × K) := l.filter (fun r => vis r.2)

/-- The guard. Wherever a view says "not": whoever may see a row that is kept
    may see everything on the side it was checked against. -/
def Guarded [Mul K] (vis : K → Bool) (db : Nat → List (T × K)) : Q T → Prop
  | .rel _ => True
  | .union a b => Guarded vis db a ∧ Guarded vis db b
  | .select _ a => Guarded vis db a
  | .map _ a => Guarded vis db a
  | .join _ a b => Guarded vis db a ∧ Guarded vis db b
  | .minus _ a b => Guarded vis db a ∧ Guarded vis db b ∧
      (∀ ra, ra ∈ eval db a → ∀ rb, rb ∈ eval db b → vis ra.2 = true → vis rb.2 = true)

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

theorem keep_all (vis : K → Bool) : ∀ B : List (T × K),
    (∀ rb, rb ∈ B → vis rb.2 = true) → keep vis B = B
  | [], _ => rfl
  | (t, k) :: B, h => by
    have hk : vis k = true := h (t, k) List.mem_cons_self
    have ih := keep_all vis B (fun rb hrb => h rb (List.mem_cons_of_mem _ hrb))
    simp [hk, ih]

theorem without_cons (same : T → T → Bool) (t : T) (k : K) (A B : List (T × K)) :
    without same ((t, k) :: A) B =
      if B.any (fun rb => same t rb.1) then without same A B else (t, k) :: without same A B := by
  cases h : B.any (fun rb => same t rb.1) <;> simp [without, h]

theorem keep_without (vis : K → Bool) (same : T → T → Bool) (B : List (T × K)) :
    ∀ A : List (T × K),
      (∀ ra, ra ∈ A → ∀ rb, rb ∈ B → vis ra.2 = true → vis rb.2 = true) →
      keep vis (without same A B) = without same (keep vis A) (keep vis B)
  | [], _ => rfl
  | (t, k) :: A, hg => by
    have ih := keep_without vis same B A (fun ra hra => hg ra (List.mem_cons_of_mem _ hra))
    cases hk : vis k
    · -- the row is not seen: it is dropped on both sides
      cases hm : B.any (fun rb => same t rb.1) <;> simp [without_cons, hk, hm, ih]
    · -- the row is seen: then all of `B` is seen, so the check comes out the same
      have hB : keep vis B = B :=
        keep_all vis B (fun rb hrb => hg (t, k) List.mem_cons_self rb hrb hk)
      rw [hB] at ih ⊢
      cases hm : B.any (fun rb => same t rb.1) <;> simp [without_cons, hk, hm, ih]

/-- THE SQUARE, whole language. Union, select, map, join, and "not" under the guard:
    what a reading lets through of the answer = the answer on what it lets through. -/
theorem square [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db : Nat → List (T × K)) :
    ∀ q : Q T, Guarded vis db q →
      keep vis (eval db q) = eval (fun n => keep vis (db n)) q
  | .rel _, _ => rfl
  | .union a b, ⟨ha, hb⟩ => by
    simp [eval, keep_append, square vis hv db a ha, square vis hv db b hb]
  | .select p a, ha => by
    simp only [eval]; rw [← square vis hv db a ha]; exact keep_select vis p _
  | .map f a, ha => by
    simp only [eval]; rw [← square vis hv db a ha]; exact keep_map vis f _
  | .join f a b, ⟨ha, hb⟩ => by
    simp only [eval]; rw [← square vis hv db a ha, ← square vis hv db b hb]
    exact keep_joinWith vis hv f _ _
  | .minus same a b, ⟨ha, hb, hg⟩ => by
    simp only [eval]; rw [← square vis hv db a ha, ← square vis hv db b hb]
    exact keep_without vis same _ _ hg

/-- So two records that agree on what a reading lets through, and both keep the guard,
    give that reading the same answer. -/
theorem no_interference [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db db' : Nat → List (T × K)) (h : ∀ n, keep vis (db n) = keep vis (db' n)) (q : Q T)
    (g : Guarded vis db q) (g' : Guarded vis db' q) :
    keep vis (eval db q) = keep vis (eval db' q) := by
  rw [square vis hv db q g, square vis hv db' q g']
  have e : (fun n => keep vis (db n)) = (fun n => keep vis (db' n)) := funext h
  rw [e]
end square

/-! ## D. Gluing is order-free over any number of layers only if it is also associative -/

inductive Ep (V : Type) where
  | silent
  | known (v : V)
  | tension
  deriving DecidableEq

/-- copied from Emergence.lean -/
def glue {V : Type} [DecidableEq V] : Ep V → Ep V → Ep V
  | .silent, y => y
  | x, .silent => x
  | .known u, .known v => if u = v then .known u else .tension
  | .tension, _ => .tension
  | _, .tension => .tension

theorem glue_assoc {V : Type} [DecidableEq V] (x y z : Ep V) :
    glue (glue x y) z = glue x (glue y z) := by
  cases x with
  | silent => cases y <;> cases z <;> simp [glue]
  | tension =>
    cases y with
    | silent => cases z <;> simp [glue]
    | tension => cases z <;> simp [glue]
    | known v =>
      cases z with
      | silent => simp [glue]
      | tension => simp [glue]
      | known w => by_cases h : v = w <;> simp [glue, h]
  | known u =>
    cases y with
    | silent => cases z <;> simp [glue]
    | tension => cases z <;> simp [glue]
    | known v =>
      cases z with
      | silent => by_cases h : u = v <;> simp [glue, h]
      | tension => by_cases h : u = v <;> simp [glue, h]
      | known w =>
        by_cases h1 : u = v
        · subst h1
          by_cases h2 : u = w
          · subst h2; simp [glue]
          · simp [glue, h2]
        · by_cases h2 : v = w
          · subst h2; simp [glue, h1]
          · simp [glue, h1, h2]

#print axioms noop_blocks
#print axioms never_forced
#print axioms rank_wins
#print axioms three_line_world_wins
#print axioms square
#print axioms no_interference
#print axioms glue_assoc

end Check
