/-! Ground: one relation, "stands on". A sketch on a small model, not about the store.
    Core Lean only. Every act names the standing it acts under and what it drew on. -/

namespace Ground

local notation "Id" => Nat
local notation "Party" => Nat

inductive Kind where
  | root (scope : Nat)                                   -- a person's own standing: chains start here
  | lend (to : Party) (scope : Nat)                      -- a standing for `to`, resting on `under`
  | stop (target : Id)                                   -- ends a standing
  | read (target : Id)                                   -- a party is shown a statement
  | say  (srcs : List Id) (level : Nat) (vouch : Bool)   -- a statement drawn from `srcs`

structure Act where
  id    : Id
  who   : Party
  under : Option Id
  kind  : Kind

def holder (a : Act) : Party :=
  match a.kind with
  | .lend to _ => to
  | _ => a.who

def scope (a : Act) : Nat :=
  match a.kind with
  | .root s => s
  | .lend _ s => s
  | _ => 0

/-- how secret a statement is: higher is seen by fewer -/
def level (a : Act) : Nat :=
  match a.kind with
  | .say _ l _ => l
  | _ => 0

def IsRoot (a : Act) : Prop := ∃ s, a.kind = .root s
def IsLend (a : Act) : Prop := ∃ to s, a.kind = .lend to s

/-- `y` stands directly on `x` -/
def Parent (R : List Act) (x y : Id) : Prop :=
  ∃ b, b ∈ R ∧ b.id = y ∧ IsLend b ∧ b.under = some x

/-- `y` stands on `x`, through any number of links -/
inductive Anc (R : List Act) (x : Id) : Id → Prop where
  | one  {y}   : Parent R x y → Anc R x y
  | step {y z} : Anc R x y → Parent R y z → Anc R x z

def Stopped (R : List Act) (i : Id) : Prop := ∃ e, e ∈ R ∧ e.kind = .stop i

/-- a standing stands when it was not ended and what it rests on stands -/
inductive Stands (R : List Act) : Id → Prop where
  | root {i} (a : Act) : a ∈ R → a.id = i → IsRoot a → ¬ Stopped R i → Stands R i
  | lend {i u} (a : Act) : a ∈ R → a.id = i → IsLend a → a.under = some u →
      Stands R u → ¬ Stopped R i → Stands R i

section defs
variable (person owner : Party → Prop) (clear : Party → Nat)

/-- the act names a standing that stands and that is the actor's own -/
def Under (R : List Act) (a : Act) (u : Id) (pa : Act) : Prop :=
  a.under = some u ∧ pa ∈ R ∧ pa.id = u ∧ Stands R u ∧ holder pa = a.who

/-- the whole check. It reads the standing the act names, the sources it names, what has
    been ended, and, for a party that is not a person, what that party was shown before. -/
def OkKind (R : List Act) (a : Act) : Kind → Prop
  | .root _ => a.under = none ∧ owner a.who
  | .lend _ s => ∃ u pa, Under R a u pa ∧ s ≤ scope pa
  | .stop t => ∃ u pa, Under R a u pa ∧ (t = u ∨ Anc R u t)
  | .read t => ∃ u pa, Under R a u pa ∧ ∃ b, b ∈ R ∧ b.id = t ∧ level b ≤ clear a.who
  | .say srcs l v => ∃ u pa, Under R a u pa ∧
      (∀ s, s ∈ srcs → ∃ b, b ∈ R ∧ b.id = s ∧ level b ≤ clear a.who ∧ (v = false → level b ≤ l)) ∧
      (v = true → person a.who) ∧
      (¬ person a.who → ∀ r, r ∈ R → r.who = a.who → ∀ t, r.kind = .read t →
          ∀ b, b ∈ R → b.id = t → level b ≤ l)

def Ok (R : List Act) (a : Act) : Prop :=
  (∀ b, b ∈ R → b.id < a.id) ∧ OkKind person owner clear R a a.kind

/-- a record in which every act passed the check against what came before it -/
inductive WG : List Act → Prop where
  | nil : WG []
  | cons {R a} : WG R → Ok person owner clear R a → WG (a :: R)
end defs

variable {person owner : Party → Prop} {clear : Party → Nat} {R : List Act}

theorem WG.mem (h : WG person owner clear R) : ∀ a, a ∈ R →
    ∃ pre, WG person owner clear pre ∧ Ok person owner clear pre a ∧
      (∀ x, x ∈ pre → x ∈ R) ∧ (∀ x, x ∈ R → x.id < a.id → x ∈ pre) := by
  induction h with
  | nil => intro a ha; cases ha
  | cons hR hok ih =>
    rename_i R c
    intro a ha
    rcases List.mem_cons.mp ha with heq | ha'
    · subst heq
      refine ⟨R, hR, hok, fun x hx => List.mem_cons_of_mem _ hx, ?_⟩
      intro x hx hlt
      rcases List.mem_cons.mp hx with hxe | hx'
      · subst hxe; exact absurd hlt (Nat.lt_irrefl _)
      · exact hx'
    · obtain ⟨pre, hpre, hokp, hsub, hall⟩ := ih a ha'
      refine ⟨pre, hpre, hokp, fun x hx => List.mem_cons_of_mem _ (hsub x hx), ?_⟩
      intro x hx hlt
      rcases List.mem_cons.mp hx with hxe | hx'
      · subst hxe
        have := hok.1 a ha'
        exact absurd (Nat.lt_trans hlt this) (Nat.lt_irrefl _)
      · exact hall x hx' hlt

theorem WG.uniq (h : WG person owner clear R) :
    ∀ a b, a ∈ R → b ∈ R → a.id = b.id → a = b := by
  induction h with
  | nil => intro a b ha; cases ha
  | cons hR hok ih =>
    rename_i R c
    intro a b ha hb hid
    rcases List.mem_cons.mp ha with hae | ha' <;> rcases List.mem_cons.mp hb with hbe | hb'
    · rw [hae, hbe]
    · subst hae; have := hok.1 b hb'; omega
    · subst hbe; have := hok.1 a ha'; omega
    · exact ih a b ha' hb' hid

theorem Ok.cases {a : Act} (hok : Ok person owner clear R a) :
    (IsRoot a ∧ owner a.who) ∨ ∃ u pa, Under R a u pa := by
  have h2 := hok.2
  cases hk : a.kind with
  | root s => rw [hk] at h2; exact Or.inl ⟨⟨s, hk⟩, h2.2⟩
  | lend to s => rw [hk] at h2; obtain ⟨u, pa, hu, _⟩ := h2; exact Or.inr ⟨u, pa, hu⟩
  | stop t => rw [hk] at h2; obtain ⟨u, pa, hu, _⟩ := h2; exact Or.inr ⟨u, pa, hu⟩
  | read t => rw [hk] at h2; obtain ⟨u, pa, hu, _⟩ := h2; exact Or.inr ⟨u, pa, hu⟩
  | say srcs l v => rw [hk] at h2; obtain ⟨u, pa, hu, _⟩ := h2; exact Or.inr ⟨u, pa, hu⟩

/-- what a lent standing rests on was on the record before it, and is no narrower -/
theorem parent_spec (h : WG person owner clear R) {x y : Id} (hp : Parent R x y) :
    ∃ px py, px ∈ R ∧ px.id = x ∧ py ∈ R ∧ py.id = y ∧ x < y ∧ scope py ≤ scope px := by
  obtain ⟨b, hb, hid, ⟨to, s, hk⟩, hu⟩ := hp
  obtain ⟨pre, _, hok, hsub, _⟩ := h.mem b hb
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨u, pa, ⟨hu', hpa, hpid, _, _⟩, hle⟩ := h2
  have hux : u = x := by rw [hu] at hu'; exact (Option.some.inj hu').symm
  have hlt := hok.1 pa hpa
  have hsc : scope b = s := by simp [scope, hk]
  refine ⟨pa, b, hsub pa hpa, by rw [hpid, hux], hb, hid, by omega, by rw [hsc]; exact hle⟩

theorem Parent.mono {R R' : List Act} (hs : ∀ x, x ∈ R → x ∈ R') {x y : Id} :
    Parent R x y → Parent R' x y
  | ⟨b, hb, h⟩ => ⟨b, hs b hb, h⟩

theorem Anc.mono {R R' : List Act} (hs : ∀ x, x ∈ R → x ∈ R') {x y : Id}
    (h : Anc R x y) : Anc R' x y := by
  induction h with
  | one hp => exact .one (hp.mono hs)
  | step _ hp ih => exact .step ih (hp.mono hs)

/-- "stands on" never loops: what a thing rests on is older than it -/
theorem anc_lt (h : WG person owner clear R) {x y : Id} (ha : Anc R x y) : x < y := by
  induction ha with
  | one hp => obtain ⟨_, _, _, _, _, _, hlt, _⟩ := parent_spec h hp; exact hlt
  | step _ hp ih =>
    obtain ⟨_, _, _, _, _, _, hlt, _⟩ := parent_spec h hp
    exact Nat.lt_trans ih hlt

/-- S29, S32, S48: down a chain, a standing only narrows -/
theorem narrow (h : WG person owner clear R) {x y : Id} (ha : Anc R x y) :
    ∀ ax ay, ax ∈ R → ax.id = x → ay ∈ R → ay.id = y → scope ay ≤ scope ax := by
  induction ha with
  | one hp =>
    intro ax ay hax hxid hay hyid
    obtain ⟨px, py, hpx, hpxid, hpy, hpyid, _, hle⟩ := parent_spec h hp
    have e1 : px = ax := h.uniq px ax hpx hax (by rw [hpxid, hxid])
    have e2 : py = ay := h.uniq py ay hpy hay (by rw [hpyid, hyid])
    rw [← e1, ← e2]; exact hle
  | step _ hp ih =>
    intro ax az hax hxid haz hzid
    obtain ⟨py, pz, hpy, hpyid, hpz, hpzid, _, hle⟩ := parent_spec h hp
    have e2 : pz = az := h.uniq pz az hpz haz (by rw [hpzid, hzid])
    have := ih ax py hax hxid hpy hpyid
    rw [← e2]; exact Nat.le_trans hle this

/-- A5: an act that ends a standing never ends anything above the standing it acted under -/
theorem no_cut_above {a : Act} (h : WG person owner clear (a :: R)) {t u : Id}
    (hk : a.kind = .stop t) (hu : a.under = some u) : ¬ Anc (a :: R) t u := by
  intro hanc
  have h1 := anc_lt h hanc
  cases h with
  | cons hR hok =>
    have hwg : WG person owner clear (a :: R) := .cons hR hok
    have h2 := hok.2
    rw [hk] at h2
    obtain ⟨u', pa, ⟨hu', _⟩, hor⟩ := h2
    have hu'' : u' = u := by rw [hu] at hu'; exact (Option.some.inj hu').symm
    rcases hor with heq | hd
    · omega
    · have h3 := anc_lt hwg (hd.mono (fun x hx => List.mem_cons_of_mem _ hx))
      omega

theorem stands_not_stopped {i : Id} (h : Stands R i) : ¬ Stopped R i := by
  cases h with
  | root _ _ _ _ hn => exact hn
  | lend _ _ _ _ _ _ hn => exact hn

theorem stands_parent (h : WG person owner clear R) {x y : Id}
    (hs : Stands R y) (hp : Parent R x y) : Stands R x := by
  obtain ⟨b, hb, hid, hl, hu⟩ := hp
  cases hs with
  | root a ha haid hr _ =>
    have e : a = b := h.uniq a b ha hb (by rw [haid, hid])
    subst e
    obtain ⟨s, hs⟩ := hr
    obtain ⟨to, s', hl'⟩ := hl
    rw [hs] at hl'; cases hl'
  | lend a ha haid _ hau hsu _ =>
    have e : a = b := h.uniq a b ha hb (by rw [haid, hid])
    subst e
    rw [hu] at hau
    cases hau
    exact hsu

/-- B7, S59: when a standing is ended, everything that stood on it no longer stands -/
theorem fall (h : WG person owner clear R) {x y : Id}
    (hx : Stopped R x) (ha : Anc R x y) : ¬ Stands R y := by
  induction ha with
  | one hp => intro hs; exact stands_not_stopped (stands_parent h hs hp) hx
  | step _ hp ih => intro hs; exact ih (stands_parent h hs hp)

/-- S30: a standing that stands rests, link by link, on an owner's own standing -/
theorem rooted (h : WG person owner clear R) {i : Id} (hs : Stands R i) :
    ∃ r, r ∈ R ∧ IsRoot r ∧ owner r.who ∧ (r.id = i ∨ Anc R r.id i) := by
  induction hs with
  | root a ha haid hr _ =>
    obtain ⟨pre, _, hok, _, _⟩ := h.mem a ha
    rcases hok.cases with ⟨_, hown⟩ | ⟨u, pa, hu, _⟩
    · exact ⟨a, ha, hr, hown, Or.inl haid⟩
    · obtain ⟨s, hk⟩ := hr
      have h2 := hok.2
      rw [hk] at h2
      rw [h2.1] at hu; cases hu
  | lend a ha haid hl hau _ _ ih =>
    obtain ⟨r, hr, hroot, hown, hor⟩ := ih
    have hp : Parent R _ _ := ⟨a, ha, haid, hl, hau⟩
    refine ⟨r, hr, hroot, hown, Or.inr ?_⟩
    rcases hor with heq | hanc
    · rw [heq]; exact .one hp
    · exact .step hanc hp

/-- S31: nothing is on the record by itself. Each act is an owner's own standing, or was
    done under a standing that stood at that moment and rests on an owner's. -/
theorem nothing_floats (h : WG person owner clear R) {a : Act} (ha : a ∈ R) :
    (IsRoot a ∧ owner a.who) ∨
    ∃ u r, a.under = some u ∧ r ∈ R ∧ IsRoot r ∧ owner r.who ∧ (r.id = u ∨ Anc R r.id u) := by
  obtain ⟨pre, hpre, hok, hsub, _⟩ := h.mem a ha
  rcases hok.cases with hroot | ⟨u, pa, hu, _, _, hst, _⟩
  · exact Or.inl hroot
  · obtain ⟨r, hr, hroot, hown, hor⟩ := rooted hpre hst
    exact Or.inr ⟨u, r, hu, hsub r hr, hroot, hown, hor.imp id (Anc.mono hsub)⟩

/-- S34, first half: a statement nobody vouched for is shown no wider than anything
    it was drawn from. So whoever may see it may see all of what it stands on. -/
theorem whole (h : WG person owner clear R) {a : Act} {srcs : List Id} {l : Nat}
    (ha : a ∈ R) (hk : a.kind = .say srcs l false) :
    ∀ s, s ∈ srcs → ∃ b, b ∈ R ∧ b.id = s ∧ level b ≤ l := by
  obtain ⟨pre, _, hok, hsub, _⟩ := h.mem a ha
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨u, pa, _, hsrc, _, _⟩ := h2
  intro s hs
  obtain ⟨b, hb, hid, _, hl⟩ := hsrc s hs
  exact ⟨b, hsub b hb, hid, hl rfl⟩

/-- S34, second half: what a party that is not a person says after it was shown something
    is seen no wider than what it was shown. -/
theorem taint (h : WG person owner clear R) {a r b : Act} {srcs : List Id} {l t : Nat} {v : Bool}
    (ha : a ∈ R) (hr : r ∈ R) (hb : b ∈ R)
    (hk : a.kind = .say srcs l v) (hauto : ¬ person a.who)
    (hwho : r.who = a.who) (hrk : r.kind = .read t) (hbid : b.id = t) (hlt : r.id < a.id) :
    level b ≤ l := by
  obtain ⟨pre, _, hok, _, hall⟩ := h.mem a ha
  have hrpre : r ∈ pre := hall r hr hlt
  obtain ⟨prer, _, hokr, hsubr, _⟩ := h.mem r hr
  have h3 := hokr.2
  rw [hrk] at h3
  obtain ⟨_, _, _, b', hb', hb'id, _⟩ := h3
  have hbb : b' = b := h.uniq b' b (hsubr b' hb') hb (by rw [hb'id, hbid])
  have hblt : b'.id < r.id := hokr.1 b' hb'
  rw [hbb] at hblt
  have hbpre : b ∈ pre := hall b hb (Nat.lt_trans hblt hlt)
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨_, _, _, _, _, htaint⟩ := h2
  exact htaint hauto r hrpre hwho t hrk b hbpre hbid

/-! Deciding together: counting owners. -/

theorem countP_disjoint (O : List Party) (A B : Party → Bool)
    (hd : ∀ o, ¬ (A o = true ∧ B o = true)) : O.countP A + O.countP B ≤ O.length := by
  induction O with
  | nil => simp
  | cons o O ih =>
    rw [List.countP_cons, List.countP_cons, List.length_cons]
    have h1 := hd o
    cases hA : A o <;> cases hB : B o
    · simp <;> omega
    · simp <;> omega
    · simp <;> omega
    · exact absurd ⟨hA, hB⟩ h1

/-- When the number is more than half, two groups with no owner in common cannot both
    reach it. For a lane of any size. -/
theorem no_coup (O : List Party) (A B : Party → Bool) (k : Nat)
    (hd : ∀ o, ¬ (A o = true ∧ B o = true)) (hk : O.length < 2 * k)
    (hA : k ≤ O.countP A) (hB : k ≤ O.countP B) : False := by
  have := countP_disjoint O A B hd
  omega

/-- "Any two" stops being safe at five owners: two pairs with no one in common. -/
theorem any_two_fails_at_five :
    ∃ A B : Party → Bool, (∀ o, ¬ (A o = true ∧ B o = true)) ∧
      2 ≤ [1, 2, 3, 4, 5].countP A ∧ 2 ≤ [1, 2, 3, 4, 5].countP B :=
  ⟨fun o => o == 1 || o == 2, fun o => o == 3 || o == 4,
   by intro o; simp; omega, by decide, by decide⟩

/-! A small history, so that none of the above is empty talk.
    Person 1 owns. She lends to agent 2. Agent 2 lends on, narrower, to agent 3.
    Then she ends what she lent to agent 2. -/

deriving instance DecidableEq for Kind
deriving instance DecidableEq for Act

def a1 : Act := ⟨1, 1, none, .root 10⟩
def a2 : Act := ⟨2, 1, some 1, .lend 2 5⟩
def a3 : Act := ⟨3, 2, some 2, .lend 3 3⟩
def a4 : Act := ⟨4, 1, some 1, .stop 2⟩
def pe : Nat → Prop := fun p => p = 1
def ow : Nat → Prop := fun p => p = 1
def cl : Nat → Nat := fun _ => 5

theorem notStopped_of (R : List Act) (i : Nat) (h : ∀ e, e ∈ R → e.kind ≠ .stop i) :
    ¬ Stopped R i := fun ⟨e, he, hk⟩ => h e he hk

theorem s1_in (R : List Act) (h1 : a1 ∈ R) (hn : ¬ Stopped R 1) : Stands R 1 :=
  .root a1 h1 rfl ⟨10, rfl⟩ hn

theorem s2_in (R : List Act) (h1 : a1 ∈ R) (h2 : a2 ∈ R)
    (hn1 : ¬ Stopped R 1) (hn2 : ¬ Stopped R 2) : Stands R 2 :=
  .lend a2 h2 rfl ⟨2, 5, rfl⟩ rfl (s1_in R h1 hn1) hn2

theorem wg1 : WG pe ow cl [a1] :=
  .cons .nil ⟨by decide, show a1.under = none ∧ ow a1.who from ⟨rfl, rfl⟩⟩

theorem wg2 : WG pe ow cl [a2, a1] :=
  .cons wg1 ⟨by decide,
    show ∃ u pa, Under [a1] a2 u pa ∧ 5 ≤ scope pa from
      ⟨1, a1, ⟨rfl, by decide, rfl, s1_in _ (by decide) (notStopped_of _ _ (by decide)), rfl⟩,
        by decide⟩⟩

theorem wg3 : WG pe ow cl [a3, a2, a1] :=
  .cons wg2 ⟨by decide,
    show ∃ u pa, Under [a2, a1] a3 u pa ∧ 3 ≤ scope pa from
      ⟨2, a2, ⟨rfl, by decide, rfl,
          s2_in _ (by decide) (by decide) (notStopped_of _ _ (by decide))
            (notStopped_of _ _ (by decide)), rfl⟩,
        by decide⟩⟩

theorem anc23 (R : List Act) (h : a3 ∈ R) : Anc R 2 3 :=
  .one ⟨a3, h, rfl, ⟨3, 3, rfl⟩, rfl⟩

theorem anc12 (R : List Act) (h : a2 ∈ R) : Anc R 1 2 :=
  .one ⟨a2, h, rfl, ⟨2, 5, rfl⟩, rfl⟩

theorem wg4 : WG pe ow cl [a4, a3, a2, a1] :=
  .cons wg3 ⟨by decide,
    show ∃ u pa, Under [a3, a2, a1] a4 u pa ∧ (2 = u ∨ Anc [a3, a2, a1] u 2) from
      ⟨1, a1, ⟨rfl, by decide, rfl, s1_in _ (by decide) (notStopped_of _ _ (by decide)), rfl⟩,
        Or.inr (anc12 _ (by decide))⟩⟩

/-- the history is on the record, and what agent 3 held fell with what it stood on -/
theorem agent3_fell : ¬ Stands [a4, a3, a2, a1] 3 :=
  fall wg4 ⟨a4, by decide, rfl⟩ (anc23 _ (by decide))

/-- the owner's own standing still stands -/
theorem owner_stands : Stands [a4, a3, a2, a1] 1 :=
  s1_in _ (by decide) (notStopped_of _ _ (by decide))

/-- refused: agent 2 tries to end the standing its own was lent from -/
theorem agent_cannot_end_lender :
    ¬ Ok pe ow cl [a3, a2, a1] ⟨4, 2, some 2, .stop 1⟩ := by
  intro hok
  exact no_cut_above (R := [a3, a2, a1]) (.cons wg3 hok) rfl rfl
    ((anc12 _ (by decide)).mono (fun x hx => List.mem_cons_of_mem _ hx))

/-- refused: agent 2 tries to lend wider than it holds -/
theorem agent_cannot_widen :
    ¬ Ok pe ow cl [a2, a1] ⟨3, 2, some 2, .lend 3 7⟩ := by
  rintro ⟨_, u, pa, ⟨hu, hpa, hpid, _, _⟩, hle⟩
  have hu2 : u = 2 := (Option.some.inj hu).symm
  subst hu2
  rcases List.mem_cons.mp hpa with rfl | hpa'
  · exact absurd hle (by decide)
  · rcases List.mem_cons.mp hpa' with rfl | hpa''
    · exact absurd hpid (by decide)
    · cases hpa''

#print axioms narrow
#print axioms no_cut_above
#print axioms fall
#print axioms nothing_floats
#print axioms whole
#print axioms taint
#print axioms no_coup
#print axioms agent3_fell
#print axioms agent_cannot_end_lender
#print axioms agent_cannot_widen

end Ground
