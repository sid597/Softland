/-! GameRange.lean: the range theorem for the adversarial form (the gap of T10).
    Scratch, core Lean only. A sketch on small models: not M1, not the store.

    Emergence.lean's `any_narrowing_preserves_game_win` was stated with `ForcesGoal`, which
    `Check.noop_blocks` shows holds of nothing real. Here the same sentence is stated and
    proved with `Wins` of Check.lean (the others play any number of acts between each act
    of the group):

      B. `any_narrowing_preserves_wins`: any further rule `T`, by anyone, that never
         refuses a protected move keeps every win the group had with its protected moves,
         in the same number of moves. `any_narrowing_preserves_rank_wins`: the same for a
         win shown by a count. `closing_a_protected_move_loses`: the condition is needed.
      D. On the governance step of Core.lean: `enough_can_end_under_any_narrowing`,
         `fewer_cannot_end_under_any_narrowing`, `three_holders_two_end_the_third_under_any_rule`,
         and `a_rule_that_closes_the_voice_ends_nothing`.

    Part A is copied word for word from Check.lean (lines 27 to 31, 41 to 89). Part C is
    copied word for word from Core.lean (lines 23 to 99, 151, 154, 368 to 647, 649 to 659);
    `Star`, `Wins` and `rank_wins` there are the ones of part A. -/

namespace GameRange

/-! ## A. Copied from Check.lean -/

/-- A three-line world. The state is how many steps remain. The honest side can step down.
    The adversary can only do something that changes nothing. -/
def advNoop : Nat → Nat → Prop := fun s s' => s' = s
def stepDown : Nat → Nat → Prop := fun s s' => s = s' + 1
def atZero : Nat → Prop := fun s => s = 0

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

/-! ## B. The range theorem, adversarial form -/

theorem star_mono {S : Type} {R R' : S → S → Prop} (h : ∀ s t, R s t → R' s t) {s t : S}
    (hs : Star R s t) : Star R' s t := by
  induction hs with
  | refl => exact .refl _
  | tail _ hr ih => exact .tail ih (h _ _ hr)

/-- `Wins` is kept when the others lose moves and the group loses none -/
theorem wins_mono {S : Type} {Adv Adv' P P' : S → S → Prop} {G : S → Prop}
    (hA : ∀ s t, Adv' s t → Adv s t) (hP : ∀ s t, P s t → P' s t) :
    ∀ n s, Wins Adv P G n s → Wins Adv' P' G n s := by
  intro n
  induction n with
  | zero => intro s h; exact h
  | succ n ih =>
    intro s h
    rcases h with hg | h
    · exact Or.inl hg
    · refine Or.inr ?_
      intro s1 hs
      rcases h s1 (star_mono hA hs) with hg | ⟨s2, hp, hw⟩
      · exact Or.inl hg
      · exact Or.inr ⟨s2, hP _ _ hp, ih s2 hw⟩

section range
variable {S A : Type}

/-- one arrival at a gate whose verdict is `J`: heard (`step`), or refused (`refuse`: what
    a refused act leaves behind, which need not be nothing) -/
def arrive (step refuse : S → A → S) (J : S → A → Bool) (s : S) (a : A) : S :=
  cond (J s a) (step s a) (refuse s a)

/-- the gate narrowed by a rule `T`: an act is heard only if `T` lets it through as well -/
def narrowBy (J T : S → A → Bool) : S → A → Bool := fun s a => J s a && T s a

/-- the others' moves: any act at all by a party outside the group, heard or refused -/
def AdvOf (step refuse : S → A → S) (J : S → A → Bool) (out : A → Prop) (s s' : S) : Prop :=
  ∃ a, out a ∧ s' = arrive step refuse J s a

/-- the group's moves: the protected ones only -/
def HonOf (step refuse : S → A → S) (J : S → A → Bool) (prot : S → A → Prop) (s s' : S) : Prop :=
  ∃ a, prot s a ∧ s' = arrive step refuse J s a

/-- THE RANGE, adversarial form. Take any gate `J` and any further rule `T`, written by
    anyone. If `T` never refuses a protected move, and what a refused act leaves behind is
    something the others could already bring about, then whatever the group could win
    with its protected moves at `J`, against any number of acts of the others between each
    of its own, it still wins at the narrowed gate, in the same number of moves. -/
theorem any_narrowing_preserves_wins
    (step refuse : S → A → S) (J T : S → A → Bool) (out : A → Prop) (prot : S → A → Prop)
    (G : S → Prop)
    (hopen : ∀ s a, prot s a → T s a = true)
    (href : ∀ s a, out a → AdvOf step refuse J out s (refuse s a)) :
    ∀ n s, Wins (AdvOf step refuse J out) (HonOf step refuse J prot) G n s →
      Wins (AdvOf step refuse (narrowBy J T) out) (HonOf step refuse (narrowBy J T) prot) G n s := by
  apply wins_mono
  · rintro s t ⟨a, ho, rfl⟩
    cases hT : T s a with
    | true =>
      refine ⟨a, ho, ?_⟩
      simp [arrive, narrowBy, hT]
    | false =>
      have e : arrive step refuse (narrowBy J T) s a = refuse s a := by
        simp [arrive, narrowBy, hT]
      rw [e]; exact href s a ho
  · rintro s t ⟨a, hp, rfl⟩
    refine ⟨a, hp, ?_⟩
    simp [arrive, narrowBy, hopen s a hp]

/-- the same for a win shown by a count (the form `rank_wins` gives): here the refusals
    need not be moves the others already had; it is enough that a refusal stays in the
    region and adds nothing to what is missing. -/
theorem any_narrowing_preserves_rank_wins
    (step refuse : S → A → S) (J T : S → A → Bool) (out : A → Prop) (prot : S → A → Prop)
    (W G : S → Prop) (ρ : S → Nat)
    (hopen : ∀ s a, prot s a → T s a = true)
    (hAdv : ∀ s a, W s → out a → W (arrive step refuse J s a) ∧ ρ (arrive step refuse J s a) ≤ ρ s)
    (hRef : ∀ s a, W s → out a → W (refuse s a) ∧ ρ (refuse s a) ≤ ρ s)
    (hP : ∀ s, W s → ρ s ≠ 0 →
      ∃ a, prot s a ∧ W (arrive step refuse J s a) ∧ ρ (arrive step refuse J s a) < ρ s)
    (hG : ∀ s, W s → ρ s = 0 → G s) :
    ∀ n s, W s → ρ s ≤ n →
      Wins (AdvOf step refuse (narrowBy J T) out) (HonOf step refuse (narrowBy J T) prot) G n s := by
  apply rank_wins _ _ W G ρ
  · rintro s t hw ⟨a, ho, rfl⟩
    cases hT : T s a with
    | true =>
      have e : arrive step refuse (narrowBy J T) s a = arrive step refuse J s a := by
        simp [arrive, narrowBy, hT]
      rw [e]; exact hAdv s a hw ho
    | false =>
      have e : arrive step refuse (narrowBy J T) s a = refuse s a := by
        simp [arrive, narrowBy, hT]
      rw [e]; exact hRef s a hw ho
  · intro s hw h0
    obtain ⟨a, hp, hw', hlt⟩ := hP s hw h0
    have e : arrive step refuse (narrowBy J T) s a = arrive step refuse J s a := by
      simp [arrive, narrowBy, hopen s a hp]
    exact ⟨_, ⟨a, hp, rfl⟩, by rw [e]; exact hw', by rw [e]; exact hlt⟩
  · exact hG
end range

/-- The condition is needed. In the three-line world of Check.lean the group wins by
    stepping down; under a rule that refuses that one move it never wins, in any number
    of moves. -/
theorem closing_a_protected_move_loses (n m : Nat) :
    Wins advNoop stepDown atZero (m + 1) (m + 1) ∧
      ¬ Wins advNoop (fun _ _ => False) atZero n (m + 1) := by
  refine ⟨three_line_world_wins (m + 1), ?_⟩
  induction n with
  | zero => intro h; exact Nat.succ_ne_zero m h
  | succ n _ =>
    intro h
    rcases h with hg | h
    · exact Nat.succ_ne_zero m hg
    · rcases h (m + 1) (.refl _) with hg | ⟨_, hf, _⟩
      · exact Nat.succ_ne_zero m hg
      · exact hf

namespace Core

/-! ## C. Copied from Core.lean -/

/-! ## 0. One model -/

inductive Kind where
  | voice (t : Nat)
  | issue (to : Nat)
  | spend (v : Nat)
  | bringUp (m : Nat)
  deriving DecidableEq

structure Act where
  who : Nat
  name : Nat
  basedOn : Nat
  kind : Kind
  deriving DecidableEq

/-- what the code is given: the parties are `0 .. n-1`, the number `k` of the layer, and what
    the base says at each of its points (`barred m p`: as of point `m`, the base bars `p`) -/
structure Cfg where
  n : Nat
  k : Nat
  barred : Nat → Nat → Bool

structure St where
  holder : Nat → Bool
  voted : Nat → Nat → Bool               -- the voices as stored: `voted p t`
  voucher : Nat → Option (Nat × Nat)     -- name ↦ (issuer, the one it was issued to)
  spent : Nat → Bool
  taken : Nat → Bool                     -- the names on the line
  pt : Nat                               -- the point of the base this line has seen

/-- what the gate keeps of an arrival -/
structure Entry where
  act : Act
  seen : Nat
  ok : Bool

/-- the voices for ending `t` that count: those of parties who hold NOW. A reading. -/
def tally (c : Cfg) (s : St) (t : Nat) : Nat :=
  (List.range c.n).countP (fun p => s.holder p && s.voted p t)

def addVoice (s : St) (p t : Nat) : St :=
  { s with voted := fun a b => (a == p && b == t) || s.voted a b }

def dropHolder (s : St) (t : Nat) : St :=
  { s with holder := fun a => !(a == t) && s.holder a }

def castVoice (c : Cfg) (s : St) (p t : Nat) : St :=
  if c.k ≤ tally c (addVoice s p t) t then dropHolder (addVoice s p t) t else addVoice s p t

def okK (s : St) (who : Nat) : Kind → Bool
  | .voice t => s.holder who && s.holder t
  | .issue _ => s.holder who
  | .spend v =>
    match s.voucher v with
    | some g => (g.2 == who) && s.holder g.1 && !s.spent v
    | none => false
  | .bringUp _ => true

/-- the verdict. It reads the line's own state and the base AS OF THE POINT THE LINE HAS SEEN.
    It does not read `basedOn`. -/
def judge (c : Cfg) (s : St) (a : Act) : Bool :=
  !s.taken a.name && !c.barred s.pt a.who && okK s a.who a.kind

def applyK (c : Cfg) (s : St) (who name : Nat) : Kind → St
  | .voice t => castVoice c s who t
  | .issue to => { s with voucher := fun v => if v = name then some (who, to) else s.voucher v }
  | .spend v => { s with spent := fun w => (w == v) || s.spent w }
  | .bringUp m => { s with pt := max s.pt m }

def apply (c : Cfg) (s : St) (a : Act) : St := applyK c s a.who a.name a.kind

/-- every arrival is kept on the line, heard or refused: its name is taken -/
def note (s : St) (a : Act) : St := { s with taken := fun x => (x == a.name) || s.taken x }

/-- one arrival: a refused act changes nothing but the line -/
def adv (c : Cfg) (s : St) (a : Act) : St := note (cond (judge c s a) (apply c s a) s) a

def c3 : Cfg := ⟨3, 2, fun _ _ => false⟩
def s3 : St := ⟨fun p => decide (p < 3), fun _ _ => false, fun _ => none, fun _ => false, fun _ => false, 0⟩

theorem countP_lt_of {l : List Nat} {f g : Nat → Bool} (hfg : ∀ q, f q = true → g q = true)
    {p : Nat} (hp : p ∈ l) (hf : f p = false) (hg : g p = true) : l.countP f < l.countP g := by
  induction l with
  | nil => cases hp
  | cons a l ih =>
    rw [List.countP_cons, List.countP_cons]
    have hle : l.countP f ≤ l.countP g := List.countP_mono_left (fun q _ h => hfg q h)
    rcases List.mem_cons.mp hp with hpa | hp'
    · have e1 : (if f a = true then 1 else 0) = 0 := by rw [← hpa, hf]; rfl
      have e2 : (if g a = true then 1 else 0) = 1 := by rw [← hpa, hg]; rfl
      omega
    · have := ih hp'
      have h1 : (if f a = true then 1 else 0) ≤ (if g a = true then 1 else 0) := by
        cases hfa : f a with
        | false => simp
        | true => simp [hfg a hfa]
      omega

theorem exists_of_countP_lt {l : List Nat} {f g : Nat → Bool} (h : l.countP f < l.countP g) :
    ∃ p, p ∈ l ∧ g p = true ∧ f p = false := by
  induction l with
  | nil => simp at h
  | cons a l ih =>
    rw [List.countP_cons, List.countP_cons] at h
    by_cases hc : g a = true ∧ f a = false
    · exact ⟨a, List.mem_cons_self, hc.1, hc.2⟩
    · have h1 : (if g a = true then 1 else 0) ≤ (if f a = true then 1 else 0) := by
        cases hg : g a with
        | false => simp
        | true =>
          cases hf : f a with
          | true => simp
          | false => exact absurd ⟨hg, hf⟩ hc
      obtain ⟨p, hp, h2⟩ := ih (by omega)
      exact ⟨p, List.mem_cons_of_mem _ hp, h2⟩

section game
variable (c : Cfg) (honest : Nat → Bool) (x : Nat)

/-- an adversary move: ANY act of the model by a party outside the group, with any name,
    any claimed point, heard or refused -/
def AdvMove (s s' : St) : Prop := ∃ a : Act, honest a.who = false ∧ s' = adv c s a

/-- a move of the group: one of its members sends a voice to end the holding of `x` -/
def HonMove (s s' : St) : Prop := ∃ a : Act, honest a.who = true ∧ a.kind = .voice x ∧ s' = adv c s a

def Gone (s : St) : Prop := s.holder x = false

/-- how many voices are still missing -/
def rho (s : St) : Nat := if s.holder x then c.k - tally c s x else 0

/-- the region the group must be in -/
structure Inv (s : St) : Prop where
  hold : ∀ p, honest p = true → s.holder p = true          -- its members hold
  aim : ∀ p t, honest p = true → s.voted p t = true → t = x -- they have voiced nothing else
  few : (List.range c.n).countP (fun p => s.holder p && !honest p) < c.k   -- the others are fewer than the number
  pending : s.holder x = true → tally c s x < c.k
  room : ∃ N, ∀ y, N ≤ y → s.taken y = false               -- finitely many names are taken

theorem tally_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted) (t : Nat) :
    tally c s' t = tally c s t := by
  simp [tally, hh, hv]

theorem inv_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted)
    (hr : ∃ N, ∀ y, N ≤ y → s'.taken y = false) (h : Inv c honest x s) : Inv c honest x s' :=
  ⟨by rw [hh]; exact h.hold, by rw [hv]; exact h.aim, by rw [hh]; exact h.few,
   by rw [hh, tally_frame c hh hv]; exact h.pending, hr⟩

theorem rho_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted) :
    rho c x s' = rho c x s := by
  simp [rho, hh, tally_frame c hh hv]

theorem inv_note {s : St} (a : Act) (h : Inv c honest x s) : Inv c honest x (note s a) := by
  obtain ⟨N, hN⟩ := h.room
  refine ⟨h.hold, h.aim, h.few, h.pending, ⟨max N (a.name + 1), ?_⟩⟩
  intro y hy
  have m1 := Nat.le_max_left N (a.name + 1)
  have m2 := Nat.le_max_right N (a.name + 1)
  show ((y == a.name) || s.taken y) = false
  have h1 : y ≠ a.name := by omega
  have h2 : s.taken y = false := hN y (by omega)
  simp [h1, h2]

theorem aim_addVoice {s : St} (h : ∀ q t', honest q = true → s.voted q t' = true → t' = x)
    (p t : Nat) (hpt : honest p = false ∨ t = x) :
    ∀ q t', honest q = true → (addVoice s p t).voted q t' = true → t' = x := by
  intro q t' hq hv
  have hv' : ((q == p && t' == t) || s.voted q t') = true := hv
  cases h1 : s.voted q t' with
  | true => exact h q t' hq h1
  | false =>
    rw [h1] at hv'
    have h2 : q = p ∧ t' = t := by simpa using hv'
    rcases hpt with hp | ht
    · rw [h2.1, hp] at hq; cases hq
    · rw [h2.2, ht]

theorem tally_addVoice_le (s : St) (p t u : Nat) : tally c s u ≤ tally c (addVoice s p t) u := by
  apply List.countP_mono_left
  intro q _ hq
  have hq' : (s.holder q && s.voted q u) = true := hq
  show (s.holder q && ((q == p && u == t) || s.voted q u)) = true
  revert hq'; cases s.holder q <;> cases s.voted q u <;> simp

/-- a voice for ending `x`, by anyone: the region is kept and nothing more is missing -/
theorem voice_on_x (hx : honest x = false) {s : St} (h : Inv c honest x s) (p : Nat) :
    Inv c honest x (castVoice c s p x) ∧ rho c x (castVoice c s p x) ≤ rho c x s := by
  have haim := aim_addVoice honest x h.aim p x (Or.inr rfl)
  have hmono := tally_addVoice_le c s p x x
  unfold castVoice
  by_cases hpass : c.k ≤ tally c (addVoice s p x) x
  · rw [ite_eq_left hpass]
    refine ⟨⟨?_, haim, ?_, ?_, h.room⟩, ?_⟩
    · intro q hq
      show (!(q == x) && s.holder q) = true
      have hne : q ≠ x := by intro e; rw [e, hx] at hq; cases hq
      simp [hne, h.hold q hq]
    · refine Nat.lt_of_le_of_lt (List.countP_mono_left ?_) h.few
      intro q _ hq
      have hq' : ((!(q == x) && s.holder q) && !honest q) = true := hq
      show (s.holder q && !honest q) = true
      revert hq'; cases (q == x) <;> cases s.holder q <;> cases honest q <;> simp
    · intro hh
      have hh' : (!(x == x) && s.holder x) = true := hh
      simp at hh'
    · have e : rho c x (dropHolder (addVoice s p x) x) = 0 := by simp [rho, dropHolder]
      omega
  · rw [ite_eq_right hpass]
    refine ⟨⟨h.hold, haim, h.few, fun _ => Nat.lt_of_not_le hpass, h.room⟩, ?_⟩
    show (if s.holder x = true then c.k - tally c (addVoice s p x) x else 0)
        ≤ (if s.holder x = true then c.k - tally c s x else 0)
    split <;> omega

/-- a voice for ending anyone else, by a party outside the group: it cannot pass -/
theorem voice_off_x {s : St} (h : Inv c honest x s) (p t : Nat) (hp : honest p = false) (ht : t ≠ x) :
    castVoice c s p t = addVoice s p t ∧ Inv c honest x (addVoice s p t) ∧
      rho c x (addVoice s p t) = rho c x s := by
  have hlt : tally c (addVoice s p t) t < c.k := by
    refine Nat.lt_of_le_of_lt (List.countP_mono_left ?_) h.few
    intro q _ hq
    have hq' : (s.holder q && ((q == p && t == t) || s.voted q t)) = true := hq
    show (s.holder q && !honest q) = true
    cases hh : honest q with
    | true =>
      have hqp : (q == p) = false := by
        cases hqp : (q == p) with
        | false => rfl
        | true =>
          have e : q = p := by simpa using hqp
          rw [e, hp] at hh; cases hh
      have hv : s.voted q t = false := by
        cases hv : s.voted q t with
        | false => rfl
        | true => exact absurd (h.aim q t hh hv) ht
      rw [hqp, hv] at hq'; simp at hq'
    | false =>
      have hq1 : s.holder q = true := by
        cases hq1 : s.holder q with
        | true => rfl
        | false => rw [hq1] at hq'; simp at hq'
      simp [hq1]
  have heq : tally c (addVoice s p t) x = tally c s x := by
    apply List.countP_congr
    intro q _
    show (s.holder q && ((q == p && x == t) || s.voted q x)) = true ↔ (s.holder q && s.voted q x) = true
    have hne : (x == t) = false := by
      have : x ≠ t := fun e => ht e.symm
      simp [this]
    rw [hne]; simp
  refine ⟨?_, ⟨h.hold, aim_addVoice honest x h.aim p t (Or.inl hp), h.few, ?_, h.room⟩, ?_⟩
  · unfold castVoice; rw [ite_eq_right (Nat.not_le.mpr hlt)]
  · intro hh; rw [heq]; exact h.pending hh
  · unfold rho; rw [heq]; rfl

/-- whatever a party outside the group sends, the region is kept and nothing more is missing -/
theorem adv_keeps (hx : honest x = false) {s s' : St} (h : Inv c honest x s)
    (hm : AdvMove c honest s s') : Inv c honest x s' ∧ rho c x s' ≤ rho c x s := by
  obtain ⟨a, hd, rfl⟩ := hm
  have key : Inv c honest x (cond (judge c s a) (apply c s a) s) ∧
      rho c x (cond (judge c s a) (apply c s a) s) ≤ rho c x s := by
    cases judge c s a with
    | false => exact ⟨h, Nat.le_refl _⟩
    | true =>
      show Inv c honest x (apply c s a) ∧ rho c x (apply c s a) ≤ rho c x s
      unfold apply
      cases a.kind with
      | voice t =>
        show Inv c honest x (castVoice c s a.who t) ∧ rho c x (castVoice c s a.who t) ≤ rho c x s
        by_cases htx : t = x
        · rw [htx]; exact voice_on_x c honest x hx h a.who
        · obtain ⟨e, hi, hr⟩ := voice_off_x c honest x h a.who t hd htx
          rw [e]; exact ⟨hi, Nat.le_of_eq hr⟩
      | issue to => exact ⟨inv_frame c honest x (s := s) rfl rfl h.room h, Nat.le_of_eq (rho_frame c x (s := s) rfl rfl)⟩
      | spend v => exact ⟨inv_frame c honest x (s := s) rfl rfl h.room h, Nat.le_of_eq (rho_frame c x (s := s) rfl rfl)⟩
      | bringUp m => exact ⟨inv_frame c honest x (s := s) rfl rfl h.room h, Nat.le_of_eq (rho_frame c x (s := s) rfl rfl)⟩
  exact ⟨inv_note c honest x a key.1, key.2⟩

theorem star_keeps (hx : honest x = false) {s s' : St} (hs : Star (AdvMove c honest) s s') :
    Inv c honest x s → Inv c honest x s' ∧ rho c x s' ≤ rho c x s := by
  induction hs with
  | refl => intro h; exact ⟨h, Nat.le_refl _⟩
  | tail _ hr ih =>
    intro h
    obtain ⟨h1, h2⟩ := ih h
    obtain ⟨h3, h4⟩ := adv_keeps c honest x hx h1 hr
    exact ⟨h3, Nat.le_trans h4 h2⟩

/-- while a voice is still missing, some member of the group can give one, and it is heard -/
theorem hon_step (hx : honest x = false) (hk : c.k ≤ (List.range c.n).countP honest)
    (hfree : ∀ m p, honest p = true → c.barred m p = false)
    {s : St} (h : Inv c honest x s) (hr : rho c x s ≠ 0) :
    ∃ s', HonMove c honest x s s' ∧ Inv c honest x s' ∧ rho c x s' < rho c x s := by
  have hxh : s.holder x = true := by
    cases hh : s.holder x with
    | true => rfl
    | false => exact absurd (by simp [rho, hh]) hr
  have hlt : tally c s x < c.k := h.pending hxh
  obtain ⟨p, hpm, hph, hpf⟩ := exists_of_countP_lt (l := List.range c.n)
    (f := fun p => s.holder p && s.voted p x) (g := honest) (Nat.lt_of_lt_of_le hlt hk)
  have hp : s.holder p = true := h.hold p hph
  have hpf' : (s.holder p && s.voted p x) = false := hpf
  have hnv : s.voted p x = false := by rw [hp] at hpf'; simpa using hpf'
  obtain ⟨N, hN⟩ := h.room
  have hj : judge c s ⟨p, N, 0, .voice x⟩ = true := by
    simp [judge, okK, hN N (Nat.le_refl _), hfree s.pt p hph, hp, hxh]
  have e : adv c s ⟨p, N, 0, .voice x⟩ = note (castVoice c s p x) ⟨p, N, 0, .voice x⟩ := by
    unfold adv; rw [hj]; rfl
  have hstep := voice_on_x c honest x hx h p
  have hstrict : rho c x (castVoice c s p x) < rho c x s := by
    have hgt : tally c s x < tally c (addVoice s p x) x := by
      apply countP_lt_of (p := p)
      · intro q hq
        have hq' : (s.holder q && s.voted q x) = true := hq
        show (s.holder q && ((q == p && x == x) || s.voted q x)) = true
        revert hq'; cases s.holder q <;> cases s.voted q x <;> simp
      · exact hpm
      · exact hpf'
      · show (s.holder p && ((p == p && x == x) || s.voted p x)) = true
        simp [hp]
    have hrs : rho c x s = c.k - tally c s x := by simp [rho, hxh]
    unfold castVoice
    by_cases hpass : c.k ≤ tally c (addVoice s p x) x
    · rw [ite_eq_left hpass]
      have e0 : rho c x (dropHolder (addVoice s p x) x) = 0 := by simp [rho, dropHolder]
      omega
    · rw [ite_eq_right hpass]
      have e1 : rho c x (addVoice s p x) = c.k - tally c (addVoice s p x) x := by
        show (if s.holder x = true then c.k - tally c (addVoice s p x) x else 0) = _
        rw [ite_eq_left hxh]
      omega
  exact ⟨adv c s ⟨p, N, 0, .voice x⟩, ⟨⟨p, N, 0, .voice x⟩, hph, rfl, rfl⟩,
    by rw [e]; exact inv_note c honest x _ hstep.1, by rw [e]; exact hstrict⟩

/-- ENOUGH CAN END (S44, B1's "from three on"), as a game, for any number of holders:
    a group that reaches the number, facing others who are fewer than the number, ends the
    holding of `x` within `k` voices of its own, WHATEVER the others send in between
    (voices, vouchers, bring-ups, refused acts, taken names), in any order and any amount. -/
theorem enough_can_end (hx : honest x = false) (hk : c.k ≤ (List.range c.n).countP honest)
    (hfree : ∀ m p, honest p = true → c.barred m p = false) (s : St) (h : Inv c honest x s) :
    Wins (AdvMove c honest) (HonMove c honest x) (Gone x) c.k s :=
  rank_wins (AdvMove c honest) (HonMove c honest x) (Inv c honest x) (Gone x) (rho c x)
    (fun _ _ hw ha => adv_keeps c honest x hx hw ha)
    (fun _ hw h0 => hon_step c honest x hx hk hfree hw h0)
    (fun s hw h0 => by
      show s.holder x = false
      cases hh : s.holder x with
      | false => rfl
      | true =>
        have h1 := hw.pending hh
        have h2 : rho c x s = c.k - tally c s x := by simp [rho, hh]
        omega)
    c.k s h (by unfold rho; split <;> omega)

/-- FEWER CANNOT (S73, and B1's "with two, neither"): however many acts the others send,
    no member of the group stops holding. -/
theorem fewer_cannot_end (hx : honest x = false) {s s' : St} (h : Inv c honest x s)
    (hs : Star (AdvMove c honest) s s') : ∀ p, honest p = true → s'.holder p = true :=
  (star_keeps c honest x hx hs h).1.hold

end game

theorem s3_inv : Inv c3 (fun p => p == 0 || p == 1) 2 s3 := by
  refine ⟨?_, ?_, ?_, ?_, ⟨0, fun _ _ => rfl⟩⟩
  · intro p hp
    have hp' : p = 0 ∨ p = 1 := by simpa using hp
    show decide (p < 3) = true
    simp; omega
  · intro p t _ h
    have h' : false = true := h
    cases h'
  · decide
  · intro _; decide

/-! ## D. The range on the governance step of Core.lean -/
section narrowed
variable (c : Cfg) (honest : Nat → Bool) (x : Nat) (T : St → Act → Bool)

/-- the gate of Core.lean narrowed by any further rule `T`: an act is heard only if the
    gate's own verdict AND `T` let it through. A refused act still takes its name. -/
def advT (s : St) (a : Act) : St := note (cond (judge c s a && T s a) (apply c s a) s) a

/-- the others at the narrowed gate: any act of the model, heard or refused -/
def AdvMoveT (s s' : St) : Prop := ∃ a : Act, honest a.who = false ∧ s' = advT c T s a

/-- the group at the narrowed gate: a member's voice to end the holding of `x` -/
def HonMoveT (s s' : St) : Prop :=
  ∃ a : Act, honest a.who = true ∧ a.kind = .voice x ∧ s' = advT c T s a

/-- `T` leaves the protected moves of this game open: it never refuses a member's voice
    to end the holding of `x`. It may refuse anything else, of anyone, on any ground. -/
def LeavesOpen : Prop :=
  ∀ (s : St) (a : Act), honest a.who = true → a.kind = .voice x → T s a = true

/-- Core's gate, said as an arrival: heard, the act is applied and its name is taken -/
def heard (s : St) (a : Act) : St := note (apply c s a) a
def Outside (a : Act) : Prop := honest a.who = false
def Protected (_ : St) (a : Act) : Prop := honest a.who = true ∧ a.kind = .voice x

theorem adv_is_arrive (s : St) (a : Act) :
    adv c s a = arrive (heard c) note (judge c) s a := by
  show note (cond (judge c s a) (apply c s a) s) a =
    cond (judge c s a) (note (apply c s a) a) (note s a)
  cases judge c s a <;> rfl

theorem advT_is_arrive (s : St) (a : Act) :
    advT c T s a = arrive (heard c) note (narrowBy (judge c) T) s a := by
  show note (cond (judge c s a && T s a) (apply c s a) s) a =
    cond (judge c s a && T s a) (note (apply c s a) a) (note s a)
  cases (judge c s a && T s a) <;> rfl

/-- what a refused act leaves on this gate (its name is taken, nothing else) is something
    the others could already do: a bring-up to point 0 under the same name leaves exactly
    that, heard or refused -/
theorem refusal_is_nothing_new (s : St) (a : Act) (hd : honest a.who = false) :
    AdvMove c honest s (note s a) := by
  refine ⟨⟨a.who, a.name, a.basedOn, .bringUp 0⟩, hd, ?_⟩
  have hm : max s.pt 0 = s.pt := Nat.max_eq_left (Nat.zero_le _)
  have e : apply c s ⟨a.who, a.name, a.basedOn, .bringUp 0⟩ = s := by
    show ({ s with pt := max s.pt 0 } : St) = s
    rw [hm]
  show note s a = note (cond (judge c s ⟨a.who, a.name, a.basedOn, .bringUp 0⟩)
    (apply c s ⟨a.who, a.name, a.basedOn, .bringUp 0⟩) s) ⟨a.who, a.name, a.basedOn, .bringUp 0⟩
  rw [e]
  cases judge c s ⟨a.who, a.name, a.basedOn, .bringUp 0⟩ <;> rfl

theorem adv_to_arrive {s t : St} (h : AdvMove c honest s t) :
    AdvOf (heard c) note (judge c) (Outside honest) s t := by
  obtain ⟨a, hd, rfl⟩ := h
  exact ⟨a, hd, adv_is_arrive c s a⟩

theorem adv_of_arrive {s t : St} (h : AdvOf (heard c) note (judge c) (Outside honest) s t) :
    AdvMove c honest s t := by
  obtain ⟨a, hd, rfl⟩ := h
  exact ⟨a, hd, (adv_is_arrive c s a).symm⟩

theorem hon_to_arrive {s t : St} (h : HonMove c honest x s t) :
    HonOf (heard c) note (judge c) (Protected honest x) s t := by
  obtain ⟨a, hh, hv, rfl⟩ := h
  exact ⟨a, ⟨hh, hv⟩, adv_is_arrive c s a⟩

theorem advT_to_arrive {s t : St} (h : AdvMoveT c honest T s t) :
    AdvOf (heard c) note (narrowBy (judge c) T) (Outside honest) s t := by
  obtain ⟨a, hd, rfl⟩ := h
  exact ⟨a, hd, advT_is_arrive c T s a⟩

theorem honT_of_arrive {s t : St}
    (h : HonOf (heard c) note (narrowBy (judge c) T) (Protected honest x) s t) :
    HonMoveT c honest x T s t := by
  obtain ⟨a, ⟨hh, hv⟩, rfl⟩ := h
  exact ⟨a, hh, hv, (advT_is_arrive c T s a).symm⟩

/-- ENOUGH CAN END, UNDER ANY NARROWING. `enough_can_end` of Core.lean, for every rule
    `T` that anyone adds to the gate, so long as `T` never refuses a member's voice to end
    the holding of `x`: the group still ends it within `k` voices of its own, whatever the
    others send in between, heard or refused by the gate or by `T`. -/
theorem enough_can_end_under_any_narrowing (hopen : LeavesOpen honest x T)
    (hx : honest x = false) (hk : c.k ≤ (List.range c.n).countP honest)
    (hfree : ∀ m p, honest p = true → c.barred m p = false) (s : St) (h : Inv c honest x s) :
    Wins (AdvMoveT c honest T) (HonMoveT c honest x T) (Gone x) c.k s := by
  have h0 := enough_can_end c honest x hx hk hfree s h
  have h1 : Wins (AdvOf (heard c) note (judge c) (Outside honest))
      (HonOf (heard c) note (judge c) (Protected honest x)) (Gone x) c.k s :=
    wins_mono (fun _ _ => adv_of_arrive c honest) (fun _ _ => hon_to_arrive c honest x) c.k s h0
  have h2 := any_narrowing_preserves_wins (heard c) note (judge c) T (Outside honest)
    (Protected honest x) (Gone x) (fun s a hp => hopen s a hp.1 hp.2)
    (fun s a hd => adv_to_arrive c honest (refusal_is_nothing_new c honest s a hd)) c.k s h1
  exact wins_mono (fun _ _ => advT_to_arrive c honest T) (fun _ _ => honT_of_arrive c honest x T)
    c.k s h2

/-- and no narrowing lets the others end a member: `fewer_cannot_end` at the narrowed gate -/
theorem fewer_cannot_end_under_any_narrowing (hx : honest x = false) {s s' : St}
    (h : Inv c honest x s) (hs : Star (AdvMoveT c honest T) s s') :
    ∀ p, honest p = true → s'.holder p = true := by
  have hsub : ∀ s t, AdvMoveT c honest T s t → AdvMove c honest s t := by
    intro s t hm
    obtain ⟨a, hd, rfl⟩ := hm
    cases hT : T s a with
    | true =>
      refine ⟨a, hd, ?_⟩
      show note (cond (judge c s a && T s a) (apply c s a) s) a =
        note (cond (judge c s a) (apply c s a) s) a
      rw [hT, Bool.and_true]
    | false =>
      have e : advT c T s a = note s a := by
        show note (cond (judge c s a && T s a) (apply c s a) s) a = note s a
        rw [hT, Bool.and_false]; rfl
      rw [e]; exact refusal_is_nothing_new c honest s a hd
  exact fewer_cannot_end c honest x hx h (star_mono hsub hs)
end narrowed

/-- Three holders, the number two, and ANY further rule that leaves the voices of holders
    0 and 1 against holder 2 open: they still end holder 2, whatever 2 does. -/
theorem three_holders_two_end_the_third_under_any_rule (T : St → Act → Bool)
    (hopen : LeavesOpen (fun p => p == 0 || p == 1) 2 T) :
    Wins (AdvMoveT c3 (fun p => p == 0 || p == 1) T)
      (HonMoveT c3 (fun p => p == 0 || p == 1) 2 T) (Gone 2) 2 s3 :=
  enough_can_end_under_any_narrowing c3 (fun p => p == 0 || p == 1) 2 T hopen
    (by decide) (by decide) (fun _ _ _ => rfl) s3 s3_inv

/-- The condition is needed on this gate too: a rule that refuses every voice leaves
    holder 2 holding, whatever anyone sends. -/
theorem a_rule_that_closes_the_voice_ends_nothing (c : Cfg) (s : St) (as : List Act) (p : Nat) :
    (as.foldl (advT c (fun _ a => match a.kind with | .voice _ => false | _ => true)) s).holder p
      = s.holder p := by
  induction as generalizing s with
  | nil => rfl
  | cons a as ih =>
    show (as.foldl _ (advT c _ s a)).holder p = s.holder p
    rw [ih]
    show (cond (judge c s a && (match a.kind with | .voice _ => false | _ => true))
      (apply c s a) s).holder p = s.holder p
    unfold apply
    cases a.kind with
    | voice t => rw [Bool.and_false]; rfl
    | issue to => cases judge c s a <;> rfl
    | spend v => cases judge c s a <;> rfl
    | bringUp m => cases judge c s a <;> rfl

/-! ## Axioms: the copied theorems of Core.lean, then the new ones -/
#print axioms countP_lt_of
#print axioms exists_of_countP_lt
#print axioms tally_frame
#print axioms inv_frame
#print axioms rho_frame
#print axioms inv_note
#print axioms aim_addVoice
#print axioms tally_addVoice_le
#print axioms voice_on_x
#print axioms voice_off_x
#print axioms adv_keeps
#print axioms star_keeps
#print axioms hon_step
#print axioms enough_can_end
#print axioms fewer_cannot_end
#print axioms s3_inv
#print axioms adv_is_arrive
#print axioms advT_is_arrive
#print axioms refusal_is_nothing_new
#print axioms adv_to_arrive
#print axioms adv_of_arrive
#print axioms hon_to_arrive
#print axioms advT_to_arrive
#print axioms honT_of_arrive
#print axioms enough_can_end_under_any_narrowing
#print axioms fewer_cannot_end_under_any_narrowing
#print axioms three_holders_two_end_the_third_under_any_rule
#print axioms a_rule_that_closes_the_voice_ends_nothing

end Core

/-! ## Axioms: parts A and B -/
#print axioms rank_wins
#print axioms three_line_world_wins
#print axioms star_mono
#print axioms wins_mono
#print axioms any_narrowing_preserves_wins
#print axioms any_narrowing_preserves_rank_wins
#print axioms closing_a_protected_move_loses

end GameRange
