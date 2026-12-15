import Machine.LawsDefs

namespace Machine.Laws

/-! ## C. Stored code (laws 6, 11 to 15)

The core holds no interpreter (`LawsDefs.lean`, `Interp`). The four statements
of laws 11 and 12 are said of every set of operations; nothing is claimed of
which operations there are, which `LAWS.md` section L leaves open. -/

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." A run within
its budget ends: where no operation is free, a run that is given a budget has
ended after at most as many operations as the budget has steps, and one more
to find that out. It has a value, or its next operation did not fit, or it has
no instruction. The law says "bounded"; that no operation costs nothing is
what ending needs, and is a hypothesis here. Claimed for every set of
operations. -/
def aRunWithinItsBudgetEnds : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ),
    (∀ op, 1 ≤ (ops.cost op).steps) →
    (Interp.runFor ops code budget (budget.steps + 1) (Interp.start input)).ended = true

/-- Laws 11, 12. "Each has a bounded cost in steps and bytes." However long a
run is let run, what it has spent is within its budget, in steps and in bytes.
Claimed for every set of operations. -/
def aRunCostsNoMoreThanItsBudget : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ) (n : Nat),
    (Interp.runFor ops code budget n (Interp.start input)).spent.within budget = true

/-- Laws 4, 11. "None does I/O." A run gives the same value every time: once
it has ended, letting it run longer changes nothing, so any two runs of the
same code on the same input within the same budget that have ended agree on
the value and on what was spent. That an operation reads nothing but what the
interpreter holds is the type of `Interp.Ops.run`. Claimed for every set of
operations. -/
def aRunGivesTheSameValueEveryTime : Prop :=
  ∀ (σ ν : Type) (ops : Interp.Ops σ ν) (code : List ops.Op) (budget : Interp.Cost)
    (input : σ) (n m : Nat),
    (Interp.runFor ops code budget n (Interp.start input)).ended = true →
    (Interp.runFor ops code budget m (Interp.start input)).ended = true →
    Interp.runFor ops code budget n (Interp.start input) =
      Interp.runFor ops code budget m (Interp.start input)

/-- Laws 6, 11. "An edition's operations keep their meaning and cost for
good"; "every shipped rules edition stays runnable". A later edition that
holds every operation of an older one, with the meaning and the cost it had,
runs the older edition's code to the same value at the same cost, step for
step. Claimed for every two sets of operations. -/
def aLaterEditionRunsOldCodeTheSame : Prop :=
  ∀ (σ ν : Type) (old new : Interp.Ops σ ν) (f : old.Op → new.Op),
    (∀ op, new.run (f op) = old.run op ∧ new.cost (f op) = old.cost op) →
    ∀ (code : List old.Op) (budget : Interp.Cost) (input : σ) (n : Nat),
      Interp.runFor new (code.map f) budget n (Interp.start input) =
        Interp.runFor old code budget n (Interp.start input)

/-- Law 13; removed law 10. "A stored rule can only refuse." Giving the
refusers one more rule of the part, or one more global rule of the base, never
turns an act that was refused into one that is allowed. This is said of the
refusers and what they are given. It is not said of a part's line: by law 39 a
part's own rule on a stale write takes the place of the code's default, so
storing one can let a write through that the default refused. Claimed for
every table. -/
def aStoredRuleCanOnlyRefuse : Prop :=
  ∀ (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) (r : Rule),
    (Allowed a { v with rules := r :: v.rules } o pol level c = true →
      Allowed a v o pol level c = true) ∧
    (Allowed a v o { pol with globalRules := r :: pol.globalRules } level c = true →
      Allowed a v o pol level c = true)

/-- Laws 13, 19, 36, 39. "It judges only ordinary writes into its own part";
"every control that a verdict reads is in the owner state or belongs to one
part". An act that is refused in a rule's name starts a row, and a rule
objects to that row which is one of three: a rule that the act's own part
stores; the code's default on a stale write (law 39); or a global rule of the
base at the point the act is judged at. A rule of another part refuses
nothing here. Claimed for `Table.v3`. -/
def aRuleRefusesOnlyARowOfItsOwnPart : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .rule →
    ∃ st ∈ a.starts, st.kind = .row ∧
      ((∃ it ∈ s.started, ∃ r, it.kind = .rule ∧ it.place = a.place ∧
          it.payload = .body (.rule r) ∧
          r.objects true st (s.rowsFor a.sender.who a.place) = true) ∨
        (Rule.stale .latest).objects true st (s.rowsFor a.sender.who a.place) = true ∨
        (∃ r ∈ (policyFor base s a).globalRules, r.objects true st none = true))

/-- Law 13, as answer 13 left it. "A rule reads its part only through what the
act's sender may see: an act on which it reads outside that is refused, and on
every other act it runs for every sender. A rule that looks only at the act
runs for every sender." For a row and a rule: a sender who may see the part is
given what the rule says of the part's rows; a sender who may not is refused
if the rule reads the part on this row; if it does not, the rule gives her
what it gives a sender who sees; and a rule that looks only at the act reads
the part on no row. So what a rule tells a sender who may not see is a
function of the rule and of her act, never of the rows. Said of the rule as
the third pass runs it (`Rule.objects true`). -/
def aRuleReadsItsPartThroughWhatTheSenderMaySee : Prop :=
  ∀ (r : Rule) (st : Start) (v : RowVal) (d : Option Nat) (b : Option Id) (rs : List Item),
    st.payload = .body (.row v d b) →
    r.objects true st (some rs) = r.says st v rs ∧
    (r.reads st = true → r.objects true st none = true) ∧
    (r.reads st = false → r.objects true st none = r.objects true st (some rs)) ∧
    (r.actOnly = true → r.reads st = false)

end Machine.Laws
