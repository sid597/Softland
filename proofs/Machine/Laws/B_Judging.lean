import Machine.LawsDefs

namespace Machine.Laws

/-! ## B. Judging (laws 5 to 9, 54) -/

/-- Laws 3, 7, 30. "In the base, an act is judged at its own position in the
base's line." Whatever base point its door stamped, an act of the base is
judged by the policy that the base holds when the act arrives, and by nothing
older: the base's line is what it would be if that policy were its whole
record. `theBaseAtItsOwnPositionDoesNot` is one case of it. Claimed for
`Table.v3`. -/
def theBaseJudgesAnActByItsNewestPolicy : Prop :=
  ∀ (s : State) (h : List Act) (a : Act),
    (runBase Table.v3 s (h ++ [a])).1 =
      (runBase Table.v3 s h).1.step Table.v3 [policyOf (runBase Table.v3 s h).1.state]
        (a.atBasePoint (runBase Table.v3 s h).2.length)

/-- Laws 9, 30. "The base's policy reaches every lane, and a lane can lift
none of it"; "revoking it stops sign-ins through it from that point on". In
every state of every line, an act that is taken came through a sign-in way
that the base holds at the point the act is judged at. The door's own acts and
the acts of a stored reaction sign in through no way. Claimed for
`Table.v3`. -/
def anActComesThroughALiveSignInWay : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    a.sender.who = .system ∨ a.sender.who.isReaction = true ∨
    a.sender.verifier ∈ (policyFor base s a).ways

/-- Laws 9, 13, 39. "The base's policy reaches every lane, and a lane can lift
none of it"; "a stored rule … judges only ordinary writes into its own part".
No rule objects to a row that is taken. Not a rule that its part stores and
that was not replaced, run on what the sender may see; not the code's default
on a stale write, where the part stores no rule of its own on one; and not a
global rule of the base at the point the act is judged at, which is given the
act alone. Claimed for `Table.v3`. -/
def aTakenRowMeetsEveryRule : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
        isLatest s.started it = true → it.payload = .body (.rule r) →
        r.objects true st (s.rowsFor a.sender.who a.place) = false) ∧
      ((∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
          isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = false) →
        (Rule.stale .latest).objects true st (s.rowsFor a.sender.who a.place) = false) ∧
      (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false)

/-- Laws 9, 50 (**pending section L**: "finer counts … and what a limit may
count"). "A lane can lift none of it"; "the limit in force is the lower of
the lane's limit and the base's cap at the point the act is judged at". An
act that is taken and starts a row or a permission keeps its root person's
count in that part within the base's cap at the point it is judged at,
whatever the lane's limit says, and within the limit that was set last in its
own place. The count is the one the judge holds (`countFor`);
`oneCountAppliesToEveryParty` asks whether that is the right count. Claimed
for `Table.v3`. -/
def aTakenWriteIsWithinTheLimitInForce : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
    (∀ c, (policyFor base s a).cap = some c →
      countFor Table.v3 s a + a.starts.length ≤ c) ∧
    (∀ m, s.limitOf a.place = some m →
      countFor Table.v3 s a + a.starts.length ≤ m)

/-- Law 9. "A global rule judges rows only, and looks only at the act." The
base takes no global rule that would read a part. That a lane gives a global
rule no rows is in `aTakenRowMeetsEveryRule`. Claimed for `Table.v3`. -/
def aGlobalRuleLooksOnlyAtTheAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .globalRule →
      ∃ r, st.payload = .body (.rule r) ∧ r.actOnly = true

/-- Laws 42, 54 (**pending L26**, what the cause that the core stamps holds,
and **L30**, a reaction that sends two acts for one cause). "An act's id is
made from its sender and a value she picks; for a stored reaction the value
comes from its cause." An act that the line
takes carries its own sender in its id; with no cause the other half is a
value she picked; with a cause it is the id of the act that fired the
reaction. Claimed for `Table.v3`. -/
def anIdComesFromItsSenderAndItsCause : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act), l.answer Table.v3 base a = .judged .taken →
    a.id.sender = a.sender.who ∧
    (a.cause = none → ∃ l n, a.id = .picked a.sender.who l n) ∧
    (∀ c, a.cause = some c → a.id = .caused a.sender.who c.act)

end Machine.Laws
