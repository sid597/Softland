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

/-- The kinds a lane limit counts (laws 19, 43): ordinary writes into a part,
and the giving of permissions, given or lent, a release among them (a release
is lent, law 45). -/
def countedKind (k : Kind) : Bool :=
  k == .row || k == .given || k == .lent || k == .release

/-- The root person an act is counted to, in law 43's words: a person herself;
an agent, the person the base says it is (law 60); otherwise (a run, a stored
reaction, an agent of whom the base says nothing: **pending section L**) the
top of the chain of the lend it writes under, the `src` of the first counted
thing it starts. Not the core's `actRoot`, which takes the first thing the
sender stands on, a lend on another part included. -/
def lawRoot (a : Act) (started : List Item) (agents : List (AgentId × Nat)) : Party :=
  match a.sender.who, agents.find? (fun x => a.sender.who == .agent x.1) with
  | .person p, _ => .person p
  | .agent _, some (_, p) => .person p
  | w, _ =>
    match (a.starts.find? (fun st => countedKind st.kind)).bind (·.src) with
    | some i => (rootHolder started (started.length + 1) i).getD w
    | none => w

/-- What the line holds counted to `root` in the place `pl`. -/
def heldCount (s : State) (pl : Place) (root : Party) : Nat :=
  (s.started.filter (fun it => it.place == pl && countedKind it.kind && it.root == root)).length

/-- Laws 43, 44 (**pending section L**: "finer counts", and "the mechanisms
for laws 43 and 44"). "One count applies to every party … What a person's
agents, runs and stored reactions do counts against her … per part. For an
agent she is the person whose agent it is (law 60) …; for a run or a stored
reaction, the person at the root of its lend"; "no shared pool exists that one
party can drain for the others".

With the root `lawRoot` at the act's judging point:
1. an act the line takes in a part (a limit is per part, law 19) that starts
   a counted thing has the count held to
   its root in that part (the state the line began in included), with what it
   starts, within the limit in force;
2. an act the line refuses by the limit has that count, with what it starts,
   over the limit in force: what is counted to another root never refuses it
   (law 44's "no shared pool");
3. what a taken act starts of the counted kinds is counted to that root.

**False of the core as it stands**, twice: `countFor` counts no release, though
a release is a permission lent (laws 19, 45); and the core counts to
`actRoot`, the root of the first thing the sender stands on, so an agent
writing on A's lend while naming B's lend on another part is counted to B and
fills B's count (`hDrain` in `LawsPairs/H_Reactions.lean`). Stated for
`Table.v3`. -/
def oneCountAppliesToEveryParty : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act),
    let l := run Table.v3 base s h
    let agents := (base.at (judgingPoint Table.v3 l.state a).base).agents
    let root := lawRoot a l.state.started agents
    let k := (a.starts.filter (fun st => countedKind st.kind)).length
    let inForce := limitInForce (viewOf Table.v3 l.state a agents).limit
      (policyFor base l.state a).cap
    (l.answer Table.v3 base a = .judged .taken →
      (∀ n, a.place.isPart = true → 0 < k → inForce = some n →
        heldCount l.state a.place root + k ≤ n) ∧
      ((l.step Table.v3 base a).state.started.drop l.state.started.length).all
        (fun it => !countedKind it.kind || it.root == root) = true) ∧
    (l.answer Table.v3 base a = .judged (.refused .limit) →
      ∃ n, inForce = some n ∧ n < heldCount l.state a.place root + k)

/-- Law 44 (**pending section L**: "the mechanisms for laws 43 and 44"; the
ceiling in `Table.v3` is a session's). "A chain of lends has a maximum length
too: its number is data in the base's policy, under a ceiling in the code."
Whatever the ceiling is, an act that is taken and lends a right, a release
among them, makes a chain of lends no longer than the ceiling, and no longer
than the number in the base's policy at the point the act is judged at, where
the policy holds one. Claimed for the table of the third pass with every
ceiling.

**False of the core as it stands** (break of stage 2, checked in Lean): the
core holds a lend of a right against the maximum and a lend of a piece (a
hand lent to one's own agent) against nothing; with the maximum at 0 such a
lend is taken. The law covers every lend: the core's to mend (edition 3). -/
def aChainOfLendsHasAMaximum : Prop :=
  ∀ (c : Nat) (base : BaseRecord) (s : State) (a : Act),
    judge (v3WithMaxChain c) base s a = .taken →
    ∀ st ∈ a.starts, (st.kind = .lent ∨ st.kind = .release) →
      ∃ it ∈ s.started, st.src = some it.id ∧
        chainLength s.started it.id + 1 ≤ c ∧
        ∀ n, (policyFor base s a).maxLends = some n → chainLength s.started it.id + 1 ≤ n

/-- Laws 42, 45 (fourth pass, Q7, forced). "Stored code run by the core writes
only into the part it read, and only inside its lane. Writing to another part
… needs a release from a person who may see the source; a write into another
lane goes as an intent … The release is lent, and ends when the see it was
lent from ends."

An act with a cause that the line takes is a stored reaction's; its cause sat
in this lane (a cause in another lane is never taken: such a write goes as an
intent, law 15); and the act sits in the place of its cause, or its sender
stands on a release that she holds, that is live, that hangs (is lent), that a
person gave who may see that part now, that is from a see on it, and whose
source right still gives see on it after every narrowing (law 45: the release
"ends when the see it was lent from ends"). The line holds
the cause, taken, in that part. The state the line began in is asked to hold
only releases that hang and that a person gave, as the core asks of a release
it starts (`payloadOk`): the core does not read either when the release is
stood on.

The core holds no record of what a reaction read: the part of its cause is
the part it read. Claimed for `Table.v3`.

**False of the core as it stands** (neon, run 3, checked in Lean): `released`
reads the release's own payload only, so after the giver's source right is
narrowed to no see, the reaction still writes into another part on it
(`hExfil` in `LawsPairs/H_Reactions.lean`). -/
def storedCodeWritesOnlyWhereItsCauseSat : Prop :=
  ∀ (base : BaseRecord) (s : State) (h : List Act) (a : Act) (c : Cause),
    let l := run Table.v3 base s h
    (∀ it ∈ s.started, it.kind = .release →
      it.hangs = true ∧ ∃ p, it.giver = some (.person p)) →
    a.cause = some c →
    l.answer Table.v3 base a = .judged .taken →
    a.sender.who.isReaction = true ∧
    ∃ pl, c.place = some pl ∧
      (∃ j, l.held c.act = some j ∧ j.verdict = .taken ∧ j.act.place = pl) ∧
      (a.place = pl ∨
        ∃ it ∈ l.state.started, it.id ∈ a.standsOn ∧ it.holder = a.sender.who ∧
          it.kind = .release ∧ it.hangs = true ∧
          stands l.state.started l.state.ended it.id = true ∧
          (∃ p, it.giver = some (.person p) ∧ maySee l.state (.person p) pl = true) ∧
          (∃ j x r', it.src = some j ∧ find l.state.started j = some x ∧
            rightNow l.state.started x pl = some r' ∧ r'.see = true) ∧
          ∃ r : Right, it.payload = .body (.right r) ∧ r.see = true ∧ pl = .part r.part)

end Machine.Laws
