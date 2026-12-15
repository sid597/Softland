import Machine.LawsDefs

namespace Machine.Laws

/-! ## B. Judging (laws 5 to 9, 54, 59) -/

/-- The kinds the base's policy and its record of the persons are read from
(`policyOf`). -/
def isPolicyKind (k : Kind) : Bool :=
  k == .signInWay || k == .key || k == .lendMax || k == .vault || k == .cap ||
    k == .globalRule || k == .lanesBy || k == .agentOf || k == .maker

/-- A base's first state as a deploy writes it: every item the policy is read
from sits in the policy or in a person's record, as the table places it. The
states a history of the base reaches from it are the reached states (after
the prove stage: of a state with a policy item in a part, the record can lag
`policyOf`). -/
def BaseStart (s : State) : Prop :=
  ∀ it ∈ s.started, isPolicyKind it.kind = true →
    it.place = .policy ∨ ∃ p, it.place = .person p

/-- Laws 3, 7, 30. "In the base, an act is judged at its own position in the
base's line." Whatever base point its door stamped, an act of the base is
judged by the policy that the base holds when the act arrives, and by nothing
older: the base's line is what it would be if that policy were its whole
record. `theBaseAtItsOwnPositionDoesNot` is one case of it. Claimed for
`Table.v3`. -/
def theBaseJudgesAnActByItsNewestPolicy : Prop :=
  ∀ (s : State) (h : List Act) (a : Act), BaseStart s → s.sound = true →
    (runBase Table.v3 s (h ++ [a])).1 =
      (runBase Table.v3 s h).1.step Table.v3 [policyOf (runBase Table.v3 s h).1.state]
        (a.atBasePoint (runBase Table.v3 s h).2.length)

/-- Laws 9, 23, 30. "The base's policy reaches every lane, and a lane can lift
none of it"; "revoking it stops sign-ins through it from that point on". In
every state of every line, an act that is taken came through a sign-in way
that the base holds at the point the act is judged at. Only the door's own
act of `:system` is its act that signs a person in, which starts nothing but
entries of the email vault and ends nothing (law 23), and it carries the way
she came through, which the base holds then (after the break, K5: false on
the frozen core, whose `Backed` asks no way of `:system`). A stored reaction's
act signs in through no way. That revoking a way ends no ownership and no
permission (law 30) is stated nowhere yet: a gap, named in the section's
report. False on the frozen core (proved): `Backed` asks no way of `:system`.
Claimed for `Table.v3`. -/
def anActComesThroughALiveSignInWay : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (a.sender.who.isReaction = true ∨ a.sender.verifier ∈ (policyFor base s a).ways) ∧
    (a.sender.who = .system → (∀ st ∈ a.starts, st.kind = .vault) ∧ a.ends = [])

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

/-- The person at the root of a right: the holder of the right at the top of
the chain of lends it hangs on (after neon, break 3). -/
def rootOfLend (started : List Item) : Nat → Id → Option Party
  | 0, _ => none
  | f + 1, i =>
    match find started i with
    | some it =>
      -- a lend hangs on what it was lent from: the root is the top of the chain
      if it.hangs then
        match it.src with
        | some j => rootOfLend started f j
        | none => none
      else
        match it.holder with
        | .person p => some (.person p)
        | _ => none
    | none => none

/-- The root person an act is counted to (law 43), read here without the
core's `actRoot` or the root the gate stamps: a person herself; an agent the
base's policy lists, the person whose agent it is (Q12, law 60); a run or a
stored reaction, the person at the root of its lend, the first right it stands
on and holds; failing that, itself. -/
def countedTo (pol : Policy) (started : List Item) (a : Act) : Party :=
  let byLend : Party :=
    match ((a.standsOn.filterMap (find started)).filter (·.holder == a.sender.who)).head? with
    | some it => (rootOfLend started (started.length + 1) it.id).getD a.sender.who
    | none => a.sender.who
  match a.sender.who with
  | .person p => .person p
  | .agent n =>
    match pol.agents.find? (·.1 == n) with
    | some (_, p) => .person p
    | none => byLend
  | _ => byLend

/-- The writes a limit counts, with a count of their own (F033): the rows and
permissions (given, lent, released) started in `pl`, ended or not, as
`Table.v3` counts (`countHeld` off), and counted to `root`. An item a taken
act of the line started is counted to that act's root under the policy at the
point it was judged at (after neon, break 2); an item of the state the line
started from, to the root it carries. -/
def writesCountedTo (base : BaseRecord) (l : Line) (pl : Place) (root : Party) : Nat :=
  (l.state.started.filter (fun it =>
    it.place == pl &&
    (it.kind == .row || it.kind == .given || it.kind == .lent || it.kind == .release) &&
    (match l.record.find? (fun j => j.verdict == .taken && j.act.starts.any (·.id == it.id)) with
     | some j => countedTo (base.at j.point.base) l.state.started j.act == root
     | none => it.root == root))).length

/-- Laws 9, 19, 43, 50 (**pending section L**: "finer counts … and what a
limit may count"; an ended write still counts here, as `Table.v3` has it with
`countHeld` off). False on the frozen core (proved): `countFor` counts no
release. "A lane can lift none of it"; "the limit in force
is the lower of the lane's limit and the base's cap at the point the act is
judged at". An act that a line takes and that starts a row or a permission in
a part keeps the count of its root person's writes there, counted here from
the line's record and not by the core's `countFor`, within the base's cap at
the point it is judged at, whatever the lane's limit says, and within the
limit that was set last in its own place. Said of a line that a history
reaches (after the break, K1). Claimed for `Table.v3`. -/
def aTakenWriteIsWithinTheLimitInForce : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act),
    let l := run Table.v3 base s h
    l.answer Table.v3 base a = .judged .taken →
    (∃ n, a.place = .part n) →
    (∃ st ∈ a.starts,
      st.kind = .row ∨ st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
    let pol := policyFor base l.state a
    let held := writesCountedTo base l a.place (countedTo pol l.state.started a)
    (∀ c, pol.cap = some c → held + a.starts.length ≤ c) ∧
    (∀ m, l.state.limitOf a.place = some m → held + a.starts.length ≤ m)

/-- Law 9. "A global rule judges rows only, and looks only at the act." A
global rule is taken only into the base's policy, and only one that looks at
the act alone; and no act that starts no row is refused in a rule's name. That
a taken row meets every global rule given no rows is in
`aTakenRowMeetsEveryRule`. Claimed for `Table.v3`. -/
def aGlobalRuleLooksOnlyAtTheAct : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act),
    (judge Table.v3 base s a = .taken →
      ∀ st ∈ a.starts, st.kind = .globalRule →
        inBase Table.v3 s.started = true ∧ a.place = .policy ∧
          ∃ r, st.payload = .body (.rule r) ∧ r.actOnly = true) ∧
    (judge Table.v3 base s a = .refused .rule → ∃ st ∈ a.starts, st.kind = .row)

/-- Laws 42, 54 (**pending L26**, what the cause that the core stamps holds,
and **L30**, a reaction that sends two acts for one cause). "An act's id is
made from its sender and a value she picks; for a stored reaction the value
comes from its cause"; "a person, an agent or a run sends an act with no
cause". An act that the line takes carries its own sender in its id; a stored
reaction's act has a cause and its id is the id of the act that fired it; any
other sender's act has no cause and its id is a value she picked. The id's
bytes (one hash, opaque, the lane not inside it, Q9) and a lane's id are not
in the model, which has no hash: see the section's report. Claimed for
`Table.v3`. -/
def anIdComesFromItsSenderAndItsCause : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act), l.answer Table.v3 base a = .judged .taken →
    a.id.sender = a.sender.who ∧
    (a.sender.who.isReaction = false → a.cause = none ∧ ∃ ln n, a.id = .picked a.sender.who ln n) ∧
    (a.sender.who.isReaction = true → ∃ c, a.cause = some c ∧ a.id = .caused a.sender.who c.act)

/-- Law 54. "The gate checks the sender's half, so nobody else can use her
ids"; "an id is used once in a line: the same act arriving again under it is
answered and not judged again, and another thing under it gets a word". When
an act is answered again, or gets the word that its id is used, the act that
used the id first was sent by the same sender: an act under another's id
never uses that id up (after neon). Claimed for `Table.v3`. -/
def nobodyElseUsesHerIds : Prop :=
  ∀ (base : BaseRecord) (l : Line) (a : Act),
    (l.answer Table.v3 base a = .used ∨ ∃ v, l.answer Table.v3 base a = .again v) →
    ∃ j ∈ l.record, j.act.id = a.id ∧ j.act.sender.who = a.sender.who

/-- Law 54 (Q9; the arbiter of run 3, on K3). "It is 16 bytes: one hash of the
sender, the lane and the value she picks." A line does not know its lane's
number, so the lane inside an id cannot be held against it. What the law asks
is said as far as the model reaches: the acts that one line takes are all in
one lane, so every picked id among them carries one lane. **False on the
frozen core** (not yet proved; the pair in `LawsPairs/B_Judging.lean`):
nothing ties the lane inside a picked id to the lane the act arrives in
(`next-edition.md`). Once a line knows its lane's number, this is to be said
of that number. Claimed for `Table.v3`. -/
def anIdIsMadeForItsLane : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act) (j : Judged),
    (run Table.v3 base s h).answer Table.v3 base a = .judged .taken →
    j ∈ (run Table.v3 base s h).record → j.verdict = .taken →
    ∀ (w w' : Party) (ln n ln' n' : Nat),
      a.id = .picked w ln n → j.act.id = .picked w' ln' n' → ln = ln'

/-- Laws 5, 7 (Q11 row 2). "A base point counts the base's taken acts that
changed its policy or a person's record." One more act of the base adds a
point exactly when it is taken and its one place is the base's policy or a
person's record, and the point it adds is the policy after it; an act that
adds no point leaves the policy as it was. Claimed for `Table.v3`. -/
def aBasePointCountsTheActsThatChangeThePolicy : Prop :=
  ∀ (s : State) (h : List Act) (a : Act), BaseStart s → s.sound = true →
    let x := runBase Table.v3 s h
    let y := runBase Table.v3 s (h ++ [a])
    let changes := y.1.record.length = x.1.record.length + 1 ∧
      (y.1.record.getLast?.map (·.verdict)) = some .taken ∧
      (a.place = .policy ∨ ∃ p, a.place = .person p)
    (changes → y.2 = x.2 ++ [policyOf y.1.state]) ∧
    (¬ changes → y.2 = x.2 ∧ policyOf y.1.state = policyOf x.1.state)

/-- The kinds an act stands on that are a right she must hold (law 59): her
ownership, a permission given or lent to her, a release, a hand, and a right
to make lanes (law 55: "persons who hold a right given in the base"; the
arbiter of run 3). The owner state and the voices it counts are named too,
and are held by others. -/
def isHeldRight (k : Kind) : Bool :=
  k == .ownership || k == .given || k == .lent || k == .release || k == .hand ||
    k == .maker

/-- Law 59. "An act names the ids of what it stands on … and refuses an act
that names a right she does not hold … A row is never something an act stands
on." An act that is taken names only ids that still stand, up their chain (or, in a draft,
the base's rights to make lanes it stands on, law 55), none of them a row, and
each right among them is held by its sender. False on the frozen core
(proved): `Backed` checks the holder of a named release or hand not; and, in
a draft lane, an id of the base's draft standing that is also a row of the
lane skips `liveWith`'s row check (after neon, break 3). A right to make lanes
is among the rights she must hold (the arbiter of run 3): in a draft the agent
stands "on its lend in the base" (law 55), which is its own, and
`draftStanding` reads only the makers that the agent holds. "Or none where it
needs one" is said where each need is said, not here: a row and a lend name
the right they come from (`aWriteNeedsTheRightToWrite` in E,
`aLendToAnAgentNotHersNeedsTheRightToGive` in F), and an act that takes T
names the owner state and its voices (`onlyAnOwnerActChangesTheOwnerState`,
`votedAsSaid` in D). Claimed for `Table.v3`. -/
def anActStandsOnlyOnRightsSheHolds : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ i ∈ a.standsOn,
      (stands s.started s.ended i = true ∨ i ∈ draftStanding (policyFor base s a) s a) ∧
      ∀ it, find s.started i = some it →
        it.kind ≠ .row ∧ (isHeldRight it.kind = true → it.holder = a.sender.who)

/-- Law 59 (**pending, a question of this stage**: law 13 runs a part's rule
on what the sender may see, and law 36 hides from her what she may not see;
whether that seeing is read from the ids the act names or from every right
she holds is not said; here it is from the ids, as law 59's words say). "A
verdict reads her standing from those ids and nowhere else." (Law 59's "or
none where it needs one" is not carried here: a judge that takes an act which
names nothing passes this statement. See `anActStandsOnlyOnRightsSheHolds`.)
A right of hers that the act does not name changes no verdict:
starting one more ownership, permission or hand held by her, under a new id that the act
does not name and nothing hangs on, and counted to another root (so that the
count of law 43 is not what moves), leaves the verdict as it was. A lend or
release hangs on a right that is started (after neon). False on the frozen
core (proved): `maySee` reads every see right she holds, and `seatsAccount`
reads every live ownership of the lane, named or not (after neon, break 2).
Claimed for `Table.v3`. -/
def aVerdictReadsHerStandingOnlyFromTheIdsItNames : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (it : Item),
    it.holder = a.sender.who →
    (it.kind = .ownership ∨ it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release ∨
      it.kind = .hand) →
    (it.hangs = true → ∃ x ∈ s.started, it.src = some x.id) →
    it.id ∉ s.started.map (·.id) → it.id ∉ s.ended → it.id ∉ a.named →
    (∀ x ∈ s.started, x.src ≠ some it.id) →
    it.root ≠ actRoot a s.started (policyFor base s a).agents →
    judge Table.v3 base { s with started := s.started ++ [it] } a = judge Table.v3 base s a

end Machine.Laws
