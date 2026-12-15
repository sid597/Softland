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
is kept and not refused." Four things, claimed for `Table.v3`:

- the table's data: a limit is started by one owner (law 52's default, not
  T) and sits at level 1, which the limits (levels 2 and 3) never reach;
- not refused for the cap: the verdict on an act that only sets limits does
  not read the base's cap: two records of the base that differ, at the point
  the act is judged at, only in the cap give it the same verdict;
- kept until replaced: when such an act is taken, the limit read in its
  place is the number of its last start, whatever the cap (no clamping), and
  stays so through any later history that starts no limit in that place;
- taken: for every cap and every number above it, one owner who stands on
  her live ownership sets that number as a part's limit, and is taken. With
  the second point, what refuses such an act never reads the cap. -/
def aSettingAboveTheCapIsKept : Prop :=
  ((Table.v3.entry .limit).startedBy = .oneOwner ∧ (Table.v3.entry .limit).level = .is 1) ∧
  (∀ (base base' : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor base s a with cap := none } = { policyFor base' s a with cap := none } →
    judge Table.v3 base s a = judge Table.v3 base' s a) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (n : Nat) (h : List Act),
    (∀ st ∈ a.starts, st.kind = .limit) →
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) →
    judge Table.v3 base s a = .taken →
    (∀ a' ∈ h, a'.place = a.place → ∀ st ∈ a'.starts, st.kind ≠ .limit) →
    (run Table.v3 base (step Table.v3 base s a).1 h).state.limitOf a.place = some n) ∧
  (∀ (c n : Nat), c < n → ∃ (base : BaseRecord) (s : State) (a : Act) (p : Nat),
    (policyFor base s a).cap = some c ∧ ownsLive s a ∧ a.place = .part p ∧ a.ends = [] ∧
    a.starts.length = 1 ∧ (∀ st ∈ a.starts, st.kind = .limit) ∧
    a.starts.getLast?.map (·.payload) = some (.body (.num n)) ∧
    judge Table.v3 base s a = .taken)

/-- Laws 36, 50, 51 (**pending section L**: "finer counts … and what a limit
may count"). "The code holds no lifetime total for a lane"; "the limit in
force is the lower of the lane's limit and the base's cap at the point the
act is judged at". Three things:

- an act is refused in a limit's name only by data: a number `n` that is the
  limit set last in its own place or the base's cap at the point it is judged
  at, and is at most each of the two that is set; with neither set there is
  no `n`, and a limit of another part is not read. What is counted against
  `n` is left to section L, but it counts nothing outside the act's part
  (law 36): `n` is passed by the things started in that part with the act's
  own starts. Said in the statement's own words, not by the core's
  `limitInForce` or `countFor`. Claimed for `Table.v3`;
- the code's own refusal reads nothing that the part holds: a refuser that
  objects in the code's name objects whatever the view (its rows, rules,
  limit and count). Claimed for every code;
- no total by the judge either: for every `n`, there is a lane with no limit
  in a part and a base with no cap in which `n` rows of one person into that
  part are all taken. Claimed for `Table.v3`. -/
def theCodeHoldsNoLifetimeTotal : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    ∃ n, (s.limitOf a.place = some n ∨ (policyFor base s a).cap = some n) ∧
      (∀ m, s.limitOf a.place = some m → n ≤ m) ∧
      (∀ m, (policyFor base s a).cap = some m → n ≤ m) ∧
      n < (s.started.filter (fun it => it.place == a.place)).length + a.starts.length) ∧
  (∀ (a : Act) (v v' : View) (o : Open) (pol : Policy) (level : Nat) (c : Code),
    refuser a v o pol level c = some .code → refuser a v' o pol level c = some .code) ∧
  (∀ n : Nat, ∃ (base : BaseRecord) (s : State) (p : Nat) (snd : Sender) (h : List Act),
    h.length = n ∧ s.limitOf (.part p) = none ∧ (∀ k, (base.at k).cap = none) ∧
    (∀ a ∈ h, a.place = .part p ∧ a.sender = snd ∧ a.starts.length = 1 ∧
      ∀ st ∈ a.starts, st.kind = .row) ∧
    (run Table.v3 base s h).verdicts = List.replicate n .taken)

end Machine.Laws
