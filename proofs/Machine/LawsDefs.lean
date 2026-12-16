import Machine.Statements

/-!
# Definitions for the statements of the laws

`Machine/Laws.lean` states the laws of `proofs/LAWS.md` (the third pass, "v3")
on the machine of `Machine/Core.lean`. This file holds what those statements
need and the core lacks. Nothing here changes what the judge does: every
definition reads the core, or stands beside it.

Five definitions say again, in their own words, what a function of the core
computes: `removesBySilence` (`bySilence`), `OwnerState.meetsLaws17And18`
(`lawfulState`), `State.rowsFor` and `State.limitOf` (two fields of `viewOf`),
and `takesT` (law 52's column of the table). A statement that used the core's
function would hold of a core in which that function was wrong.

Every line is a session's. `proofs/LAWS.md` is the authority.

Four things here are not in the core at all, because no verdict reads them:
the interpreter of laws 11 and 12 (`Interp`), the three states of a row put
together at read (`RowVal.over`, laws 37 and 38), a read of a past point
(`Line.rowsAt`, law 37), and the base and the lanes run together
(`Whole`, law 4).
-/

namespace Machine

/-! ## Small things -/

/-- A place is a part of a lane. -/
def Place.isPart : Place → Bool
  | .part _ => true
  | _ => false

/-- The same act, with the base point that the base gives its own acts: their
position in its line (law 7, `baseStep`). -/
def Act.atBasePoint (a : Act) (n : Nat) : Act :=
  { a with stamp := { a.stamp with base := n } }

/-- The policy that a verdict on `a` reads: the base's, at the point `a` is
judged at (laws 3, 7). -/
def policyFor (base : BaseRecord) (s : State) (a : Act) : Policy :=
  base.at (judgingPoint .v3 s a).base

/-- `P` holds of every state that is reached from `s`: in a lane, beside any
base, and in the base itself. -/
def everyStateReached (t : Table) (s : State) (P : State → Prop) : Prop :=
  (∀ (base : BaseRecord) (h : List Act), P (run t base s h).state) ∧
  (∀ (h : List Act), P (runBase t s h).1.state)

/-- The sender stands on a live ownership of her own. -/
def ownsLive (s : State) (a : Act) : Prop :=
  ∃ o ∈ s.started, o.kind = .ownership ∧ o.holder = a.sender.who ∧ o.id ∈ a.standsOn ∧
    stands s.started s.ended o.id = true

/-- The table of the third pass with the code's ceiling on a chain of lends
set to `c` (law 44). -/
def v3WithMaxChain (c : Nat) : Table := { Table.v3 with maxChain := some c }

/-! ## Where a kind sits (laws 34, 56, 57) -/

/-- The kinds that sit on a part of a lane. -/
def Kind.onAPart : Kind → Bool
  | .row | .given | .lent | .release | .hold | .rule | .limit | .setting => true
  | _ => false

/-- The pieces of the base's policy, and a hand of one. -/
def Kind.inThePolicy : Kind → Bool
  | .globalRule | .signInWay | .cap | .lendMax | .lanesBy | .hand => true
  -- edition 4 (D8): the door's pace of making lanes and its distances
  | .lanesPace | .doorDistances => true
  | _ => false

/-- The kinds that sit in one person's own record in the base. -/
def Kind.inAPersonsRecord : Kind → Bool
  | .key | .maker | .vault => true
  | _ => false

/- `Kind.endsFreely` (the things whose ending only takes away, law 19) moved
into `Core.lean` in edition 3 (C14), where `endLevel` reads it. -/

/-! ## A well-made state

What every first state of the pairs is, and what every act of the third pass
keeps (`Laws.aWellMadeStateStaysWellMade`). The statements that need more of a
state than `State.sound` ask for this. Decidable, and it mentions no judge. -/

/-- An item has the shape its kind lasts by, in the table of the third pass:
what is lent hangs on a source and sits in no slot; what lasts until it is
replaced sits in a slot; anything else does neither. -/
def Item.shaped (it : Item) : Bool :=
  match (Table.v3.entry it.kind).lasts with
  | .whileSource => it.hangs && it.src.isSome && it.slot.isNone
  | .untilReplaced => !it.hangs && it.slot.isSome
  | _ => !it.hangs && it.slot.isNone

/- `hangsOnEarlier` moved into `Core.lean` in edition 3 (C23: `State.sound`
asks it), with C2's clause (a hand lent to one's own agent hangs on its hand)
and C3's (a right to make lanes lent to one's own agent hangs on that right). -/

/-- The owner state says who owns (law 17): its seats are the live ownerships,
each held by the seat's person. A line with no owner state has no ownership. -/
def State.ownersAsSaid (s : State) : Bool :=
  let own := s.started.filter (fun it => it.kind == .ownership && !s.ended.contains it.id)
  match ownerState s.started with
  | none => own.isEmpty
  | some (_, os) =>
    own.all (fun it => os.seats.any (fun x => x.id == it.id && it.holder == .person x.person)) &&
    os.seats.all (fun x => own.any (fun it => it.id == x.id && it.holder == .person x.person))

/-- **Edition 3 (C17).** Law 18: "a person holds one ownership in a lane at a
time", asked of the begun state's owner state too. -/
def State.wellMade (s : State) : Bool :=
  s.sound && s.started.all Item.shaped && hangsOnEarlier s.started [] && oneOwnerSlot s &&
    s.ownersAsSaid &&
    (ownerState s.started).all (fun x => distinct (x.2.seats.map (·.person)))

/-- A well-made state in which no voice has been given yet. -/
def State.wellBegun (s : State) : Bool :=
  s.wellMade && s.started.all (fun it => it.kind != .voice)

/-! ## What takes T, and the voices behind an act (laws 17, 52, 53) -/

/-- The sender stands on a hand of the piece `k` of the base's policy, which
she holds (law 22). -/
def standsOnHandOf (s : State) (a : Act) (k : Kind) : Bool :=
  -- edition 3 (C2): a hand lent to her own agent is read as its hand (`handOf`)
  (stood a s.started).any (fun it => handOf it == some k)

/-- The acts that take T under the third pass. In the code (laws 17, 52): the
owner act and the close. By law 52's default list: the erasing of another's
bytes (law 47) or of another's entry in the email vault (law 48); a change to
a piece of the base's policy by someone who stands on no hand of it, and the
handing of a piece (law 22); the revoking of another's key (law 56). The act
that makes a lane says its first owner state and is not an owner act
(law 55). -/
def takesT (s : State) (a : Act) : Bool :=
  -- edition 4 (D1): the base's first owner act at deploy takes no T, as the
  -- making of a lane does not (laws 16, 23)
  (a.starts.any (fun st => st.kind == .ownerState) && !makes .v3 a s.started s.line &&
    !firstSeat (({} : SignIns).atDeploy s) a s.started) ||
  -- edition 3 (C24): the owners' leave for a new first key (law 56)
  a.starts.any (fun st =>
    st.kind == .hand || st.kind == .keyLeave ||
      (isPiece .v3 st.kind && !standsOnHandOf s a st.kind)) ||
  a.ends.any (fun e => (find s.started e).any (fun it =>
    it.kind == .lane ||
    -- after the read (B15): ending the owners' leave, which `Table.v3` ends by
    -- T (`.winning`)
    it.kind == .keyLeave ||
    ((it.kind == .hold || it.kind == .vault || it.kind == .key) && it.holder != a.sender.who) ||
    (isPiece .v3 it.kind && !standsOnHandOf s a it.kind)))

/-- The voices an act cites: the items it stands on that are voices. -/
def citedVoices (a : Act) (started : List Item) : List Item :=
  (a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)

/-- A removal by silence (law 21), said without the core's own check of one
(`bySilence`). The act ends only ownerships of owners whose time has run out
at `now`. It starts one thing, the owner state: the current one with those
seats gone, and T the lower of T and the weight of those who remain. And the
owners behind its voices win among those who remain. -/
def removesBySilence (started : List Item) (sent : List Sent) (now : Stamp) (a : Act)
    (os : OwnerState) : Prop :=
  a.ends ≠ [] ∧ a.starts.length = 1 ∧
  (∀ o ∈ a.ends, ∃ seat ∈ os.seats, seat.id = o ∧
    timedOut .v3 started sent os.timer now seat.person = true) ∧
  startsState a = some { os with
    seats := os.seats.filter (fun seat => !a.ends.contains seat.id),
    T := min os.T (((os.seats.filter (fun seat => !a.ends.contains seat.id)).map
      (·.weight)).foldl (· + ·) 0) } ∧
  (os.family.silence (os.personsOf a.ends)).wins (votersOf a started) = true

/-- The act is a removal by silence in the state `s`, at the point `now`. -/
def isRemovalBySilence (s : State) (now : Stamp) (a : Act) : Prop :=
  ∃ x os, ownerState s.started = some (x, os) ∧ removesBySilence s.started s.sent now a os

/-- Laws 17 and 18 on an owner state, said without the core's own check
(`lawfulState`): T is at least 1 and the owners can reach it; every weight is
at least 1; with two owners or more no one weight reaches T; and a person
holds one seat. -/
def OwnerState.meetsLaws17And18 (os : OwnerState) : Bool :=
  decide (1 ≤ os.T) && os.seats.all (fun seat => decide (1 ≤ seat.weight)) &&
  decide (os.T ≤ (os.seats.map (·.weight)).foldl (· + ·) 0) &&
  (decide (os.seats.length < 2) || os.seats.all (fun seat => decide (seat.weight < os.T))) &&
  distinct (os.seats.map (·.person))

/-- Law 53, for one act on one line, with the line's record: the act passes in
the one way. Each voice it cites is live, agrees to this act's content, and
was given under the owner state that is current. Its owner holds a seat of
that state, and she herself sent the voice: the record holds a taken act of
hers that started it. And the owners behind the voices win, or the act is a
removal by silence and they reach the lower number of law 21. -/
def backedByTheirOwners (l : Line) (now : Stamp) (a : Act) : Prop :=
  ∃ x os, ownerState l.state.started = some (x, os) ∧
    (∀ v ∈ citedVoices a l.state.started,
      stands l.state.started l.state.ended v.id = true ∧
      v.payload = .names (contentOf a) (some x) ∧
      ∃ seat ∈ os.seats, v.src = some seat.id ∧ v.holder = .person seat.person ∧
        ∃ j ∈ l.record, j.verdict = .taken ∧ j.act.sender.who = .person seat.person ∧
          ∃ st ∈ j.act.starts, st.kind = .voice ∧ st.id = v.id) ∧
    (os.family.wins (votersOf a l.state.started) = true ∨
      removesBySilence l.state.started l.state.sent now a os)

/-- `P` holds of every act that arrives at every line that is reached from a
well-begun state: at a lane, beside any base, and at the base itself, which
gives the act its own position as its base point (law 7). `P` is given the
base record that the line reads, the line, and the act. -/
def inEveryLine (P : BaseRecord → Line → Act → Prop) : Prop :=
  ∀ s : State, s.wellBegun = true →
    (∀ (base : BaseRecord) (h : List Act) (a : Act), P base (run .v3 base s h) a) ∧
    (∀ (h : List Act) (a : Act),
      P (runBase .v3 s h).2 (runBase .v3 s h).1 (a.atBasePoint (runBase .v3 s h).2.length))

/-- A winning family is monotone: a set that holds a winning set wins. The
weighted family of law 17 is. -/
def Family.Monotone (F : Family) : Prop :=
  ∀ S S' : List Nat, (∀ o ∈ S, o ∈ S') → F.wins S = true → F.wins S' = true

/-! ## The persons a verdict reads (law 3) -/

/-- The persons an act names: its sender, if she is a person; each person it
starts an ownership for; each person who holds a seat of an owner state it
says. -/
def Act.persons (a : Act) : List Nat :=
  (match a.sender.who with
   | .person p => [p]
   | _ => []) ++
  a.starts.filterMap (fun st =>
    if st.kind == .ownership then
      (match st.holder with
       | .person p => some p
       | _ => none)
    else none) ++
  (statesOf a).flatMap (fun os => os.seats.map (·.person))

/-- The agents an act names (law 3, "for an agent, whose agent it is"): its
sender, if it is an agent, and each agent it starts something for (a lend to
an agent, law 60). **(Edition 4, D15, K335)** Moved here from A's statements
(`Laws/A_Record.lean`), unchanged. -/
def Act.agentsNamed (a : Act) : List AgentId :=
  (match a.sender.who with
   | .agent n => [n]
   | _ => []) ++
  a.starts.filterMap (fun st =>
    match st.holder with
    | .agent n => some n
    | _ => none)

/-- Where law 3 lets a verdict on `a` in the state `s` read the rights to make
lanes its sender holds: off a part ("signs or is named on the fixed path"),
and for a sender who is not a person, only in a lane it made while the lane
is a draft (law 55: "an agent in a lane it made while the lane is a draft …
its lend in the base"), that is, a lane whose first owner state is the
sender's own, or a lane not yet made (its making act, law 55).
**(Edition 4, D15)** Moved here from A's statements, unchanged. -/
def Act.readsItsMakers (s : State) (a : Act) : Bool :=
  !a.place.isPart ||
    (!a.sender.who.isPerson &&
      (s.started.filter (fun it => it.kind == .ownerState)).head?.all
        (fun it => it.holder == a.sender.who))

/-- Two policies agree on what law 3 lets a verdict on `a` in the state `s`
read of the base: the policy itself (the sign-in ways, the longest chain of
lends, the cap, the global rules, who may make a lane); for each person the
act names, unless it is on a part, her sign-in standing, her keys and the
rights to make lanes that end at her; for each agent the act names, whose
agent it is (law 60); and the rights to make lanes its sender holds, only
where law 3 names them (`Act.readsItsMakers`).

**(Edition 4, D15, K335)** Edition 3's `sameFor` took the persons only and
asked the whole record of agents to agree (K275's mend, wider than law 3): a
base that adds agent ⟨3, 9⟩ failed it though the lend to ⟨4, 9⟩ gets the same
verdict. It now takes the state and the act, and is A's `sameByLaw3` (run 4,
after its stage 3 remend and neon's break 12), moved here. -/
def Policy.sameFor (s : State) (a : Act) (x y : Policy) : Prop :=
  x.ways = y.ways ∧ x.maxLends = y.maxLends ∧ x.cap = y.cap ∧ x.globalRules = y.globalRules ∧
  x.lanesByRight = y.lanesByRight ∧
  (∀ p ∈ (if a.place.isPart then [] else a.persons),
    x.signedIn.contains p = y.signedIn.contains p ∧
    x.keys.filter (fun k => k.1 == p) = y.keys.filter (fun k => k.1 == p) ∧
    x.makers.filter (fun m => m.2.2 == p) = y.makers.filter (fun m => m.2.2 == p)) ∧
  (∀ n ∈ Act.agentsNamed a, x.agents.filter (fun m => m.1 == n) = y.agents.filter (fun m => m.1 == n)) ∧
  (Act.readsItsMakers s a = true →
    x.makers.filter (fun m => m.2.1 == a.sender.who) = y.makers.filter (fun m => m.2.1 == a.sender.who))

instance (s : State) (a : Act) (x y : Policy) : Decidable (Policy.sameFor s a x y) := by
  unfold Policy.sameFor; infer_instance

/-! ## The base and the lanes together (law 4)

`Store.run` runs several lanes beside a base that stands still. Here the base
moves too. An act that the core's runner sends for a stored reaction is an act
of the lane it lands in, and it comes in that lane's own order. -/

/-- One act arrives: at the base, or at the lane `n`. -/
inductive Arrival where
  | base (a : Act)
  | lane (n : Nat) (a : Act)
deriving DecidableEq, Repr

def Arrival.baseAct? : Arrival → Option Act
  | .base a => some a
  | .lane _ _ => none

def Arrival.laneAct? (n : Nat) : Arrival → Option Act
  | .base _ => none
  | .lane m a => if m == n then some a else none

/-- The base, with its record, and the lanes. -/
structure Whole where
  base : Line × BaseRecord
  lanes : Store
deriving DecidableEq, Repr

/-- One arrival. A lane reads the base's record as it stands when the act
arrives. -/
def Whole.step (t : Table) (w : Whole) : Arrival → Whole
  | .base a => { w with base := baseStep t w.base a }
  | .lane n a => { w with lanes := Store.step t w.base.2 w.lanes (n, a) }

def Whole.run (t : Table) (w : Whole) (h : List Arrival) : Whole :=
  h.foldl (Whole.step t) w

/-- Law 5: "It stamps only a base point that exists." Every act that arrives
at a lane finds, in the base's record as it then stands, the base point it is
judged at. -/
def Whole.pointsExist (t : Table) (w : Whole) : List Arrival → Bool
  | [] => true
  | x :: rest =>
    (match x with
     | .lane n a =>
       (w.lanes.line n).all (fun l => decide ((judgingPoint t l.state a).base < w.base.2.length))
     | .base _ => true) &&
    Whole.pointsExist t (w.step t x) rest

/-! ## Reading (laws 35, 37, 38)

No verdict reads any of this. -/

/-- One row over another (law 38). `inherit` shows what lies below it. A value
and `hide` show themselves. -/
def RowVal.over (x y : RowVal) : RowVal :=
  match x with
  | .inherit => y
  | _ => x

/-- Layers put together at read (law 37), the top one first. -/
def readLayers (rows : List RowVal) : RowVal :=
  rows.foldr RowVal.over .inherit

/-- What a read shows: a value, or nothing. -/
def RowVal.shown : RowVal → Option Nat
  | .value n => some n
  | _ => none

/-- A read through layers that checks see at every hop (law 37). `layers` is
the stack, the top first: for each layer, whether the reader may see it now,
and the row it holds for the cell. A layer she may not see is not served: its
row is not read, and `unseen` stands in its place. The law does not say what
stands there: `hide` stops the read at that layer, `inherit` skips it. -/
def readThrough (unseen : RowVal) (layers : List (Bool × RowVal)) : RowVal :=
  readLayers (layers.map (fun x => if x.1 then x.2 else unseen))

/-- What a rule is given of the act's part (laws 13, 59): the part's rows
where a right that the act names, and its sender holds, sees the part, and
nothing otherwise. "What the act's sender may see" is read, as every part of a
verdict is, from the ids the act names and nowhere else (law 59, the core's
C4): a see right she holds and does not name gives a rule nothing. It is what
the core's `viewOf` gives the refusers as `rows`, said here so that a
statement about rules does not lean on `viewOf`.

**(Edition 4, D15, K333)** Edition 3's `rowsFor` took the sender and the
place and asked every see right she holds (`maySee`), which C4 made false of
`viewOf`. It now takes the act, and is C's `StoredCode.rowsNamed`, moved
here. -/
def State.rowsFor (s : State) (a : Act) : Option (List Item) :=
  if (stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart) then
    some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
  else none

/-- The limit that was set last in a place (law 50), read from the line. -/
def State.limitOf (s : State) (pl : Place) : Option Nat :=
  (s.started.filter (fun it => it.kind == .limit && it.place == pl)).getLast?.bind numOf

/-- A read of a past point (law 37): the rows of the line as it stood when it
had started `k` things, served to `p` as she stands now. What was started only
grows, so its first `k` things are that past point. -/
def Line.rowsAt (l : Line) (p k : Nat) : List Item :=
  (l.state.started.take k).filter (fun it =>
    it.kind == .row && maySee l.state (.person p) it.place)

/-! ## What a line shows a person (non-interference)

Laws 7, 13, 35, 36, 39, 40, 43, 45 and 46 together say that what others write
into a part that a person may not see does not reach her. `Line.alikeFor` says
when two lines differ only in that. -/

/-- The ids an act names: what it ends, what it stands on, and for each thing
it starts its id, the id it comes from and the row it replaces. -/
def Act.named (a : Act) : List Id :=
  a.ends ++ a.standsOn ++
    a.starts.flatMap (fun st => st.id :: st.src.toList ++ st.replaces.toList)

/-- Another's write into a part that `p` may not see now: a row that is not
counted to her (law 43), or a hold on bytes that are not hers (law 47). -/
def State.hides (s : State) (p : Nat) (it : Item) : Bool :=
  it.place.isPart && !maySee s (.person p) it.place &&
    -- edition 3 (C12, K268): the party the record counted the row to
    ((it.kind == .row && it.root != .person p) ||
      (it.kind == .hold && it.holder != .person p))

/-- An act names nothing that the state hides from `p`. The core's ids of
items are plain numbers: an act can name an id of a part its sender may not
see, and its verdict then tells her whether that id is started there. -/
def State.namesNothingHidden (s : State) (p : Nat) (a : Act) : Bool :=
  a.named.all (fun i => !s.started.any (fun it => it.id == i && s.hides p it))

/-- Two lines differ only in what others wrote into parts that `p` may not
see, and in the clocks of those parts. They hold the same things but for
those writes, in the same order; the same ends but for the ends of those
writes; the same clock for every place but a part she may not see; and she
reads the same receipts. -/
def Line.alikeFor (p : Nat) (l₁ l₂ : Line) : Bool :=
  l₁.state.started.filter (fun it => !l₁.state.hides p it) ==
    l₂.state.started.filter (fun it => !l₂.state.hides p it) &&
  l₁.state.ended.filter (fun i =>
      !l₁.state.started.any (fun it => it.id == i && l₁.state.hides p it)) ==
    l₂.state.ended.filter (fun i =>
      !l₂.state.started.any (fun it => it.id == i && l₂.state.hides p it)) &&
  (l₁.state.reached ++ l₂.state.reached).all (fun r =>
    (r.1.isPart && !maySee l₁.state (.person p) r.1) ||
      reachedOf l₁.state r.1 == reachedOf l₂.state r.1) &&
  (l₁.seenBy p).receipts == (l₂.seenBy p).receipts

/-- What the acts that the record counts to `root` have started in the place
`pl`: rows, and rights given or lent (laws 19, 43). -/
def Line.countedTo (l : Line) (root : Party) (pl : Place) : Nat :=
  ((l.record.filter (fun j => j.verdict == .taken && j.root == root && j.act.place == pl)).map
    -- edition 3 (C13): one list of what a limit counts, a release among it
    (fun j => (j.act.starts.filter (fun st => st.kind.counted)).length)).foldl (· + ·) 0

/-- The same act, with its `:based-on` set to `m` (law 39, sixth pass: one map
per act, from an id to a whole number, outside what the act says; edition 4,
D5). -/
def Act.withBasedOn (a : Act) (m : List (Id × Nat)) : Act :=
  { a with basedOn := m }

/-! ## The interpreter (laws 11, 12)

The core holds no interpreter: its stored rules are a closed list of four
forms (`Rule`). Laws 11 and 12 speak of one small interpreter with a fixed set
of operations, each with a bounded cost, and `LAWS.md` section L leaves the
exact operations open. So the interpreter here is over any set of operations.
Nothing is said of which there are. -/

namespace Interp

/-- A cost in steps and bytes (law 11). -/
structure Cost where
  steps : Nat
  bytes : Nat
deriving DecidableEq, Repr

def Cost.add (a b : Cost) : Cost := ⟨a.steps + b.steps, a.bytes + b.bytes⟩

/-- `a` is within `b`, in steps and in bytes. -/
def Cost.within (a b : Cost) : Bool :=
  decide (a.steps ≤ b.steps) && decide (a.bytes ≤ b.bytes)

/-- What an operation leaves: go on at an instruction, or end with a value. -/
inductive Next (ν : Type) where
  | goto (pc : Nat)
  | done (v : ν)
deriving DecidableEq, Repr

/-- A set of operations (law 11). `σ` is what the interpreter holds while it
runs, and `ν` is a value it ends with. The meaning of an operation is a
function of what the interpreter holds and of nothing else: it does no I/O.
Its cost is one number of steps and one of bytes, whatever it is run on: that
is the bound. -/
structure Ops (σ ν : Type) where
  Op : Type
  run : Op → σ → σ × Next ν
  cost : Op → Cost

/-- How a run stands: it is at an instruction; it has ended with a value; the
next operation does not fit the budget; or there is no instruction where it
stands. -/
inductive Status (σ ν : Type) where
  | running (pc : Nat) (mem : σ) (spent : Cost)
  | done (v : ν) (spent : Cost)
  | over (spent : Cost)
  | stuck (spent : Cost)
deriving DecidableEq, Repr

def Status.spent {σ ν : Type} : Status σ ν → Cost
  | .running _ _ c => c
  | .done _ c => c
  | .over c => c
  | .stuck c => c

/-- The run has ended. -/
def Status.ended {σ ν : Type} : Status σ ν → Bool
  | .running _ _ _ => false
  | _ => true

/-- One operation. Its cost is charged before it runs: an operation that does
not fit the budget is not run. -/
def step {σ ν : Type} (ops : Ops σ ν) (code : List ops.Op) (budget : Cost) :
    Status σ ν → Status σ ν
  | .running pc mem spent =>
    (match code[pc]? with
     | none => .stuck spent
     | some op =>
       if (spent.add (ops.cost op)).within budget then
         (match ops.run op mem with
          | (mem', .goto pc') => .running pc' mem' (spent.add (ops.cost op))
          | (_, .done v) => .done v (spent.add (ops.cost op)))
       else .over spent)
  | s => s

/-- A run of at most `n` operations. -/
def runFor {σ ν : Type} (ops : Ops σ ν) (code : List ops.Op) (budget : Cost) :
    Nat → Status σ ν → Status σ ν
  | 0, s => s
  | n + 1, s => runFor ops code budget n (step ops code budget s)

/-- A run begins at the first instruction, with nothing spent. -/
def start {σ ν : Type} (input : σ) : Status σ ν := .running 0 input ⟨0, 0⟩

end Interp

end Machine
