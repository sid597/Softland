/-!
# A read through a stack of lanes

At each place the nearest lane that says anything wins, also when what it says
is "nothing here". Stacking lanes this way is a left-regular band: order
matters, a repeat does not. So a lane that appears twice in a stack counts
where it is nearest, and a change in a far lane shows exactly at the places
where the nearer lanes are silent.

No library is used here.
-/

namespace Softland.Overlay

/-- What one lane says at a place. -/
inductive Says (V : Type) where
  /-- The lane holds no fact at the place. -/
  | silent
  /-- The lane's current fact has this value. -/
  | value (v : V)
  /-- The lane's current fact says "nothing here". -/
  | retract

namespace Says

variable {V : Type}

/-- Nearer over farther: the nearer one wins unless it is silent. -/
def over : Says V → Says V → Says V
  | .silent, far => far
  | near, _ => near

theorem silent_over (s : Says V) : Says.silent.over s = s := rfl

theorem over_assoc (a b c : Says V) : (a.over b).over c = a.over (b.over c) := by
  cases a <;> rfl

theorem over_idem (a : Says V) : a.over a = a := by
  cases a <;> rfl

/-- Order matters, a repeat does not. -/
theorem over_left_regular (a b : Says V) : (a.over b).over a = a.over b := by
  cases a <;> cases b <;> rfl

theorem over_absorb (a b c : Says V) : a.over (b.over (a.over c)) = a.over (b.over c) := by
  cases a <;> cases b <;> rfl

end Says

/-- A lane's present: what it says at each place. -/
abbrev Lane (P V : Type) := P → Says V

variable {P V : Type}

/-- One lane over another, place by place. -/
def over (near far : Lane P V) : Lane P V := fun p => (near p).over (far p)

theorem silent_over_lane (a : Lane P V) : over (fun _ => Says.silent) a = a := rfl

theorem over_assoc (a b c : Lane P V) : over (over a b) c = over a (over b c) := by
  funext p
  exact Says.over_assoc (a p) (b p) (c p)

theorem over_idem (a : Lane P V) : over a a = a := by
  funext p
  exact Says.over_idem (a p)

theorem over_left_regular (a b : Lane P V) : over (over a b) a = over a b := by
  funext p
  exact Says.over_left_regular (a p) (b p)

theorem over_absorb (a t u : Lane P V) : over a (over t (over a u)) = over a (over t u) := by
  funext p
  exact Says.over_absorb (a p) (t p) (u p)

/-- A read through a stack of lanes, nearest first. -/
def read (stack : List (Lane P V)) : Lane P V :=
  stack.foldr over (fun _ => Says.silent)

theorem read_cons (a : Lane P V) (s : List (Lane P V)) :
    read (a :: s) = over a (read s) := rfl

/-- Reading through two stacks, one after the other, is reading the first over
the second. So a stack can be flattened in any grouping. -/
theorem read_append (s t : List (Lane P V)) : read (s ++ t) = over (read s) (read t) := by
  induction s with
  | nil => exact (silent_over_lane (read t)).symm
  | cons a s ih =>
    show over a (read (s ++ t)) = over (over a (read s)) (read t)
    rw [ih, over_assoc]

/-- **A lane that appears twice in a stack counts where it is nearest.** Lanes
that build on each other in a circle therefore still have one reading. -/
theorem read_repeat (a : Lane P V) (t u : List (Lane P V)) :
    read (a :: (t ++ a :: u)) = read (a :: (t ++ u)) := by
  simp only [read_cons, read_append, over_absorb]

/-- Where the nearer lane is silent, the read gives what the farther one says. -/
theorem over_of_silent (near far : Lane P V) (p : P) (h : near p = Says.silent) :
    over near far p = far p := by
  show (near p).over (far p) = far p
  simp only [h, Says.silent_over]

/-- **A change in a far lane shows only where the nearer lane is silent.**
Where the nearer lane says anything, the read is the same whatever is beneath. -/
theorem over_of_not_silent (near far far' : Lane P V) (p : P)
    (h : near p ≠ Says.silent) : over near far p = over near far' p := by
  show (near p).over (far p) = (near p).over (far' p)
  cases hn : near p with
  | silent => exact absurd hn h
  | value v => rfl
  | retract => rfl

end Softland.Overlay
