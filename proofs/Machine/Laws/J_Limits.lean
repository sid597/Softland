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

/-- Law 50. "A setting above the cap is kept and not refused." The verdict on
an act that only sets limits does not read the base's cap: two records of the
base that differ, at the point the act is judged at, only in the cap give it
the same verdict. Claimed for `Table.v3`. -/
def aSettingAboveTheCapIsKept : Prop :=
  ∀ (base base' : BaseRecord) (s : State) (a : Act),
    (∀ st ∈ a.starts, st.kind = .limit) → a.ends = [] →
    { policyFor base s a with cap := none } = { policyFor base' s a with cap := none } →
    judge Table.v3 base s a = judge Table.v3 base' s a

/-- Laws 36, 50, 51 (**pending section L**: "finer counts … and what a limit
may count"). "The code holds no lifetime total for a lane"; "every
control that a verdict reads … belongs to one part". An act is refused in a
limit's name only by data: the limit that was set last in its own place, or
the base's cap at the point it is judged at, and the count that the judge
holds for it has passed that number. With neither set, no count refuses
anything, and a limit of another part refuses nothing here. Claimed for
`Table.v3`. -/
def theCodeHoldsNoLifetimeTotal : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .refused .limit →
    ∃ n, n < countFor Table.v3 s a + a.starts.length ∧
      (s.limitOf a.place = some n ∨ (policyFor base s a).cap = some n)

end Machine.Laws
