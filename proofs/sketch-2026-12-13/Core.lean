/-! Core.lean: the surviving pieces of 13 December on ONE small model of a line.
    Scratch, core Lean only. A sketch about a small model, not about the store.

    The model (section 0): one line of acts. An act says who sent it, its name, the point
    of the base its writer claims to have seen (`basedOn`), and what it does. The gate keeps
    every act that arrives, with the base point the LINE had seen and the verdict.
    Four kinds of act are enough for everything below:
      voice t    a holder's voice to end the holding of t (a warrant; passes at the number k)
      issue to   a holder issues a one-use voucher; the voucher is named by this act's name
      spend v    the voucher's holder uses it
      bringUp m  the line is moved up to point m of the base

    What is proved on it:
      1. Gate = reading computed early (and: a filter is not a re-fold).
      2. Ratchet: the gate-seen point only rises, so a claimed `basedOn` cannot backdate.
      3. Naming: names that are digests of content cannot contend; chosen names can.
      4. Deciding together as a game: `rank_wins` of Check.lean on this gate, any n and k.
      5. What remains is a reading: a dead voice is not counted (snap-back); a voucher is
         spent at most once; a voucher whose issuer was ended is never spent. -/

namespace Core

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

/-- the gate: acts arrive oldest first; it gives the state and the record -/
def gate (c : Cfg) : St → List Act → St × List Entry
  | s, [] => (s, [])
  | s, a :: as => ((gate c (adv c s a) as).1, ⟨a, s.pt, judge c s a⟩ :: (gate c (adv c s a) as).2)

/-! ## 1. The gate is a reading computed early -/

/-- a reading of the bare sequence of acts: no stored verdict, no stored state -/
def stateAt (c : Cfg) (s : St) (as : List Act) : St := as.foldl (adv c) s

def entryAt (c : Cfg) (s : St) (as : List Act) (i : Nat) : Option Entry :=
  (as[i]?).map (fun a => ⟨a, (stateAt c s (as.take i)).pt, judge c (stateAt c s (as.take i)) a⟩)

theorem gate_state (c : Cfg) : ∀ (as : List Act) (s : St), (gate c s as).1 = stateAt c s as
  | [], _ => rfl
  | a :: as, s => by
    show (gate c (adv c s a) as).1 = stateAt c (adv c s a) as
    exact gate_state c as _

/-- What the gate wrote at arrival `i` is what a reader computes later from the sequence
    of acts alone, by folding the first `i` of them. -/
theorem gate_is_reading (c : Cfg) :
    ∀ (as : List Act) (s : St) (i : Nat), (gate c s as).2[i]? = entryAt c s as i
  | [], _, _ => by simp [gate, entryAt]
  | a :: as, s, 0 => by simp [gate, entryAt, stateAt]
  | a :: as, s, i + 1 => by
    have ih := gate_is_reading c as (adv c s a) i
    simp only [entryAt, stateAt] at ih
    simp [gate, entryAt, stateAt, ih]

/-- and nothing that arrives later changes it -/
theorem sealed (c : Cfg) (s : St) (as later : List Act) (i : Nat) (h : i < as.length) :
    entryAt c s (as ++ later) i = entryAt c s as i := by
  unfold entryAt
  rw [List.getElem?_append_left h, List.take_append_of_le_length (Nat.le_of_lt h)]

/-- The other end of the dial: a rebuild that reads the kept verdicts and never judges. -/
def replay (c : Cfg) : St → List Entry → St
  | s, [] => s
  | s, e :: es => replay c (note (cond e.ok (apply c s e.act) s) e.act) es

theorem replay_gate (c : Cfg) : ∀ (as : List Act) (s : St), replay c s (gate c s as).2 = (gate c s as).1
  | [], _ => rfl
  | a :: as, s => by
    show replay c (adv c s a) (gate c (adv c s a) as).2 = (gate c (adv c s a) as).1
    exact replay_gate c as _

def oks (c : Cfg) (s : St) (as : List Act) : List Bool := (gate c s as).2.map (·.ok)

/-- three holders, the number is two, the base bars nobody -/
def c3 : Cfg := ⟨3, 2, fun _ _ => false⟩
/-- the same, but the base bars party 2 at every point -/
def c3bar : Cfg := ⟨3, 2, fun _ p => p == 2⟩
def s3 : St := ⟨fun p => decide (p < 3), fun _ _ => false, fun _ => none, fun _ => false, fun _ => false, 0⟩

/-- Judging the old record again under changed code changes an old answer.
    Reading the kept verdicts (`replay`) cannot: it never calls `judge`. -/
theorem judging_again_under_new_code_differs :
    oks c3 s3 [⟨2, 0, 0, .issue 1⟩] = [true] ∧ oks c3bar s3 [⟨2, 0, 0, .issue 1⟩] = [false] := by
  decide

/-- A rule moved from the gate to a later reading must be folded again, not filtered.
    Rule: "party 2 is barred". At the gate: 2's voice is refused and holder 0 stays.
    Without it, and with 2's voice then hidden from the view: holder 0 is gone all the same. -/
theorem a_filter_is_not_a_refold :
    (stateAt c3bar s3 [⟨2, 0, 0, .voice 0⟩, ⟨1, 1, 0, .voice 0⟩]).holder 0 = true ∧
    (stateAt c3 s3 [⟨2, 0, 0, .voice 0⟩, ⟨1, 1, 0, .voice 0⟩]).holder 0 = false := by
  decide

/-! ## 2. The ratchet -/

theorem castVoice_pt (c : Cfg) (s : St) (p t : Nat) : (castVoice c s p t).pt = s.pt := by
  unfold castVoice; split <;> rfl

theorem apply_pt (c : Cfg) (s : St) (a : Act) : s.pt ≤ (apply c s a).pt := by
  unfold apply
  cases a.kind with
  | voice t => show s.pt ≤ (castVoice c s a.who t).pt; rw [castVoice_pt]; exact Nat.le_refl _
  | issue to => exact Nat.le_refl _
  | spend v => exact Nat.le_refl _
  | bringUp m => exact Nat.le_max_left _ _

/-- the point a line has seen never goes back -/
theorem pt_mono (c : Cfg) (s : St) (a : Act) : s.pt ≤ (adv c s a).pt := by
  unfold adv
  cases judge c s a
  · exact Nat.le_refl _
  · exact apply_pt c s a

theorem seen_ge (c : Cfg) : ∀ (as : List Act) (s : St) (e : Entry), e ∈ (gate c s as).2 → s.pt ≤ e.seen
  | [], s, e, h => by simp [gate] at h
  | a :: as, s, e, h => by
    simp only [gate, List.mem_cons] at h
    rcases h with rfl | h
    · exact Nat.le_refl _
    · exact Nat.le_trans (pt_mono c s a) (seen_ge c as _ e h)

/-- along the record, the gate-seen points only rise -/
theorem seen_mono (c : Cfg) :
    ∀ (as : List Act) (s : St), List.Pairwise (fun e f => e.seen ≤ f.seen) (gate c s as).2
  | [], s => by simp [gate]
  | a :: as, s => by
    simp only [gate, List.pairwise_cons]
    exact ⟨fun e he => Nat.le_trans (pt_mono c s a) (seen_ge c as _ e he), seen_mono c as _⟩

/-- THE RATCHET. If the base bars `p` from point `m0` on, and the line has seen `m0`, then every
    later act of `p` on this line is refused: whatever it claims in `basedOn`, whatever its name. -/
theorem ratchet (c : Cfg) (p m0 : Nat) (hbar : ∀ m, m0 ≤ m → c.barred m p = true) :
    ∀ (as : List Act) (s : St), m0 ≤ s.pt →
      ∀ e, e ∈ (gate c s as).2 → e.act.who = p → e.ok = false
  | [], s, _, e, h, _ => by simp [gate] at h
  | a :: as, s, hs, e, h, hw => by
    simp only [gate, List.mem_cons] at h
    rcases h with rfl | h
    · have hw' : a.who = p := hw
      have hb : c.barred s.pt a.who = true := by rw [hw']; exact hbar _ hs
      show judge c s a = false
      simp [judge, hb]
    · exact ratchet c p m0 hbar as _ (Nat.le_trans hs (pt_mono c s a)) e h hw

/-- the verdict does not read the claim at all -/
theorem basedOn_is_inert (c : Cfg) (s : St) (a : Act) (b : Nat) :
    judge c s { a with basedOn := b } = judge c s a ∧ adv c s { a with basedOn := b } = adv c s a :=
  ⟨rfl, rfl⟩

/-- The gate that is NOT split: it judges by the point the writer claims. -/
def judgeClaimed (c : Cfg) (s : St) (a : Act) : Bool :=
  !s.taken a.name && !c.barred a.basedOn a.who && okK s a.who a.kind

/-- On it, backdating works: party 1 is barred from point 5 on, the line has seen point 9,
    and an act of party 1 that claims point 2 is heard. The split gate refuses it. -/
theorem backdating_works_when_the_claim_judges :
    ∃ (c : Cfg) (s : St) (a : Act), (∀ m, 5 ≤ m → c.barred m 1 = true) ∧ 5 ≤ s.pt ∧ a.who = 1 ∧
      judgeClaimed c s a = true ∧ judge c s a = false :=
  ⟨⟨3, 2, fun m p => decide (5 ≤ m) && p == 1⟩, { s3 with pt := 9 }, ⟨1, 0, 2, .issue 0⟩,
    by intro m h; simp [h], by decide, rfl, by decide, by decide⟩

/-! ## 3. Naming -/

/-- the act's name is a digest of everything else in it -/
def Named (dg : Nat → Nat → Kind → Nat) (a : Act) : Prop := a.name = dg a.who a.basedOn a.kind

theorem named_inj (dg : Nat → Nat → Kind → Nat)
    (hinj : ∀ w b k w' b' k', dg w b k = dg w' b' k' → w = w' ∧ b = b' ∧ k = k')
    {a b : Act} (ha : Named dg a) (hb : Named dg b) (h : a.name = b.name) : a = b := by
  have h0 : dg a.who a.basedOn a.kind = dg b.who b.basedOn b.kind := by
    unfold Named at ha hb; rw [← ha, ← hb, h]
  obtain ⟨h1, h2, h3⟩ := hinj _ _ _ _ _ _ h0
  cases a; cases b
  simp only [Act.mk.injEq]
  exact ⟨h1, h, h2, h3⟩

theorem castVoice_taken (c : Cfg) (s : St) (p t : Nat) : (castVoice c s p t).taken = s.taken := by
  unfold castVoice; split <;> rfl

theorem apply_taken (c : Cfg) (s : St) (a : Act) : (apply c s a).taken = s.taken := by
  unfold apply
  cases a.kind with
  | voice t => exact castVoice_taken c s a.who t
  | issue to => rfl
  | spend v => rfl
  | bringUp m => rfl

theorem adv_taken (c : Cfg) (s : St) (a : Act) (x : Nat) :
    (adv c s a).taken x = ((x == a.name) || s.taken x) := by
  unfold adv
  cases judge c s a
  · rfl
  · show ((x == a.name) || (apply c s a).taken x) = ((x == a.name) || s.taken x)
    rw [apply_taken]

/-- a name is taken exactly when an act with that name has arrived -/
theorem taken_iff (c : Cfg) : ∀ (as : List Act) (s : St) (x : Nat),
    (stateAt c s as).taken x = true ↔ (s.taken x = true ∨ ∃ a, a ∈ as ∧ a.name = x)
  | [], s, x => by simp [stateAt]
  | a :: as, s, x => by
    have ih := taken_iff c as (adv c s a) x
    simp only [stateAt, List.foldl_cons] at ih ⊢
    rw [ih, adv_taken]
    constructor
    · rintro (h | ⟨b, hb, hx⟩)
      · cases h1 : s.taken x with
        | true => exact Or.inl rfl
        | false =>
          rw [h1] at h
          have h2 : x = a.name := by simpa using h
          exact Or.inr ⟨a, List.mem_cons_self, h2.symm⟩
      · exact Or.inr ⟨b, List.mem_cons_of_mem _ hb, hx⟩
    · rintro (h | ⟨b, hb, hx⟩)
      · exact Or.inl (by simp [h])
      · rcases List.mem_cons.mp hb with hba | hb'
        · exact Or.inl (by rw [← hx, hba]; simp)
        · exact Or.inr ⟨b, hb', hx⟩

/-- NAMING, 1. With digest names on a fresh line, an act finds its name taken exactly when
    that very act has already arrived. No other act can ever stand in its way. -/
theorem content_names_block_only_retries (c : Cfg) (dg : Nat → Nat → Kind → Nat)
    (hinj : ∀ w b k w' b' k', dg w b k = dg w' b' k' → w = w' ∧ b = b' ∧ k = k')
    (as : List Act) (s : St) (a : Act) (h0 : ∀ x, s.taken x = false)
    (has : ∀ b, b ∈ as → Named dg b) (ha : Named dg a) :
    (stateAt c s as).taken a.name = true ↔ a ∈ as := by
  rw [taken_iff]
  constructor
  · rintro (h | ⟨b, hb, hx⟩)
    · rw [h0] at h; cases h
    · have e : b = a := named_inj dg hinj (has b hb) ha hx
      rw [← e]; exact hb
  · intro h; exact Or.inr ⟨a, h, rfl⟩

/-- NAMING, 2. So the arrival of a different act never changes whether an act's name is free:
    through names, no two acts are rivals. -/
theorem content_names_never_rival (c : Cfg) (dg : Nat → Nat → Kind → Nat)
    (hinj : ∀ w b k w' b' k', dg w b k = dg w' b' k' → w = w' ∧ b = b' ∧ k = k')
    (s : St) (a b : Act) (ha : Named dg a) (hb : Named dg b) (hne : a ≠ b) :
    (adv c s b).taken a.name = s.taken a.name := by
  rw [adv_taken]
  have h : a.name ≠ b.name := fun h => hne (named_inj dg hinj ha hb h)
  simp [h]

/-- NAMING, 3. With chosen names they are: two parties claim the name 7. Whichever arrives
    first is heard and the other is refused. The verdicts are not a function of the SET of acts,
    so the order of arrival has to be on the record. -/
theorem chosen_names_rival :
    oks c3 s3 [⟨0, 7, 0, .issue 1⟩, ⟨2, 7, 0, .issue 2⟩] = [true, false] ∧
    oks c3 s3 [⟨2, 7, 0, .issue 2⟩, ⟨0, 7, 0, .issue 1⟩] = [true, false] := by
  decide

/-! ## 4. Deciding together, as a game on this gate -/

/-- any number of adversary moves, one after another (copied from Check.lean) -/
inductive Star {S : Type} (R : S → S → Prop) : S → S → Prop where
  | refl (s : S) : Star R s s
  | tail {s t u : S} : Star R s t → R t u → Star R s u

/-- copied from Check.lean -/
def Wins {S : Type} (Adv P : S → S → Prop) (G : S → Prop) : Nat → S → Prop
  | 0, s => G s
  | n + 1, s => G s ∨ ∀ s1, Star Adv s s1 → (G s1 ∨ ∃ s2, P s1 s2 ∧ Wins Adv P G n s2)

/-- copied from Check.lean -/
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

/-- Three holders, the number two: holders 0 and 1 end holder 2, whatever 2 does. -/
theorem three_holders_two_end_the_third :
    Wins (AdvMove c3 (fun p => p == 0 || p == 1)) (HonMove c3 (fun p => p == 0 || p == 1) 2) (Gone 2) 2 s3 :=
  enough_can_end c3 (fun p => p == 0 || p == 1) 2 (by decide) (by decide) (fun _ _ _ => rfl) s3 s3_inv

def c5 : Cfg := ⟨5, 2, fun _ _ => false⟩
def s5 : St := ⟨fun p => decide (p < 5), fun _ _ => false, fun _ => none, fun _ => false, fun _ => false, 0⟩

/-- The condition "the others are fewer than the number" is needed. Five holders, the number
    two: holders 3 and 4 end 0, then 1, then 2. (The search of M1 could not reach five holders.) -/
theorem two_of_five_take_the_layer :
    (stateAt c5 s5 [⟨3, 0, 0, .voice 0⟩, ⟨4, 1, 0, .voice 0⟩, ⟨3, 2, 0, .voice 1⟩, ⟨4, 3, 0, .voice 1⟩,
      ⟨3, 4, 0, .voice 2⟩, ⟨4, 5, 0, .voice 2⟩]).holder 0 = false ∧
    (stateAt c5 s5 [⟨3, 0, 0, .voice 0⟩, ⟨4, 1, 0, .voice 0⟩, ⟨3, 2, 0, .voice 1⟩, ⟨4, 3, 0, .voice 1⟩,
      ⟨3, 4, 0, .voice 2⟩, ⟨4, 5, 0, .voice 2⟩]).holder 1 = false ∧
    (stateAt c5 s5 [⟨3, 0, 0, .voice 0⟩, ⟨4, 1, 0, .voice 0⟩, ⟨3, 2, 0, .voice 1⟩, ⟨4, 3, 0, .voice 1⟩,
      ⟨3, 4, 0, .voice 2⟩, ⟨4, 5, 0, .voice 2⟩]).holder 2 = false := by
  decide

/-! ## 5. What remains is a reading -/

theorem countP_drop_one (n : Nat) (f g : Nat → Bool) (q : Nat) (hq : q < n) (hf : f q = true)
    (hg : g q = false) (hsame : ∀ p, p ≠ q → g p = f p) :
    (List.range n).countP g + 1 = (List.range n).countP f := by
  induction n with
  | zero => omega
  | succ n ih =>
    rw [List.range_succ, List.countP_append, List.countP_append, List.countP_singleton,
      List.countP_singleton]
    by_cases hqn : q = n
    · have e : (List.range n).countP g = (List.range n).countP f := by
        apply List.countP_congr
        intro p hp
        have hpq : p ≠ q := by have := List.mem_range.mp hp; omega
        rw [hsame p hpq]
      have hf' : f n = true := hqn ▸ hf
      have hg' : g n = false := hqn ▸ hg
      rw [e, hf', hg']; simp
    · have h1 := ih (by omega)
      have e : g n = f n := hsame n (fun e => hqn e.symm)
      rw [e]; omega

/-- SNAP-BACK. When a holder `q` stops holding, every count she had voiced in drops by one:
    what was still missing there is missing again. Nothing has to be updated for this:
    the count is read off who holds now. -/
theorem snap_back (c : Cfg) (s : St) (q t : Nat) (hq : q < c.n) (hh : s.holder q = true)
    (hv : s.voted q t = true) : tally c (dropHolder s q) t + 1 = tally c s t := by
  show (List.range c.n).countP (fun p => (!(p == q) && s.holder p) && s.voted p t) + 1
      = (List.range c.n).countP (fun p => s.holder p && s.voted p t)
  have h3 : ∀ p, p ≠ q →
      ((!(p == q) && s.holder p) && s.voted p t) = (s.holder p && s.voted p t) := by
    intro p hp
    have e : (p == q) = false := by simp [hp]
    simp [e]
  exact countP_drop_one c.n (fun p => s.holder p && s.voted p t)
    (fun p => (!(p == q) && s.holder p) && s.voted p t) q hq (by simp [hh, hv]) (by simp) h3

/-- the same, said of the gate's own step: the voice that ends `q` reopens what `q` had voiced -/
theorem ending_a_holder_reopens_what_she_voiced (c : Cfg) (s : St) (p q t : Nat) (hq : q < c.n)
    (hpass : c.k ≤ tally c (addVoice s p q) q) (hh : s.holder q = true) (hv : s.voted q t = true) :
    tally c (castVoice c s p q) t + 1 = tally c (addVoice s p q) t := by
  unfold castVoice; rw [ite_eq_left hpass]
  exact snap_back c (addVoice s p q) q t hq hh
    (by show ((q == p && t == q) || s.voted q t) = true; simp [hv])

/-- the count a stored table of voices would give -/
def storedTally (c : Cfg) (s : St) (t : Nat) : Nat := (List.range c.n).countP (fun p => s.voted p t)

/-- A dead voice is not counted. Holder 2 voices to end 0, then 0 and 1 end 2, then 1 alone
    voices to end 0. The stored voices against 0 number two, which is the number. The reading
    counts one, and holder 0 stays. A gate that counted the stored table would have let one
    holder alone end another. -/
theorem a_dead_voice_is_not_counted :
    (stateAt c3 s3 [⟨2, 0, 0, .voice 0⟩, ⟨0, 1, 0, .voice 2⟩, ⟨1, 2, 0, .voice 2⟩, ⟨1, 3, 0, .voice 0⟩]).holder 2 = false ∧
    (stateAt c3 s3 [⟨2, 0, 0, .voice 0⟩, ⟨0, 1, 0, .voice 2⟩, ⟨1, 2, 0, .voice 2⟩, ⟨1, 3, 0, .voice 0⟩]).holder 0 = true ∧
    tally c3 (stateAt c3 s3 [⟨2, 0, 0, .voice 0⟩, ⟨0, 1, 0, .voice 2⟩, ⟨1, 2, 0, .voice 2⟩, ⟨1, 3, 0, .voice 0⟩]) 0 = 1 ∧
    storedTally c3 (stateAt c3 s3 [⟨2, 0, 0, .voice 0⟩, ⟨0, 1, 0, .voice 2⟩, ⟨1, 2, 0, .voice 2⟩, ⟨1, 3, 0, .voice 0⟩]) 0 = 2 := by
  decide

/-! ### The one-use voucher -/

/-- how many heard spends of voucher `v` a record holds -/
def spends (v : Nat) : List Entry → Nat
  | [] => 0
  | e :: es => (if (e.ok && decide (e.act.kind = .spend v)) = true then 1 else 0) + spends v es

theorem castVoice_spent (c : Cfg) (s : St) (p t : Nat) : (castVoice c s p t).spent = s.spent := by
  unfold castVoice; split <;> rfl

theorem spent_stays (c : Cfg) (s : St) (a : Act) (v : Nat) (h : s.spent v = true) :
    (adv c s a).spent v = true := by
  unfold adv
  cases judge c s a with
  | false => exact h
  | true =>
    show (apply c s a).spent v = true
    unfold apply
    cases a.kind with
    | voice t => show (castVoice c s a.who t).spent v = true; rw [castVoice_spent]; exact h
    | issue to => exact h
    | spend w => show ((v == w) || s.spent v) = true; simp [h]
    | bringUp m => exact h

theorem judge_spend_spent (c : Cfg) {s : St} {a : Act} {v : Nat} (h : s.spent v = true)
    (hk : a.kind = .spend v) : judge c s a = false := by
  unfold judge; rw [hk]
  cases hv : s.voucher v <;> simp [okK, hv, h]

theorem spend_marks (c : Cfg) {s : St} {a : Act} {v : Nat} (hj : judge c s a = true)
    (hk : a.kind = .spend v) : (adv c s a).spent v = true := by
  unfold adv; rw [hj]
  show (apply c s a).spent v = true
  unfold apply; rw [hk]
  show ((v == v) || s.spent v) = true
  simp

theorem spends_zero (c : Cfg) (v : Nat) :
    ∀ (as : List Act) (s : St), s.spent v = true → spends v (gate c s as).2 = 0
  | [], _, _ => rfl
  | a :: as, s, h => by
    show (if (judge c s a && decide (a.kind = .spend v)) = true then 1 else 0)
        + spends v (gate c (adv c s a) as).2 = 0
    rw [spends_zero c v as (adv c s a) (spent_stays c s a v h)]
    have hj : (judge c s a && decide (a.kind = .spend v)) = false := by
      by_cases hk : a.kind = .spend v
      · rw [judge_spend_spent c h hk]; rfl
      · simp [hk]
    rw [hj]; rfl

/-- NO DOUBLE SPEND. In every record of the gate, from every state, a voucher is spent
    at most once. -/
theorem voucher_spent_at_most_once (c : Cfg) (v : Nat) :
    ∀ (as : List Act) (s : St), spends v (gate c s as).2 ≤ 1
  | [], _ => Nat.zero_le 1
  | a :: as, s => by
    show (if (judge c s a && decide (a.kind = .spend v)) = true then 1 else 0)
        + spends v (gate c (adv c s a) as).2 ≤ 1
    by_cases hc : (judge c s a && decide (a.kind = .spend v)) = true
    · have hj : judge c s a = true := by revert hc; cases judge c s a <;> simp
      have hk : a.kind = .spend v := by
        have hd : decide (a.kind = .spend v) = true := by
          revert hc; cases decide (a.kind = .spend v) <;> simp
        exact of_decide_eq_true hd
      have h0 := spends_zero c v as _ (spend_marks c hj hk)
      rw [ite_eq_left hc]; omega
    · rw [ite_eq_right hc]
      have := voucher_spent_at_most_once c v as (adv c s a)
      omega

/-! ### The voucher falls with its issuer -/

theorem castVoice_holder (c : Cfg) (s : St) (p t q : Nat) :
    (castVoice c s p t).holder q = true → s.holder q = true := by
  unfold castVoice; split
  · intro h
    have h' : (!(q == t) && s.holder q) = true := h
    revert h'; cases (q == t) <;> simp
  · exact id

/-- in this model nobody is let in again: one who stopped holding stays out -/
theorem adv_holder (c : Cfg) (s : St) (a : Act) (q : Nat) :
    (adv c s a).holder q = true → s.holder q = true := by
  unfold adv
  cases judge c s a with
  | false => exact id
  | true =>
    show (apply c s a).holder q = true → s.holder q = true
    unfold apply
    cases a.kind with
    | voice t => exact castVoice_holder c s a.who t q
    | issue to => exact id
    | spend v => exact id
    | bringUp m => exact id

/-- every voucher's name is on the line -/
def Kept (s : St) : Prop := ∀ v g, s.voucher v = some g → s.taken v = true

theorem apply_voucher (c : Cfg) (s : St) (a : Act) (v : Nat) :
    (apply c s a).voucher v = s.voucher v ∨ v = a.name := by
  unfold apply
  cases a.kind with
  | voice t =>
    left; show (castVoice c s a.who t).voucher v = s.voucher v
    unfold castVoice; split <;> rfl
  | issue to =>
    by_cases hv : v = a.name
    · exact Or.inr hv
    · left; show (if v = a.name then some (a.who, to) else s.voucher v) = s.voucher v
      rw [ite_eq_right hv]
  | spend w => exact Or.inl rfl
  | bringUp m => exact Or.inl rfl

theorem voucher_stays (c : Cfg) (s : St) (a : Act) (hI : Kept s) (v : Nat) (g : Nat × Nat)
    (hv : s.voucher v = some g) : (adv c s a).voucher v = some g := by
  show (cond (judge c s a) (apply c s a) s).voucher v = some g
  cases hj : judge c s a with
  | false => exact hv
  | true =>
    show (apply c s a).voucher v = some g
    rcases apply_voucher c s a v with e | e
    · rw [e]; exact hv
    · have ht : s.taken a.name = true := by rw [← e]; exact hI v g hv
      have hf : judge c s a = false := by simp [judge, ht]
      rw [hf] at hj; cases hj

theorem kept_adv (c : Cfg) (s : St) (a : Act) (hI : Kept s) : Kept (adv c s a) := by
  intro v g hv
  show ((v == a.name) || (cond (judge c s a) (apply c s a) s).taken v) = true
  by_cases hva : v = a.name
  · simp [hva]
  · have hv' : (cond (judge c s a) (apply c s a) s).voucher v = some g := hv
    have hs : s.voucher v = some g := by
      cases hj : judge c s a with
      | false => rw [hj] at hv'; exact hv'
      | true =>
        rw [hj] at hv'
        rcases apply_voucher c s a v with e | e
        · rw [← e]; exact hv'
        · exact absurd e hva
    have ht : (cond (judge c s a) (apply c s a) s).taken v = true := by
      cases judge c s a with
      | false => exact hI v g hs
      | true => show (apply c s a).taken v = true; rw [apply_taken]; exact hI v g hs
    rw [ht]; exact Bool.or_true _

/-- LIVE SPINE. A voucher whose issuer no longer holds is never spent, in any later record. -/
theorem dead_issuer_voucher_never_spends (c : Cfg) (v iss to : Nat) :
    ∀ (as : List Act) (s : St), Kept s → s.voucher v = some (iss, to) → s.holder iss = false →
      ∀ e, e ∈ (gate c s as).2 → e.act.kind = .spend v → e.ok = false
  | [], s, _, _, _, e, h, _ => by simp [gate] at h
  | a :: as, s, hI, hv, hh, e, h, hk => by
    simp only [gate, List.mem_cons] at h
    rcases h with rfl | h
    · have hk' : a.kind = .spend v := hk
      show judge c s a = false
      simp [judge, hk', okK, hv, hh]
    · have hh' : (adv c s a).holder iss = false := by
        cases hx : (adv c s a).holder iss with
        | false => rfl
        | true => rw [adv_holder c s a iss hx] at hh; cases hh
      exact dead_issuer_voucher_never_spends c v iss to as _ (kept_adv c s a hI)
        (voucher_stays c s a hI v _ hv) hh' e h hk

#print axioms gate_state
#print axioms gate_is_reading
#print axioms sealed
#print axioms replay_gate
#print axioms judging_again_under_new_code_differs
#print axioms a_filter_is_not_a_refold
#print axioms seen_mono
#print axioms ratchet
#print axioms basedOn_is_inert
#print axioms backdating_works_when_the_claim_judges
#print axioms content_names_block_only_retries
#print axioms content_names_never_rival
#print axioms chosen_names_rival
#print axioms enough_can_end
#print axioms fewer_cannot_end
#print axioms three_holders_two_end_the_third
#print axioms two_of_five_take_the_layer
#print axioms snap_back
#print axioms ending_a_holder_reopens_what_she_voiced
#print axioms a_dead_voice_is_not_counted
#print axioms voucher_spent_at_most_once
#print axioms dead_issuer_voucher_never_spends

end Core
