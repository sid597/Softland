import Machine.LawsDefs

namespace Machine.Laws

/-! ## H. Reactions (laws 41 to 45) -/

/-- Laws 42, 45. "A person is never held back by this." An act that carries no
cause and is not a stored reaction's gets, from the line, the answer it would
get if no cause were ever checked: no release is asked of a person, an agent
or a run. Claimed for `Table.v3`. -/
def aPersonIsNeverHeldBack : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act),
    a.cause = none → a.sender.who.isReaction = false →
    l.answer Table.v3 base a = l.answer { Table.v3 with causes := false } base a

/-- Laws 43, 44 (**pending section L**: "finer counts", and "the mechanisms
for laws 43 and 44"). "One count applies to every party … What a person's
agents, runs and stored reactions do counts against her, the person at the
root of the lend, per part"; "no shared pool exists that one party can drain
for the others". An act that the line takes and that starts a row or a
permission is held against what the acts counted to the same root person have
started in that part: that count, with what the act starts, is within the
limit in force.

**False of the core as it stands.** The judge counts a thing to the root of
the right it was written under, and holds an act against the count of its
sender's own root. The two differ for a person who borrows, and for an agent
that stands on rights from two lenders: neither is ever limited, and what they
write uses up the lender's count (`LawsPairs.lean`). Stated for
`Table.v3`. -/
def oneCountAppliesToEveryParty : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act) (n : Nat),
    answerAfter Table.v3 base s h a = .judged .taken →
    (∃ st ∈ a.starts, st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent) →
    limitInForce (viewOf Table.v3 (run Table.v3 base s h).state a).limit
      (policyFor base (run Table.v3 base s h).state a).cap = some n →
    (run Table.v3 base s h).countedTo
        (actRoot a (run Table.v3 base s h).state.started) a.place +
      (a.starts.filter (fun st =>
        st.kind == .row || st.kind == .given || st.kind == .lent)).length ≤ n

/-- Law 44 (**pending section L**: "the mechanisms for laws 43 and 44"; the
ceiling in `Table.v3` is a session's). "A chain of lends has a maximum length
too: its number is data in the base's policy, under a ceiling in the code."
Whatever the ceiling is, an act that is taken and lends a right, a release
among them, makes a chain of lends no longer than the ceiling, and no longer
than the number in the base's policy at the point the act is judged at, where
the policy holds one. Claimed for the table of the third pass with every
ceiling. -/
def aChainOfLendsHasAMaximum : Prop :=
  ∀ (c : Nat) (base : BaseRecord) (s : State) (a : Act),
    judge (v3WithMaxChain c) base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .lent ∨ st.kind = .release) →
      ∃ it ∈ s.started, st.src = some it.id ∧
        chainLength s.started it.id + 1 ≤ c ∧
        ∀ n, (policyFor base s a).maxLends = some n → chainLength s.started it.id + 1 ≤ n

end Machine.Laws
