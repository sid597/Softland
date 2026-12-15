import Machine.LawsDefs

namespace Machine.Laws

/-! ## J. Limits (laws 49 to 51) -/

/-- Law 49 (**pending P18**: what an act stands on is counted). "The code
holds ceilings on one act." An act that starts, ends and stands on more things
than the code's ceiling is never taken, in any state and for any data. The
ceiling on one act is one number here. The law's ceiling on one turn, and the
flood that a door turns away, are outside a judge. Claimed for every
table. -/
def anActOverTheCeilingIsRefused : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    t.code.maxAct < a.starts.length + a.ends.length + a.standsOn.length →
    judge t base s a ≠ .taken

/-- Law 50. "Any one owner sets the lane's limits … A setting above the cap
is kept and not refused." Three things, claimed for `Table.v3`:

- the table's data: a limit is started by one owner (law 52's default, not
  T) and sits at level 1, which the limits (levels 2 and 3) never reach;
- not refused for the cap: the verdict on an act that only sets limits does
  not read the base's cap: two records of the base that differ, at the point
  the act is judged at, only in the cap give it the same verdict;
- kept as set: when such an act is taken, the limit read in its place
  afterwards is the number of its last start, whatever the cap (no clamping).
-/
def aSettingAboveTheCapIsKept : Prop :=
  ((Table.v3.entry .limit).startedBy = .oneOwner ∧ (Table.v3.entry .limit).level = .is 1) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor base s a with cap := none } = { policyFor base' s a with cap := none } →
    judge Table.v3 base s a = judge Table.v3 base' s a) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (n : Nat),
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    judge Table.v3 base s a = .taken →
    (step Table.v3 base s a).1.limitOf a.place = some n)

/-- Laws 36, 50, 51 (**pending section L**: "finer counts … and what a limit
may count"). "The code holds no lifetime total for a lane"; "the limit in
force is the lower of the lane's limit and the base's cap at the point the
act is judged at". Two things:

- an act is refused in a limit's name only by data: the lower of the limit
  that was set last in its own place and the base's cap at the point it is
  judged at, and the count that the judge holds for it (with the base's
  agents at that point) has passed that number. With neither set no count
  refuses anything, and a limit of another part refuses nothing here.
  Claimed for `Table.v3`;
- the code's own refusal reads nothing that the part holds: a refuser that
  objects in the code's name objects whatever the view (its rows, rules,
  limit and count), so no count of what was taken refuses in the code's
  name. Claimed for every code. -/
def theCodeHoldsNoLifetimeTotal : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    ∃ n, limitInForce (s.limitOf a.place) (policyFor base s a).cap = some n ∧
      n < countFor Table.v3 s a (policyFor base s a).agents + a.starts.length) ∧
  (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
    refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code)

end Machine.Laws
