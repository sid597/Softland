/-! Road.lean: asks, passing down, and the three replies, as acts resting on acts.
    Scratch, core Lean only. A sketch on a small model: not M1, not the store.

    One line holds two sorts of act: the acts of standing of Ground.lean (root, lend, stop,
    read, say) and the acts of the road (ask, ask passed down, reply). Standing is Ground's
    `Stands`: it goes down only. Sight is Check's `square`. "Answered" is a reading of what
    stands now; nothing about an ask is stored.

    The asks-and-replies sentences, and what is proved here for every line of this model:
      S14, S15   `can_always_ask`: anyone, alone, with no standing
      S16, S18   `can_always_reply`, `can_reply_there`, `can_reply_needsCode`: the kind of a
                 reply is its sender's claim; the check reads what it names, not its truth
      S17        the shape `Rk`: "there" carries a name, never rows; `live_when_heard`
      S19        `can_pass_down`, `can_reply_needsCode` (the part inside the line only:
                 nothing here says the request reaches a repo)
      S20        down: `can_pass_down`, `down_spec`; up: `reply_comes_back_up`
      S21        the record only: `never_lost`, and `Open` as a reading
      S22        `can_always_reply` asks only for a standing that stands and is the
                 replier's: a person's, or what was lent to an agent (section 9)
      S51        `never_lost`, `reply_names_its_ask`
      S52        `can_always_reply`; the condition is needed: `no_reply_without_standing`
      S53        `down_spec`, `chain_lt`, `chain_irrefl`, `passing_down_ends`, `passed_nodup`
      S54        `asking_gives_no_standing`, `no_standing_from_the_road`, `strip_passes`
      S55        `pointing_never_widens`, `pointing_shows_nothing_hidden`,
                 `pointing_rows_are_seen`; why "not copy": `copying_can_widen`
      S56        `reply_reaches_asker`
      snap-back  `reply_falls`, `fact_falls`, `pointing_reply_falls_with_its_fact`,
                 `snap_back`; on a history: `ask_was_answered`, `ask_reopened`

    Sections `Ground` and `Check` below are copied word for word from Ground.lean
    (lines 6 to 406) and Check.lean (part C, lines 91 to 248), as Core.lean copies. -/

namespace Road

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

end Ground

namespace Check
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

end Check

/-! ## 1. The road: asks, passing down, and the three replies -/

/-- the three kinds of reply (S16, S17, S18). A kind is its sender's claim: the check
    below reads what the reply names, never whether the claim is true. -/
inductive Rk where
  | there (thing : Nat)       -- "it is there": NAMES a statement on the record (a pointer, no rows)
  | makeHere                  -- "it can be built inside"
  | needsCode (req : Nat)     -- "it needs code": names the ask that was passed down for it
  deriving DecidableEq

inductive RKind where
  | ask (layer : Nat) (above : Option Nat)     -- an ask put to `layer`; `above`: the ask it passes down
  | reply (ask : Nat) (k : Rk) (under : Nat)   -- a reply to `ask`, given under the standing `under`
  deriving DecidableEq

/-- an act of the road. It rests on acts: an ask on the ask above it, a reply on its ask,
    on the standing it is given under, and on what it points to. -/
structure RAct where
  id : Nat
  who : Nat
  kind : RKind
  deriving DecidableEq

def IsAsk (a : RAct) : Prop := ∃ l ab, a.kind = .ask l ab

/-- the layers an ask has passed, its own first. A reading of the record (newest first). -/
def passed : List RAct → Nat → List Nat
  | [], _ => []
  | b :: Rd, i =>
    if b.id = i then
      match b.kind with
      | .ask l (some p) => l :: passed Rd p
      | .ask l none => [l]
      | .reply _ _ _ => []
    else passed Rd i

/-- a statement is backed while the standing it was made under stands -/
def Backed (R : List Ground.Act) (t : Nat) : Prop :=
  ∃ s us, s ∈ R ∧ s.id = t ∧ s.under = some us ∧ Ground.Stands R us

/-- what each kind of reply must name -/
def OkRk (R : List Ground.Act) (Rd : List RAct) (i : Nat) : Rk → Prop
  | .there t => Backed R t
  | .makeHere => True
  | .needsCode q => ∃ b, b ∈ Rd ∧ b.id = q ∧ ∃ l, b.kind = .ask l (some i)

/-- the check of a road act. An ask needs NO standing. An ask passed down names an ask
    on the record and a layer that ask has not passed. A reply names an ask on the record
    and a standing that stands and is the replier's own. -/
def OkRK (R : List Ground.Act) (Rd : List RAct) (a : RAct) : RKind → Prop
  | .ask _ none => True
  | .ask l (some p) => (∃ b, b ∈ Rd ∧ b.id = p ∧ IsAsk b) ∧ l ∉ passed Rd p
  | .reply i k u =>
      (∃ b, b ∈ Rd ∧ b.id = i ∧ IsAsk b) ∧
      (∃ pa, pa ∈ R ∧ pa.id = u ∧ Ground.Stands R u ∧ Ground.holder pa = a.who) ∧
      OkRk R Rd i k

def OkR (R : List Ground.Act) (Rd : List RAct) (a : RAct) : Prop :=
  (∀ b, b ∈ Rd → b.id < a.id) ∧ OkRK R Rd a a.kind

/-- one line holds both sorts of act -/
inductive Ev where
  | g (a : Ground.Act)
  | r (a : RAct)

/-- the acts of standing on a line. A reading. -/
def ground : List Ev → List Ground.Act
  | [] => []
  | .g a :: E => a :: ground E
  | .r _ :: E => ground E

/-- the acts of the road on a line. A reading. -/
def road : List Ev → List RAct
  | [] => []
  | .g _ :: E => road E
  | .r a :: E => a :: road E

section line
variable (person owner : Nat → Prop) (clear : Nat → Nat)

/-- a line on which every act, of either sort, passed its check against what came before -/
inductive WL : List Ev → Prop where
  | nil : WL []
  | g {E a} : WL E → Ground.Ok person owner clear (ground E) a → WL (.g a :: E)
  | r {E a} : WL E → OkR (ground E) (road E) a → WL (.r a :: E)
end line

variable {person owner : Nat → Prop} {clear : Nat → Nat} {E : List Ev}

/-- the standing part of a line is a record of Ground.lean: all of Ground's theorems hold of it -/
theorem WL.toWG (h : WL person owner clear E) : Ground.WG person owner clear (ground E) := by
  induction h with
  | nil => exact .nil
  | g _ hok ih => exact .cons ih hok
  | r _ _ ih => exact ih

/-- every road act on a line passed its check against an earlier part of the same line -/
theorem WL.rmem (h : WL person owner clear E) : ∀ a, a ∈ road E →
    ∃ E0, WL person owner clear E0 ∧ OkR (ground E0) (road E0) a ∧
      (∀ x, x ∈ road E0 → x ∈ road E) ∧ (∀ x, x ∈ ground E0 → x ∈ ground E) := by
  induction h with
  | nil => intro a ha; cases ha
  | g hE hok ih =>
    rename_i E c
    intro a ha
    have ha' : a ∈ road E := ha
    obtain ⟨E0, h0, hok0, hs1, hs2⟩ := ih a ha'
    refine ⟨E0, h0, hok0, hs1, ?_⟩
    intro x hx
    show x ∈ c :: ground E
    exact List.mem_cons_of_mem _ (hs2 x hx)
  | r hE hok ih =>
    rename_i E c
    intro a ha
    have ha2 : a ∈ c :: road E := ha
    rcases List.mem_cons.mp ha2 with heq | ha'
    · subst heq
      refine ⟨E, hE, hok, ?_, fun x hx => hx⟩
      intro x hx
      show x ∈ a :: road E
      exact List.mem_cons_of_mem _ hx
    · obtain ⟨E0, h0, hok0, hs1, hs2⟩ := ih a ha'
      refine ⟨E0, h0, hok0, ?_, hs2⟩
      intro x hx
      show x ∈ c :: road E
      exact List.mem_cons_of_mem _ (hs1 x hx)

/-! ## 2. S51: an ask is never lost, and each reply names its ask -/

/-- S51, first half (and S21's record): a line only grows. An ask once taken is on every
    later line, whatever is added, by anyone. -/
theorem never_lost (later E : List Ev) (a : RAct) (h : a ∈ road E) : a ∈ road (later ++ E) := by
  induction later with
  | nil => exact h
  | cons e later ih =>
    cases e with
    | g b => show a ∈ road (later ++ E); exact ih
    | r b => show a ∈ b :: road (later ++ E); exact List.mem_cons_of_mem _ ih

/-- S51, second half: every reply on a line names an ask that was on the line before it -/
theorem reply_names_its_ask (h : WL person owner clear E) {r : RAct} {i u : Nat} {k : Rk}
    (hr : r ∈ road E) (hk : r.kind = .reply i k u) :
    ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b ∧ b.id < r.id := by
  obtain ⟨E0, _, hok, hs, _⟩ := h.rmem r hr
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨⟨b, hb, hid, hask⟩, _⟩ := h2
  exact ⟨b, hs b hb, hid, hask, hok.1 b hb⟩

/-! ## 3. S53: passing down names the one above, never loops, never returns to a layer -/

/-- `c` was passed down from `p` -/
def Down (Rd : List RAct) (p c : Nat) : Prop :=
  ∃ b, b ∈ Rd ∧ b.id = c ∧ ∃ l, b.kind = .ask l (some p)

/-- `y` was passed down from `x`, through any number of layers -/
inductive Chain (Rd : List RAct) (x : Nat) : Nat → Prop where
  | one {y} : Down Rd x y → Chain Rd x y
  | step {y z} : Chain Rd x y → Down Rd y z → Chain Rd x z

/-- S53, first part: an ask passed down names an ask that is on the line and older -/
theorem down_spec (h : WL person owner clear E) {p c : Nat} (hd : Down (road E) p c) :
    (∃ b, b ∈ road E ∧ b.id = p ∧ IsAsk b) ∧ p < c := by
  obtain ⟨b, hb, hid, l, hk⟩ := hd
  obtain ⟨E0, _, hok, hs, _⟩ := h.rmem b hb
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨⟨a, ha, haid, hask⟩, _⟩ := h2
  have hlt := hok.1 a ha
  exact ⟨⟨a, hs a ha, haid, hask⟩, by omega⟩

/-- passing down never loops: whatever an ask was passed down from is older than it -/
theorem chain_lt (h : WL person owner clear E) {x y : Nat} (hc : Chain (road E) x y) : x < y := by
  induction hc with
  | one hd => exact (down_spec h hd).2
  | step _ hd ih => exact Nat.lt_trans ih (down_spec h hd).2

theorem chain_irrefl (h : WL person owner clear E) (x : Nat) : ¬ Chain (road E) x x :=
  fun hc => Nat.lt_irrefl _ (chain_lt h hc)

/-- passing down ends: there is no endless way up from an ask -/
theorem passing_down_ends (h : WL person owner clear E) :
    WellFounded (fun x y => Down (road E) x y) :=
  Subrelation.wf (r := fun x y : Nat => x < y) (fun hd => (down_spec h hd).2) Nat.lt_wfRel.wf

/-- the layers an ask has passed are no more than the acts of the road -/
theorem passed_length_le : ∀ (Rd : List RAct) (i : Nat), (passed Rd i).length ≤ Rd.length
  | [], _ => Nat.le_refl _
  | ⟨bid, bwho, bkind⟩ :: Rd, i => by
    cases bkind with
    | reply j k u =>
      simp only [passed]
      split
      · simp
      · exact Nat.le_succ_of_le (passed_length_le Rd i)
    | ask l ab =>
      cases ab with
      | none =>
        simp only [passed]
        split
        · simp
        · exact Nat.le_succ_of_le (passed_length_le Rd i)
      | some p =>
        simp only [passed]
        split
        · exact Nat.succ_le_succ (passed_length_le Rd p)
        · exact Nat.le_succ_of_le (passed_length_le Rd i)

/-- S53, second part: an ask never comes back to a layer it passed. The layers along the
    way up from any ask are all different. -/
theorem passed_nodup (h : WL person owner clear E) : ∀ i, (passed (road E) i).Nodup := by
  induction h with
  | nil => intro i; exact List.nodup_nil
  | g _ _ ih => exact ih
  | r hE hok ih =>
    rename_i E a
    intro i
    obtain ⟨aid, awho, akind⟩ := a
    cases akind with
    | reply j k u =>
      show (passed (⟨aid, awho, .reply j k u⟩ :: road E) i).Nodup
      simp only [passed]
      split
      · exact List.nodup_nil
      · exact ih i
    | ask l ab =>
      cases ab with
      | none =>
        show (passed (⟨aid, awho, .ask l none⟩ :: road E) i).Nodup
        simp only [passed]
        split
        · simp
        · exact ih i
      | some p =>
        have h2 : (∃ b, b ∈ road E ∧ b.id = p ∧ IsAsk b) ∧ l ∉ passed (road E) p := hok.2
        show (passed (⟨aid, awho, .ask l (some p)⟩ :: road E) i).Nodup
        simp only [passed]
        split
        · exact List.nodup_cons.mpr ⟨h2.2, ih p⟩
        · exact ih i

/-! ## 4. S54: asking gives no standing -/

/-- a road act, heard, leaves every standing as it was -/
theorem asking_gives_no_standing (E : List Ev) (a : RAct) (i : Nat) :
    Ground.Stands (ground (.r a :: E)) i ↔ Ground.Stands (ground E) i := Iff.rfl

/-- and leaves the verdict on every later act of standing as it was -/
theorem road_changes_no_verdict (E : List Ev) (a : RAct) (b : Ground.Act) :
    Ground.Ok person owner clear (ground (.r a :: E)) b ↔
      Ground.Ok person owner clear (ground E) b := Iff.rfl

/-- a line with every ask and every reply taken out -/
def strip : List Ev → List Ev
  | [] => []
  | .g a :: E => .g a :: strip E
  | .r _ :: E => strip E

theorem ground_strip : ∀ E : List Ev, ground (strip E) = ground E
  | [] => rfl
  | .g a :: E => by
    show a :: ground (strip E) = a :: ground E
    rw [ground_strip E]
  | .r _ :: E => ground_strip E

theorem road_strip : ∀ E : List Ev, road (strip E) = []
  | [] => rfl
  | .g _ :: E => road_strip E
  | .r _ :: E => road_strip E

/-- S54, for whole histories: take every ask and every reply out of a line, and every
    standing is exactly as it was. No number of asks or replies adds up to a standing. -/
theorem no_standing_from_the_road (E : List Ev) (i : Nat) :
    Ground.Stands (ground E) i ↔ Ground.Stands (ground (strip E)) i := by
  rw [ground_strip]

/-- and what is left is still a line that passed: no act of standing ever leaned on an
    ask or a reply -/
theorem strip_passes (h : WL person owner clear E) : WL person owner clear (strip E) := by
  induction h with
  | nil => exact .nil
  | g _ hok ih => exact .g ih (by rw [ground_strip]; exact hok)
  | r _ _ ih => exact ih

/-! ## 5. S14, S15, S19, S20, S16, S18, S52: what can always be done -/

def freshId : List RAct → Nat
  | [] => 0
  | b :: Rd => max (b.id + 1) (freshId Rd)

theorem freshId_spec : ∀ (Rd : List RAct) (b : RAct), b ∈ Rd → b.id < freshId Rd
  | [], _, h => by cases h
  | c :: Rd, b, h => by
    have m1 := Nat.le_max_left (c.id + 1) (freshId Rd)
    have m2 := Nat.le_max_right (c.id + 1) (freshId Rd)
    show b.id < max (c.id + 1) (freshId Rd)
    rcases List.mem_cons.mp h with heq | h'
    · rw [heq]; exact m1
    · exact Nat.lt_of_lt_of_le (freshId_spec Rd b h') m2

/-- S14, S15: any party can always put an ask to any layer, alone, with no standing at all -/
theorem can_always_ask (E : List Ev) (p l : Nat) :
    ∃ a : RAct, a.who = p ∧ a.kind = .ask l none ∧ OkR (ground E) (road E) a :=
  ⟨⟨freshId (road E), p, .ask l none⟩, rfl, rfl, fun b hb => freshId_spec _ b hb, trivial⟩

/-- S19, S20 (down): an ask on the line can always be passed down to a layer it has not
    passed, by anyone, with no standing -/
theorem can_pass_down (E : List Ev) (p l i : Nat)
    (hb : ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b) (hl : l ∉ passed (road E) i) :
    ∃ a : RAct, a.who = p ∧ a.kind = .ask l (some i) ∧ OkR (ground E) (road E) a :=
  ⟨⟨freshId (road E), p, .ask l (some i)⟩, rfl, rfl, fun b hb' => freshId_spec _ b hb', hb, hl⟩

/-- S52, S16, S18, S22: every ask on the line can always be replied to, while someone
    answers: any party (a person, or an agent holding what was lent to it) whose standing
    stands. No test of the ask is made. -/
theorem can_always_reply (E : List Ev) (p i u : Nat)
    (hb : ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b)
    (hu : ∃ pa, pa ∈ ground E ∧ pa.id = u ∧ Ground.Stands (ground E) u ∧ Ground.holder pa = p) :
    ∃ a : RAct, a.who = p ∧ a.kind = .reply i .makeHere u ∧ OkR (ground E) (road E) a :=
  ⟨⟨freshId (road E), p, .reply i .makeHere u⟩, rfl, rfl,
    fun b hb' => freshId_spec _ b hb', hb, hu, trivial⟩

/-- the second kind: "it is there", whenever the thing pointed to is backed -/
theorem can_reply_there (E : List Ev) (p i u t : Nat)
    (hb : ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b)
    (hu : ∃ pa, pa ∈ ground E ∧ pa.id = u ∧ Ground.Stands (ground E) u ∧ Ground.holder pa = p)
    (ht : Backed (ground E) t) :
    ∃ a : RAct, a.who = p ∧ a.kind = .reply i (.there t) u ∧ OkR (ground E) (road E) a :=
  ⟨⟨freshId (road E), p, .reply i (.there t) u⟩, rfl, rfl,
    fun b hb' => freshId_spec _ b hb', hb, hu, ht⟩

/-- the third kind: "it needs code", whenever the ask was passed down (S19) -/
theorem can_reply_needsCode (E : List Ev) (p i u q : Nat)
    (hb : ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b)
    (hu : ∃ pa, pa ∈ ground E ∧ pa.id = u ∧ Ground.Stands (ground E) u ∧ Ground.holder pa = p)
    (hq : ∃ b, b ∈ road E ∧ b.id = q ∧ ∃ l, b.kind = .ask l (some i)) :
    ∃ a : RAct, a.who = p ∧ a.kind = .reply i (.needsCode q) u ∧ OkR (ground E) (road E) a :=
  ⟨⟨freshId (road E), p, .reply i (.needsCode q) u⟩, rfl, rfl,
    fun b hb' => freshId_spec _ b hb', hb, hu, hq⟩

/-- the condition "while someone answers" is needed (X65): under a standing that does not
    stand, no reply of any kind is heard -/
theorem no_reply_without_standing (E : List Ev) (a : RAct) {i u : Nat} {k : Rk}
    (hk : a.kind = .reply i k u) (hn : ¬ Ground.Stands (ground E) u) :
    ¬ OkR (ground E) (road E) a := by
  intro hok
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨_, ⟨_, _, _, hst, _⟩, _⟩ := h2
  exact hn hst

/-! ## 6. S56, S20 (up): a reply reaches the asker without a second ask -/

/-- what a party is shown of the road: every reply to an ask of hers, and to any ask that
    was passed down from hers. A reading of the line: nothing is sent. -/
def Shown (Rd : List RAct) (p : Nat) (r : RAct) : Prop :=
  r ∈ Rd ∧ ∃ i k u, r.kind = .reply i k u ∧
    ∃ b, b ∈ Rd ∧ IsAsk b ∧ b.who = p ∧ (b.id = i ∨ Chain Rd b.id i)

/-- S56: on every line a reply is on, it is shown to the one who put its ask. No further
    act is needed, by anyone. -/
theorem reply_reaches_asker (h : WL person owner clear E) {r : RAct} {i u : Nat} {k : Rk}
    (hr : r ∈ road E) (hk : r.kind = .reply i k u) :
    ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b ∧ Shown (road E) b.who r := by
  obtain ⟨b, hb, hid, hask, _⟩ := reply_names_its_ask h hr hk
  exact ⟨b, hb, hid, hask, hr, i, k, u, hk, b, hb, hask, rfl, Or.inl hid⟩

/-- S20 (up): and to everyone whose ask it was passed down from -/
theorem reply_comes_back_up {r b : RAct} {i u : Nat} {k : Rk}
    (hr : r ∈ road E) (hk : r.kind = .reply i k u)
    (hb : b ∈ road E) (hask : IsAsk b) (hc : Chain (road E) b.id i) : Shown (road E) b.who r :=
  ⟨hr, i, k, u, hk, b, hb, hask, rfl, Or.inr hc⟩

/-! ## 7. Snap-back: a reply stands only while what it cites stands -/

/-- a reply is live while the standing it was given under stands and, when it points to a
    thing, while that thing is backed. A reading: nothing is stored. -/
def Live (R : List Ground.Act) (r : RAct) (i : Nat) : Prop :=
  ∃ k u, r.kind = .reply i k u ∧ Ground.Stands R u ∧ (∀ t, k = .there t → Backed R t)

def Answered (E : List Ev) (i : Nat) : Prop := ∃ r, r ∈ road E ∧ Live (ground E) r i

def Open (E : List Ev) (i : Nat) : Prop :=
  (∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b) ∧ ¬ Answered E i

/-- a reply is live at the moment it is heard -/
theorem live_when_heard {a : RAct} {i u : Nat} {k : Rk}
    (hok : OkR (ground E) (road E) a) (hk : a.kind = .reply i k u) :
    Live (ground (.r a :: E)) a i := by
  have h2 := hok.2
  rw [hk] at h2
  obtain ⟨_, ⟨pa, _, _, hst, _⟩, hrk⟩ := h2
  refine ⟨k, u, hk, hst, ?_⟩
  intro t ht
  subst ht
  exact hrk

/-- when the standing a reply was given under is ended, or anything that standing stood
    on, the reply is no longer live -/
theorem reply_falls (h : WL person owner clear E) {r : RAct} {i u x : Nat} {k : Rk}
    (hk : r.kind = .reply i k u) (hx : Ground.Stopped (ground E) x)
    (hon : x = u ∨ Ground.Anc (ground E) x u) : ¬ Live (ground E) r i := by
  rintro ⟨k', u', hk', hs, _⟩
  rw [hk] at hk'
  cases hk'
  rcases hon with heq | ha
  · subst heq; exact Ground.stands_not_stopped hs hx
  · exact Ground.fall h.toWG hx ha hs

/-- when the standing a fact was stated under falls, the fact is no longer backed -/
theorem fact_falls {R : List Ground.Act} (h : Ground.WG person owner clear R)
    {s : Ground.Act} {t us x : Nat} (hs : s ∈ R) (hid : s.id = t) (hu : s.under = some us)
    (hx : Ground.Stopped R x) (hon : x = us ∨ Ground.Anc R x us) : ¬ Backed R t := by
  rintro ⟨s', us', hs', hid', hu', hst⟩
  have e : s' = s := h.uniq s' s hs' hs (by rw [hid', hid])
  rw [e, hu] at hu'
  cases hu'
  rcases hon with heq | ha
  · subst heq; exact Ground.stands_not_stopped hst hx
  · exact Ground.fall h hx ha hst

/-- so a reply that points to a fact is no longer live when that fact falls -/
theorem pointing_reply_falls_with_its_fact (h : WL person owner clear E) {r : RAct}
    {i t u x us : Nat} {s : Ground.Act} (hk : r.kind = .reply i (.there t) u)
    (hs : s ∈ ground E) (hid : s.id = t) (hu : s.under = some us)
    (hx : Ground.Stopped (ground E) x) (hon : x = us ∨ Ground.Anc (ground E) x us) :
    ¬ Live (ground E) r i := by
  rintro ⟨k', u', hk', _, hb⟩
  rw [hk] at hk'
  cases hk'
  exact fact_falls h.toWG hs hid hu hx hon (hb t rfl)

/-- SNAP-BACK. An ask whose every reply was given under a standing that has now fallen is
    open again. Nothing is updated: "answered" is read off what stands now. -/
theorem snap_back (h : WL person owner clear E) (i x : Nat)
    (hask : ∃ b, b ∈ road E ∧ b.id = i ∧ IsAsk b) (hx : Ground.Stopped (ground E) x)
    (hall : ∀ r, r ∈ road E → ∀ k u, r.kind = .reply i k u → x = u ∨ Ground.Anc (ground E) x u) :
    Open E i := by
  refine ⟨hask, ?_⟩
  rintro ⟨r, hr, k, u, hk, hs, hb⟩
  exact reply_falls h hk hx (hall r hr k u hk) ⟨k, u, hk, hs, hb⟩

/-! ## 8. S55: a reply points and does not copy (on the view language of Check.lean) -/
section sight
variable {T K : Type}

/-- what the asker gets through a reply that POINTS to a view: she reads the view herself,
    so through her own sight `vis` -/
def throughPointer [Mul K] (vis : K → Bool) (db : Nat → List (T × K)) (q : Check.Q T) :
    List (T × K) :=
  Check.keep vis (Check.eval db q)

/-- S55: what she gets is the view computed on what she could already see -/
theorem pointing_never_widens [Mul K] (vis : K → Bool)
    (hv : ∀ a b, vis (a * b) = (vis a && vis b)) (db : Nat → List (T × K)) (q : Check.Q T)
    (g : Check.Guarded vis db q) :
    throughPointer vis db q = Check.eval (fun n => Check.keep vis (db n)) q :=
  Check.square vis hv db q g

/-- so two records that differ only in what she may not see give her the same thing -/
theorem pointing_shows_nothing_hidden [Mul K] (vis : K → Bool)
    (hv : ∀ a b, vis (a * b) = (vis a && vis b)) (db db' : Nat → List (T × K))
    (h : ∀ n, Check.keep vis (db n) = Check.keep vis (db' n)) (q : Check.Q T)
    (g : Check.Guarded vis db q) (g' : Check.Guarded vis db' q) :
    throughPointer vis db q = throughPointer vis db' q :=
  Check.no_interference vis hv db db' h q g g'

/-- and every row she gets is one she may see -/
theorem pointing_rows_are_seen [Mul K] (vis : K → Bool) (db : Nat → List (T × K))
    (q : Check.Q T) : ∀ r, r ∈ throughPointer vis db q → vis r.2 = true := by
  intro r hr
  exact (List.mem_filter.mp hr).2

/-- a reply that COPIES: the replier reads the rows and puts them in the reply, under the
    reply's own mark -/
def copied (rows : List (T × K)) (mark : K) : List (T × K) := rows.map (fun r => (r.1, mark))
end sight

/-- why S55 says "does not copy": a copy can show the asker a row she may not see -/
theorem copying_can_widen :
    ∃ db : Nat → List (Nat × Bool),
      Check.keep id (db 0) = [] ∧ Check.keep id (copied (db 0) true) ≠ [] :=
  ⟨fun _ => [(7, false)], by decide, by decide⟩

/-! ## 9. A small history, so that none of the above is empty talk.
    Ground's history: person 1 owns, lends to agent 2, agent 2 lends on to agent 3.
    Party 9, who holds nothing, asks. Agent 3 replies under what it was lent.
    Then person 1 ends what she lent to agent 2. -/

def q1 : RAct := ⟨1, 9, .ask 0 none⟩
def rep : RAct := ⟨2, 3, .reply 1 .makeHere 3⟩
def lineBefore : List Ev := [.r rep, .r q1, .g Ground.a3, .g Ground.a2, .g Ground.a1]
def lineAfter : List Ev := .g Ground.a4 :: lineBefore

theorem ok_head {R : List Ground.Act} {a : Ground.Act}
    (h : Ground.WG person owner clear (a :: R)) : Ground.Ok person owner clear R a := by
  cases h with
  | cons _ hok => exact hok

theorem stands3 : Ground.Stands [Ground.a3, Ground.a2, Ground.a1] 3 :=
  .lend Ground.a3 (by decide) rfl ⟨3, 3, rfl⟩ rfl
    (Ground.s2_in _ (by decide) (by decide) (Ground.notStopped_of _ _ (by decide))
      (Ground.notStopped_of _ _ (by decide)))
    (Ground.notStopped_of _ _ (by decide))

theorem line_before_passes : WL Ground.pe Ground.ow Ground.cl lineBefore :=
  .r (.r (.g (.g (.g .nil (ok_head Ground.wg1)) (ok_head Ground.wg2)) (ok_head Ground.wg3))
      ⟨fun b hb => by simp [road] at hb, trivial⟩)
    ⟨fun b hb => by
        have e : b = q1 := by simpa [road] using hb
        rw [e]; decide,
      ⟨q1, by simp [road], rfl, ⟨0, none, rfl⟩⟩,
      ⟨Ground.a3, by simp [ground], rfl, stands3, rfl⟩, trivial⟩

theorem line_after_passes : WL Ground.pe Ground.ow Ground.cl lineAfter :=
  .g line_before_passes (ok_head Ground.wg4)

/-- the ask of party 9, who holds nothing, was answered by agent 3 -/
theorem ask_was_answered : Answered lineBefore 1 :=
  ⟨rep, by simp [lineBefore, road], .makeHere, 3, rfl, stands3, fun t ht => by cases ht⟩

/-- person 1 ends what she lent to agent 2: agent 3's reply falls with it, and the ask is
    open again, with no act on the road -/
theorem ask_reopened : Open lineAfter 1 :=
  snap_back line_after_passes 1 2
    ⟨q1, by simp [lineAfter, lineBefore, road], rfl, ⟨0, none, rfl⟩⟩
    ⟨Ground.a4, by simp [lineAfter, lineBefore, ground], rfl⟩
    (by
      intro r hr k u hk
      have hr' : r = rep ∨ r = q1 := by simpa [lineAfter, lineBefore, road] using hr
      rcases hr' with heq | heq
      · rw [heq] at hk
        have hk' : RKind.reply 1 .makeHere 3 = RKind.reply 1 k u := hk
        cases hk'
        exact Or.inr (Ground.anc23 _ (by simp [lineAfter, lineBefore, ground]))
      · rw [heq] at hk
        have hk' : RKind.ask 0 none = RKind.reply 1 k u := hk
        cases hk')

/-- and it is still on the line: never lost -/
theorem ask_still_there : q1 ∈ road lineAfter := by simp [lineAfter, lineBefore, road]

/-! ## Axioms: the copied theorems, then the new ones -/
#print axioms Ground.WG.mem
#print axioms Ground.WG.uniq
#print axioms Ground.Ok.cases
#print axioms Ground.parent_spec
#print axioms Ground.Parent.mono
#print axioms Ground.Anc.mono
#print axioms Ground.anc_lt
#print axioms Ground.narrow
#print axioms Ground.no_cut_above
#print axioms Ground.stands_not_stopped
#print axioms Ground.stands_parent
#print axioms Ground.fall
#print axioms Ground.rooted
#print axioms Ground.nothing_floats
#print axioms Ground.whole
#print axioms Ground.taint
#print axioms Ground.countP_disjoint
#print axioms Ground.no_coup
#print axioms Ground.any_two_fails_at_five
#print axioms Ground.notStopped_of
#print axioms Ground.s1_in
#print axioms Ground.s2_in
#print axioms Ground.wg1
#print axioms Ground.wg2
#print axioms Ground.wg3
#print axioms Ground.anc23
#print axioms Ground.anc12
#print axioms Ground.wg4
#print axioms Ground.agent3_fell
#print axioms Ground.owner_stands
#print axioms Ground.agent_cannot_end_lender
#print axioms Ground.agent_cannot_widen
#print axioms Check.keep_append
#print axioms Check.keep_select
#print axioms Check.keep_map
#print axioms Check.keep_joinRow_true
#print axioms Check.keep_joinRow_false
#print axioms Check.keep_joinWith
#print axioms Check.keep_all
#print axioms Check.without_cons
#print axioms Check.keep_without
#print axioms Check.square
#print axioms Check.no_interference
#print axioms WL.toWG
#print axioms WL.rmem
#print axioms never_lost
#print axioms reply_names_its_ask
#print axioms down_spec
#print axioms chain_lt
#print axioms chain_irrefl
#print axioms passing_down_ends
#print axioms passed_length_le
#print axioms passed_nodup
#print axioms asking_gives_no_standing
#print axioms road_changes_no_verdict
#print axioms ground_strip
#print axioms road_strip
#print axioms no_standing_from_the_road
#print axioms strip_passes
#print axioms freshId_spec
#print axioms can_always_ask
#print axioms can_pass_down
#print axioms can_always_reply
#print axioms can_reply_there
#print axioms can_reply_needsCode
#print axioms no_reply_without_standing
#print axioms reply_reaches_asker
#print axioms reply_comes_back_up
#print axioms live_when_heard
#print axioms reply_falls
#print axioms fact_falls
#print axioms pointing_reply_falls_with_its_fact
#print axioms snap_back
#print axioms pointing_never_widens
#print axioms pointing_shows_nothing_hidden
#print axioms pointing_rows_are_seen
#print axioms copying_can_widen
#print axioms ok_head
#print axioms stands3
#print axioms line_before_passes
#print axioms line_after_passes
#print axioms ask_was_answered
#print axioms ask_reopened
#print axioms ask_still_there

end Road
