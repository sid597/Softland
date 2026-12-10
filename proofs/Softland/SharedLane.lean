import Softland.Machine

/-!
# The first model: one shared lane

The smallest machine that shows the wall. One lane, its owners and one setting.
An act is heard only from an owner, and nothing inside sends as the system.

It is a sketch and not the store: no permission has an id, nothing is lent, and
there is no yes for one act. One thing it does take from the store's gate as
read on 10 December 2026: an owner's permission that the system holds counts as
an owner that is left (`owner-of-the-lane?` in `gate/decision.clj`).
-/

namespace Softland.SharedLane

inductive Party where
  | system
  | person (n : Nat)
  deriving DecidableEq

inductive Act where
  /-- Give `p` an owner's permission in the lane. -/
  | makeOwner (p : Party)
  /-- End `p`'s owner permission. -/
  | endOwner (p : Party)
  /-- Write the lane's setting. -/
  | setting (v : Nat)
  deriving DecidableEq

/-- An act as it arrives, with the who that it names. -/
structure Sent where
  who : Party
  act : Act
  deriving DecidableEq

/-- The shared lane, as far as this sketch needs it. -/
structure Shared where
  owners : List Party
  setting : Nat
  deriving DecidableEq

/-- The owners that are left when `p`'s owner permission ends. -/
def without (os : List Party) (p : Party) : List Party :=
  os.filter (fun q => decide (q ≠ p))

/-- What an owner's act does. `keeps` is the rule for what an end may leave. -/
def heard (keeps : List Party → Bool) (g : Shared) : Act → Shared
  | .makeOwner p => { g with owners := p :: g.owners }
  | .endOwner p =>
      if keeps (without g.owners p) then { g with owners := without g.owners p } else g
  | .setting v => { g with setting := v }

/-- One act, judged by the state before it: heard from an owner, refused from
anyone else. A refused act changes nothing. -/
def step (keeps : List Party → Bool) (g : Shared) (s : Sent) : Shared :=
  if s.who ∈ g.owners then heard keeps g s.act else g

/-- The machine. From inside, nothing is sent in the system's name. -/
def machine (keeps : List Party → Bool) (birth : Shared) : Machine Shared Sent where
  step := step keeps
  birth := birth
  inside := fun s => s.who ≠ Party.system

theorem step_of_not_owner (keeps : List Party → Bool) (g : Shared) (s : Sent)
    (h : s.who ∉ g.owners) : step keeps g s = g := by
  simp [step, h]

theorem step_of_owner (keeps : List Party → Bool) (g : Shared) (s : Sent)
    (h : s.who ∈ g.owners) : step keeps g s = heard keeps g s.act := by
  simp [step, h]

/-! ## The wall -/

/-- A lane that the system alone owns, as a first start leaves it. -/
def today : Shared := { owners := [Party.system], setting := 0 }

/-- **The wall.** The system alone owns the lane, and nothing inside sends as
the system: whatever anyone does from inside, under any rule for ends, the lane
is as the first start left it. -/
theorem wall (keeps : List Party → Bool) (birth : Shared) :
    ∀ t, (machine keeps birth).Reach today t → t = today := by
  intro t ht
  obtain ⟨h, hin, rfl⟩ := ht
  have hI : (machine keeps birth).Invariant (fun g => g = today) := by
    intro x a hx ha
    have hx' : x = today := hx
    have ha' : a.who ≠ Party.system := ha
    subst hx'
    show step keeps today a = today
    apply step_of_not_owner
    simp [today, ha']
  exact (machine keeps birth).invariant_run hI h today rfl hin

/-- The wall as a "never": from inside, the setting never changes. -/
theorem setting_never_changes (keeps : List Party → Bool) (birth : Shared)
    (v : Nat) (hv : v ≠ 0) :
    (machine keeps birth).Never today (fun g => g.setting = v) := by
  intro t ht hs
  have ht' : t = today := wall keeps birth t ht
  subst ht'
  have hs' : today.setting = v := hs
  exact hv hs'.symm

/-! ## The first mend, and why it is not enough -/

/-- The first mend: at the first start the system also makes one person an
owner. -/
def mended : Shared := { owners := [Party.system, Party.person 0], setting := 0 }

/-- The rule "a lane always keeps an owner", counted over every owner, the
system among them. -/
def anyOwner (os : List Party) : Bool := !os.isEmpty

/-- **Back at the wall.** With that mend and that rule, one act from inside
puts the lane behind the wall for good. The one person who owns it ends her own
permission; the rule is met by the system; and nothing inside can act as the
system. -/
theorem back_at_the_wall :
    ∃ t, (machine anyOwner mended).Reach mended t ∧
      ∀ u, (machine anyOwner mended).Reach t u → u = t := by
  refine ⟨today, ⟨[⟨Party.person 0, Act.endOwner (Party.person 0)⟩], ?_, ?_⟩,
    wall anyOwner mended⟩
  · intro a ha
    have ha' : a = ⟨Party.person 0, Act.endOwner (Party.person 0)⟩ := by simpa using ha
    subst ha'
    show Party.person 0 ≠ Party.system
    decide
  · decide

/-! ## The rule that closes it -/

/-- An end must leave an owner that someone inside can act as. -/
abbrev LeavesAnActor (keeps : List Party → Bool) : Prop :=
  ∀ os, keeps os = true → ∃ p, p ∈ os ∧ p ≠ Party.system

theorem heard_keeps_actor (keeps : List Party → Bool) (rule : LeavesAnActor keeps)
    (g : Shared) (a : Act) (hg : ∃ p, p ∈ g.owners ∧ p ≠ Party.system) :
    ∃ p, p ∈ (heard keeps g a).owners ∧ p ≠ Party.system := by
  cases a with
  | makeOwner q =>
    obtain ⟨p, hp, hne⟩ := hg
    exact ⟨p, List.mem_cons_of_mem q hp, hne⟩
  | endOwner q =>
    by_cases hk : keeps (without g.owners q) = true
    · have h : heard keeps g (Act.endOwner q) = { g with owners := without g.owners q } := by
        simp [heard, hk]
      rw [h]
      exact rule _ hk
    · have h : heard keeps g (Act.endOwner q) = g := by
        simp [heard, hk]
      rw [h]
      exact hg
  | setting v => exact hg

theorem step_keeps_actor (keeps : List Party → Bool) (rule : LeavesAnActor keeps)
    (g : Shared) (s : Sent) (hg : ∃ p, p ∈ g.owners ∧ p ≠ Party.system) :
    ∃ p, p ∈ (step keeps g s).owners ∧ p ≠ Party.system := by
  by_cases hw : s.who ∈ g.owners
  · rw [step_of_owner keeps g s hw]
    exact heard_keeps_actor keeps rule g s.act hg
  · rw [step_of_not_owner keeps g s hw]
    exact hg

/-- With a rule that leaves an actor, after every history some owner can still
act from inside. It holds for every such rule: the rule is floor, and the rest
of what an end may leave is anyone's choice. -/
theorem someone_can_act (keeps : List Party → Bool) (rule : LeavesAnActor keeps)
    (birth : Shared) :
    ∀ t, (machine keeps birth).Reach mended t → ∃ p, p ∈ t.owners ∧ p ≠ Party.system := by
  intro t ht
  obtain ⟨h, hin, rfl⟩ := ht
  have hI : (machine keeps birth).Invariant
      (fun g => ∃ p, p ∈ g.owners ∧ p ≠ Party.system) :=
    fun x a hx _ => step_keeps_actor keeps rule x a hx
  exact (machine keeps birth).invariant_run hI h mended
    ⟨Party.person 0, by simp [mended], by decide⟩ hin

/-- **Can always.** With such a rule, whatever history from inside has
happened, the setting can still be written from inside. -/
theorem can_always_set (keeps : List Party → Bool) (rule : LeavesAnActor keeps)
    (birth : Shared) (v : Nat) :
    (machine keeps birth).CanAlways mended (fun g => g.setting = v) := by
  intro t ht
  obtain ⟨p, hp, hne⟩ := someone_can_act keeps rule birth t ht
  refine ⟨step keeps t ⟨p, Act.setting v⟩,
    (machine keeps birth).reach_step t ⟨p, Act.setting v⟩ hne, ?_⟩
  exact (congrArg Shared.setting (step_of_owner keeps t ⟨p, Act.setting v⟩ hp)).trans rfl

end Softland.SharedLane
