import Lanes.Rule9

/-!
# Lanes under lanes: the model and the new judge (brief A, part A1)

The specification is `proposal/LANES-UNDER-LANES.md` ("the page"), as amended
after A1. Every line here is a session's. The page, and `proofs/LAWS.md` where
the page does not change it, are the authority. Nothing here changes
`Machine/`: the new judge is built on the core's `judge`, read through rule 9's
one added case (`Lanes/Rule9.lean`). The flat case is proved to be today's
judge (`Lanes/Flat.lean`). The statements of theorems 2 to 12 and of rule 1's
maker check are in `Lanes/Statements.lean`.

Mended after the two checks of the statements (`S-check-read.md`,
`S-check-break.md`); `A-report.md` says which finding each mend answers.

## What is modelled

- A lane has facts on its fixed path (`LaneFacts`): its parents, the parents
  and the rights it was made on, its level, its parents-epoch, whether it is
  made, the children it has dropped, the cap it sets beneath it, and its door.
- An act arrives at the door its lane's `:depot` picks. The door stamps four
  things (`Stamps`). The base point is no longer a stamp: stage 1 reads the
  root policy.
- Stage 1 reads, each in a step of its own: the lane's parents-epoch, each
  ancestor once (`AncReading`), and the policy copy on the lane's task
  (`PolicyReading`). Of an ancestor it reads the standing items the act names
  and those they hang on, each with the right it gives there now. Then the
  record lands in the lane's log (`LRecord`).
- Stage 2, the judge, reads the lane's own state and the record, and nothing
  else (`LLine.step`). When the lane's epoch has moved, the record is not
  judged and its id is not used (rule 4). Otherwise it is today's judge, with
  rule 9's lend (`judge9`), given:
  - a base record made from the record's policy reading and from the lane's
    one more table: for each place, the policy reading it has reached
    (`LLine.baseFor`, `LLine.pols`; law 7);
  - the policy with the lowest cap of the ancestors in force, whose agent an
    agent is by its id (rule 9), and, in a lane made under parents, no right of
    the base's to make lanes (rule 8); its making act reads the rights it names
    in its parents in their place (rule 1, ruling 5) (`LLine.policyFor`);
  - its own state, with the items read at the ancestors added
    (`LLine.injected`): a `[:beneath]` permission of an ancestor reached by a
    path no parent has dropped becomes the same permission on the act's part,
    lent or given as it is, with its chain of lends; the right to make lanes
    the lane was made on, read at a parent in `:made-on` that is still its
    parent, gives its agent see and write (rule 8).
  Before that it refuses: in the code's name a stamp of an agent with no pick,
  a reading that names an ancestor twice or holds one id twice, a making act
  that does not carry the make op or the other way round, a reading that misses
  an ancestor, an act that ends what lives in an ancestor; with `close` an act
  that does not only take away, under a closed ancestor in force (call d); with
  `policy` a making act whose maker does not name a right to make lanes it
  holds in each parent (rule 1).
- A tree act (leave, drop, cap, door) starts and ends nothing in the core. It
  is judged here: a person sends it on the lane's fixed path, as today's core
  checks any sender (`Backed`), and the op is what the voices it stands on
  agree to. A leave takes the owners (T, as an owner act; rule 7, call e) and
  asks no ancestor; a drop, a cap and a door take one owner, as a limit and a
  setting do today.
- The system (`Sys`, `Ev`): doors, stage 1's steps, the logs and stage 2, as
  events in any order. An act may land twice; any act may land before any
  other. What a read at stage 1 returns is a parameter of its event, so that
  each assumption on the machine (`M1`, `M2`) is a hypothesis of the theorem
  that needs it, by its name on the page.

## Two devices of the model

The core has no cover `[:beneath]`, no right to make lanes that sits in a lane
(law 55 puts it in the base), and no kind of item for a tree op. So that
today's core can give, lend, narrow and end the first two, the model writes
each as a right on a part number set aside (`beneathPart`, `makerPart`); an
ownership gives every right on them, as on every part (law 28). A tree op is
written, for what voices agree to and for law 54's digest, as one start of a
setting on the fixed path (`opStart`). A2, or the build, replaces the devices
with the shapes Sid freezes.
-/

namespace Lanes

open Machine

/-! ## Ids, doors, stamps -/

/-- A lane's id. The model has no hash: a number. -/
abbrev LaneId := Nat

/-- The two doors (rule 10). `:depot` picks one per lane. -/
inductive Door where
  | fast
  | slow
deriving DecidableEq, Repr, Inhabited

/-- `:signed-in` as the page has it: who (here, which kind of party), the
verifier, the person, and the pick when the sender is an agent or a run. -/
structure SignedIn where
  who : Party
  verifier : Nat := 0
  person : Nat
  pick : Option Nat := none
deriving DecidableEq, Repr

/-- The stamp says what the page says it holds: the pick, when the sender is
an agent. -/
def SignedIn.whole (si : SignedIn) : Bool :=
  match si.who with
  | .agent _ => si.pick.isSome
  | _ => true

/-- Rule 9: the sender is the hash of the stamp's person and pick. A person is
`person p`; an agent or a run is the agent whose id is made from the stamp's
person and pick (law 60's id, `AgentId`). Any other party is as stamped. A
stamp that is not whole is refused before this is read. -/
def SignedIn.sender (si : SignedIn) : Party :=
  match si.who with
  | .person _ => .person si.person
  | .agent _ => .agent ⟨si.person, si.pick.getD 0⟩
  | w => w

/-- The door's four stamps. The base point is not one of them. -/
structure Stamps where
  actId : ActId
  doorTime : Nat := 0
  edition : Nat := 0
  signedIn : SignedIn
deriving DecidableEq, Repr

/-! ## What stage 1 reads -/

/-- A right to make lanes as the making act reads it in a parent: its id, its
holder, and the person it is for. The same shape as `Policy.makers`. -/
abbrev MakerRight := Id × Party × Nat

/-- What stage 1 reads of one ancestor (the page's `:ancestors` entry).
`dropped` is the page's list of the children it has dropped, here whole (the
page keeps those among the lanes of this walk; the answers are the same).
`items` is the page's `:items`: the standing items that live there that the
act names, and those they hang on, each with the right it gives there now
(narrowed, and capped by what it is lent from). -/
structure AncReading where
  lane : LaneId
  /-- `:at`: how many records of the ancestor's log its stage 2 had judged. -/
  pos : Nat
  made : Bool
  closed : Bool
  dropped : List LaneId
  level : Nat
  parents : List LaneId
  cap : Option Nat
  items : List Item
deriving DecidableEq, Repr

/-- The root policy as read on the lane's own task: its version and values. -/
structure PolicyReading where
  pos : Nat
  values : Policy
deriving DecidableEq, Repr

/-- `:reading`. Each part was read at its own moment. -/
structure Reading where
  /-- The lane's parents-epoch when stage 1 began. -/
  epoch : Nat
  policy : PolicyReading
  ancestors : List AncReading := []
deriving DecidableEq, Repr

/-- What an act does to the facts of the lane tree, beside what it does in the
core. `make`: the making act names its parents (rule 1). `leave`: the owners
remove a parent (rule 7). `drop`: a parent drops a child by naming it
(rule 7). `setCap`: the cap a lane sets beneath it (rule 5). `setDepot`: the
door (rule 10). No op adds a parent (call b). -/
inductive TreeOp where
  | none
  | make (parents : List LaneId)
  | leave (parent : LaneId)
  | drop (child : LaneId)
  | setCap (cap : Option Nat)
  | setDepot (d : Door)
deriving DecidableEq, Repr

def TreeOp.isMake : TreeOp → Bool
  | .make _ => true
  | _ => false

/-- The ops that are acts of their own on the lane's fixed path: they start and
end nothing in the core. -/
def TreeOp.isTreeAct : TreeOp → Bool
  | .leave _ | .drop _ | .setCap _ | .setDepot _ => true
  | _ => false

/-- The level of a tree act (law 20): a drop only takes away (the parent's
grants; its limits stay, `walk`); a leave lifts the parent's limits, and a cap
or a door is a setting, so they are at level 1. -/
def TreeOp.level : TreeOp → Nat
  | .drop _ => 0
  | _ => 1

def TreeOp.code : TreeOp → List Nat
  | .none => [0]
  | .make ps => 1 :: ps
  | .leave p => [2, p]
  | .drop c => [3, c]
  | .setCap c => [4] ++ (match c with
                         | Option.some n => [1, n]
                         | Option.none => [0])
  | .setDepot d => [5, match d with
                       | .fast => 0
                       | .slow => 1]

/-- The device for an op in what was sent: one start of a setting on the fixed
path whose body is the op's code. Never started in a state. -/
def opStart (op : TreeOp) : Start :=
  { id := ⟨.picked .system 0 0, 0⟩, kind := .setting, holder := .system,
    payload := .body (.voiceFor ⟨op.code⟩ Option.none) }

/-- What an op adds to what was sent: nothing for an act with no op or a
making act with no parents, which are today's acts. -/
def opStarts : TreeOp → List Start
  | .none => []
  | .make [] => []
  | op => [opStart op]

/-- A record of the lane log: the act as sent, its tree op, the four stamps,
her signature where one rides (the key it signs with), and what stage 1 read.
`job` is where the act sits in the door's depot: the model's name for one
arrival, so that a statement can say which arrival a record is of. -/
structure LRecord where
  job : Nat
  act : Act
  op : TreeOp := .none
  stamps : Stamps
  signature : Option Nat := none
  reading : Reading
deriving DecidableEq, Repr

/-- The act as today's core sees it: the id and the sign-in outcome as the door
stamped them, the sender made from the stamp's person and pick (rule 9), and,
in place of the base point a door stamped, the version of the policy stage 1
read (ruling 1: "the store takes the policy reading, not the door"). -/
def LRecord.coreAct (r : LRecord) : Act :=
  { r.act with
    id := r.stamps.actId,
    sender := { r.act.sender with
                who := r.stamps.signedIn.sender,
                verifier := r.stamps.signedIn.verifier,
                key := r.signature },
    stamp := { base := r.reading.policy.pos, edition := r.stamps.edition,
               time := r.stamps.doorTime } }

/-- What was sent, op included: law 54's id and digest are of this, and the
voices of a tree act agree to it. Today's act when it has no op. -/
def LRecord.sentAct (r : LRecord) : Act :=
  match opStarts r.op with
  | [] => r.coreAct
  | xs => { r.coreAct with starts := r.coreAct.starts ++ xs }

/-- The act makes a lane: it starts the lane's "open" (law 55). -/
def LRecord.startsLane (r : LRecord) : Bool :=
  r.act.starts.any (·.kind == .lane)

/-- The record's reading of one lane. -/
def LRecord.entry (r : LRecord) (p : LaneId) : Option AncReading :=
  r.reading.ancestors.find? (·.lane == p)

/-- Every id the record read at an ancestor. -/
def LRecord.readIds (r : LRecord) : List Id :=
  r.reading.ancestors.flatMap (fun e => e.items.map (·.id))

/-! ## A lane -/

/-- The facts of the lane tree on a lane's fixed path. -/
structure LaneFacts where
  made : Bool := false
  parents : List LaneId := []
  /-- The parents named at making, never changed: where the right the lane
  was made on sits (rule 8). Empty for a lane made under the root alone. -/
  madeOn : List LaneId := []
  /-- The ids the making act named in its parents as its rights to make lanes:
  "the right it made the lane on" (rule 8). The page keeps them in the making
  act, which is in the lane's own record; the model copies them here. -/
  madeWith : List Id := []
  /-- Written by the judge at making, never changed. 0 before making. -/
  level : Nat := 0
  /-- How many times `parents` has changed: a making act that names parents,
  and each leave. -/
  epoch : Nat := 0
  /-- The children this lane has dropped, each named. It keeps no list of its
  children. -/
  dropped : List LaneId := []
  /-- The cap this lane sets on every lane beneath it. -/
  cap : Option Nat := none
  depot : Door := .fast
deriving DecidableEq, Repr

/-- A lane as stage 2 keeps it: today's line (its state and the record of
every act it judged), the facts of the tree, the one more table (for each
place, the policy reading it has reached), and how many records of its log it
has judged (`pos`, what an ancestor's `:at` names). -/
structure LLine where
  id : LaneId
  line : Line
  facts : LaneFacts := {}
  pols : List (Place × PolicyReading) := []
  pos : Nat := 0
deriving DecidableEq, Repr

/-- A lane before any act: today's empty state, saying which lane it is. -/
def LLine.empty (L : LaneId) : LLine :=
  { id := L, line := ⟨{ line := .lane L }, []⟩ }

/-! ## The ancestors in force -/

/-- The ancestors in force, found by following parents from `child` through the
reading, each with whether it gives: whether a path reaches it on which no
parent has dropped its child. Limits come from every ancestor in force; grants
only from those that give (rule 5; a drop takes the parent's grants, and the
page lifts only a leave's limits, call e). `none` when the reading misses a
parent it has to follow, or when the fuel runs out with parents left (a loop
in the readings). -/
def walk (anc : List AncReading) : Nat → LaneId → Bool → List LaneId →
    Option (List (AncReading × Bool))
  | 0, _, _, ps => if ps.isEmpty then some [] else none
  | fuel + 1, child, live, ps =>
    ps.foldl (fun acc p => acc.bind (fun xs =>
      match anc.find? (·.lane == p) with
      | none => none
      | some e =>
        let live' := live && !e.dropped.contains child
        (walk anc fuel p live' e.parents).map (fun ys => xs ++ (e, live') :: ys))) (some [])

/-- Each ancestor once (rule 3), giving if any path to it gives. -/
def merge (xs : List (AncReading × Bool)) : List (AncReading × Bool) :=
  xs.foldl (fun acc x =>
    if acc.any (·.1.lane == x.1.lane) then
      acc.map (fun y => if y.1.lane == x.1.lane then (y.1, y.2 || x.2) else y)
    else acc ++ [x]) []

/-- The parents the record is judged under: those its making act names in a
lane not made yet, else the lane's. -/
def LLine.parentsFor (ll : LLine) (r : LRecord) : List LaneId :=
  match r.op with
  | .make ps => if ll.facts.made then ll.facts.parents else ps
  | _ => ll.facts.parents

/-- The parents the lane was made on: those its making act names, else the
lane's fact. -/
def LLine.madeOnFor (ll : LLine) (r : LRecord) : List LaneId :=
  match r.op with
  | .make ps => if ll.facts.made then ll.facts.madeOn else ps
  | _ => ll.facts.madeOn

/-- The ancestors in force for a record. A leave is judged without asking any
parent (rule 7). -/
def LLine.inForce (ll : LLine) (r : LRecord) : Option (List (AncReading × Bool)) :=
  match r.op with
  | .leave _ => some []
  | _ => (walk r.reading.ancestors (r.reading.ancestors.length + 1) ll.id true
            (ll.parentsFor r)).map merge

/-! ## What the judge gives today's core -/

/-- The model's `[:beneath]`: a right on this part of a lane stands for a
permission over every part of every lane beneath it. -/
def beneathPart : Nat := 1000001

/-- The model's right to make lanes in a lane: write on this part. -/
def makerPart : Nat := 1000002

/-- The two parts set aside. They stand for things on the fixed path, so no
right read at an ancestor reaches them (law 56). -/
def isReserved (n : Nat) : Bool := n == beneathPart || n == makerPart

/-- The same right on another part. -/
def onPart (r : Right) (n : Nat) : Right :=
  { r with covers := match r.covers with
                     | .part _ => .part n
                     | .exact _ d => .exact n d }

/-- An item that holds what hangs on it up, and gives nothing on any part an
act beneath can sit in: an ownership of an ancestor is never an ownership
beneath. -/
def anchorOf (it : Item) : Item :=
  { it with kind := if it.kind == .ownership then .given else it.kind,
            payload := .body (.right { covers := .part beneathPart }), place := .fixed }

/-- An item read at an ancestor is a right to make lanes there: an ownership
(law 28, on the device's part), or a permission with write on `makerPart`. -/
def makesLanes (it : Item) : Bool :=
  it.kind == .ownership ||
    ((it.kind == .given || it.kind == .lent) &&
      (match it.payload with
       | .body (.right r) => r.part == makerPart && r.write
       | _ => false))

/-- The agent a lane's maker standing is for: an agent whose person (by its id,
rule 9) is an owner of the lane, as today's draft standing asks
(`draftPairs`). -/
def LLine.makerHolder (ll : LLine) : Party → Bool
  | .agent n => (ownerState ll.line.state.started).any (fun x => x.2.seats.any (·.person == n.person))
  | _ => false

/-- An ancestor where the lane's maker standing is read (rule 8): a parent in
`:made-on` that is still its parent, and has not dropped it. -/
def LLine.makerParent (ll : LLine) (e : AncReading) : Bool :=
  ll.facts.made && ll.facts.parents.contains e.lane && ll.facts.madeOn.contains e.lane &&
    !e.dropped.contains ll.id

/-- An item read at an ancestor, as today's core is given it for an act on part
`n`. A `[:beneath]` permission of an ancestor that gives becomes the same
permission on `n`, lent or given as it is (laws 25, 44). The right the lane
was made on, at a parent where the maker standing is read, gives its agent
see and write on `n` (rule 8). Any other permission, and an ownership, only
holds up what hangs on it. Items of other kinds are not given. Each is placed
on the fixed path, so no limit of the part counts it. -/
def LLine.liftItem (ll : LLine) (n : Nat) (gives mk : Bool) (it : Item) : Option Item :=
  if it.kind == .ownership then some (anchorOf it)
  else if it.kind == .given || it.kind == .lent then
    match it.payload with
    | .body (.right r) =>
      if gives && r.part == beneathPart then
        some { it with payload := .body (.right (onPart r n)), place := .fixed }
      else if mk && r.part == makerPart && ll.facts.madeWith.contains it.id &&
          ll.makerHolder it.holder then
        some { it with payload := .body (.right { onPart r n with give := false }), place := .fixed }
      else some (anchorOf it)
    | _ => some (anchorOf it)
  else none

/-- What the judge adds to the lane's own state. For a making act: the items
it names in the parents it names, so that it can name its right to make
lanes there; none of them gives a right. For an act on a part that is not set
aside: the items read at each ancestor in force that gives or where the
maker standing is read. -/
def LLine.injected (ll : LLine) (r : LRecord) : List Item :=
  match r.op with
  | .make ps =>
    if ll.facts.made then []
    else ps.flatMap (fun p =>
      match r.entry p with
      | some e => e.items.filterMap (ll.liftItem 0 false false)
      | none => [])
  | _ =>
    match r.coreAct.place, ll.inForce r with
    | .part n, some es =>
      if isReserved n then []
      else es.flatMap (fun x =>
        if x.2 || ll.makerParent x.1 then x.1.items.filterMap (ll.liftItem n x.2 (ll.makerParent x.1))
        else [])
    | _, _ => []

/-- A state with items added to what it has started. -/
def inject (s : State) (xs : List Item) : State :=
  { s with started := s.started ++ xs }

/-- The state today's core judges the act on: the lane's own, with what was
read at the ancestors (rule 5: "a grant from any one ancestor counts"; rule 8). -/
def LLine.judgingState (ll : LLine) (r : LRecord) : State :=
  inject ll.line.state (ll.injected r)

/-- The lowest of a cap and some caps. -/
def capMin (c : Option Nat) (cs : List Nat) : Option Nat :=
  cs.foldl (fun acc x => some (match acc with
    | some y => min y x
    | none => x)) c

/-- Rule 9: whose agent an agent is, by its id, for every agent the act names.
No record of the base is read. -/
def hashAgents (a : Act) : List (AgentId × Nat) :=
  (Act.agentsNamed a).map (fun n => (n, n.person))

/-- The person a holder is for: a person, or an agent's person by its id. -/
def personOf : Party → Nat
  | .person p => p
  | .agent n => n.person
  | _ => 0

/-- The rights to make lanes the making act names in the parents it names, in
the shape of `Policy.makers`, for `mayMake` (rule 1, ruling 5). None for any
other act. -/
def LLine.makingRights (ll : LLine) (r : LRecord) : List MakerRight :=
  match r.op with
  | .make ps =>
    if ll.facts.made then []
    else ps.flatMap (fun p =>
      match r.entry p with
      | some e =>
        (e.items.filter (fun it => makesLanes it && r.coreAct.standsOn.contains it.id)).map
          (fun it => (it.id, it.holder, personOf it.holder))
      | none => [])
  | _ => []

/-- The policy today's core is given, from a policy of the root: the lowest
cap of the root and of every ancestor in force (rule 5); whose agent an agent
is, by its id (rule 9). In a lane made under parents, the base's rights to
make lanes and its setting on them are not read (ruling 5): the making act
reads in their place the rights it names in its parents (rule 1), and every
later act none, so that nothing of the root's stands in for the maker's
standing (rule 8). A lane made under the root alone reads the base's, as
today. -/
def LLine.policyFor (ll : LLine) (r : LRecord) (pol : Policy) : Policy :=
  let es := ((ll.inForce r).getD []).map (·.1)
  if (ll.madeOnFor r).isEmpty then
    { pol with cap := capMin pol.cap (es.filterMap (·.cap)), agents := hashAgents r.coreAct }
  else
    { pol with cap := capMin pol.cap (es.filterMap (·.cap)), agents := hashAgents r.coreAct,
               makers := ll.makingRights r, lanesByRight := false }

/-- The policy reading a place has reached, in the lane's one more table. -/
def LLine.polOf (ll : LLine) (pl : Place) : Option PolicyReading :=
  (ll.pols.find? (·.1 == pl)).map (·.2)

/-- The root's policy at a point, as this lane knows it: the record's own
reading at its point, else the reading the act's place has reached, at its
point. -/
def LLine.polAt (ll : LLine) (r : LRecord) (n : Nat) : Policy :=
  if n = r.reading.policy.pos then r.reading.policy.values
  else
    match ll.polOf r.coreAct.place with
    | some p => if p.pos = n then p.values else {}
    | none => {}

/-- The highest point the judge can read for this record: the record's own, or
what the act's place has reached (law 7). -/
def LLine.topPoint (ll : LLine) (r : LRecord) : Nat :=
  max r.reading.policy.pos (reachedOf ll.line.state r.coreAct.place).base

/-- The base record today's core is given: at each point, the policy this lane
knows there, as `policyFor` gives it. -/
def LLine.baseFor (ll : LLine) (r : LRecord) : BaseRecord :=
  (List.range (ll.topPoint r + 1)).map (fun n => ll.policyFor r (ll.polAt r n))

/-! ## The new judge -/

/-- What the lane says to a record. `core`: one of today's answers.
`sendAgain`: the lane's parents-epoch has moved since stage 1 began (rule 4);
the record is not judged, its id is not used, and nothing changes. -/
inductive LAnswer where
  | core (x : Answer)
  | sendAgain
deriving DecidableEq, Repr

/-- The level of the act, as the refusers are given it (law 20): today's, on
the state it is judged on; a tree act's own. -/
def LLine.levelFor (t : Table) (ll : LLine) (r : LRecord) : Nat :=
  if r.op.isTreeAct then r.op.level
  else
    let s := ll.judgingState r
    let a := t.idsOf r.coreAct
    levelAt t s (judgingPoint t s a) a

/-- What the tree refuses before anything else is asked. -/
def LLine.treeRefusal (t : Table) (ll : LLine) (r : LRecord) : Option Why :=
  let a := r.coreAct
  -- the stamp holds the pick of an agent (page, `:signed-in`)
  if !r.stamps.signedIn.whole then some .code
  -- rule 1: an act that makes a lane carries its parents, and no other does
  else if r.startsLane != r.op.isMake then some .code
  else
    match r.op with
    | .leave p =>
      -- rule 7: no parent is asked; a parent it has
      if !ll.facts.parents.contains p then some .code else none
    | op =>
      -- rule 3: each ancestor once; one id once; none of them the lane's own
      if !distinct (r.reading.ancestors.map (·.lane)) || !distinct r.readIds ||
          r.readIds.any (fun i => (find ll.line.state.started i).isSome) then some .code
      else
        match ll.inForce r with
        -- the reading misses an ancestor it has to follow
        | none => some .code
        | some es =>
          if es.any (fun e => !e.1.made) then some .code
          -- call d: a closed ancestor refuses every act beneath but one that
          -- only takes away (laws 19, 20, 58)
          else if es.any (·.1.closed) && 1 ≤ ll.levelFor t r then some .close
          -- rule 5, law 25: nothing beneath ends what lives in an ancestor
          else if a.ends.any (fun x => r.readIds.contains x) then some .code
          else
            match op with
            -- rule 1: no parent named twice; the maker names, in each parent, a
            -- right to make lanes it holds there
            | .make ps =>
              if ll.facts.made then none
              else if !distinct ps then some .code
              else if ps.all (fun p => (r.entry p).any (fun e => e.items.any (fun it =>
                  a.standsOn.contains it.id && it.heldBy a.sender.who && makesLanes it))) then none
              else some .policy
            | _ => none

/-- A tree act: it sits on the lane's fixed path and starts and ends nothing in
the core; a person sends it, as today's core checks any sender (`Backed` of
the act with nothing in it); what it stands on stands and is hers, a voice or
an owner state apart; the voices it stands on agree to the op (`sentAct`). A
leave takes the owners: T, as an owner act (law 17; rule 7; call e: an agent
cannot leave). A drop, a cap or a door takes one owner, as today's limit and
setting do (the page does not say: `A-report.md`). The lane's own close
refuses it unless it only takes away. -/
def LLine.judgeTreeAct (t : Table) (ll : LLine) (r : LRecord) : Verdict :=
  let s := ll.line.state
  let a := t.idsOf r.coreAct
  let opA := t.idsOf r.sentAct
  let now := judgingPoint t s a
  let base := ll.baseFor r
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns.atDeploy s
  if !a.starts.isEmpty || !a.ends.isEmpty || a.place != .fixed then .refused .code
  else if !a.standsOn.all (fun i => stands s.started s.ended i &&
      (find s.started i).all (fun it =>
        it.holder == a.sender.who || it.kind == .voice || it.kind == .ownerState)) then
    .refused .live
  else if !a.sender.who.isPerson || !Backed a s.started s.sent s.ended now si t [] [] s.line then
    .refused .backed
  else if !(match r.op with
            | .leave _ => tBacked t opA s.started s.sent now
            | _ => ownsNow a s.started) then .refused .backed
  else if openOf s == .closed && 1 ≤ r.op.level then .refused .close
  else .taken

/-- The judge, on a record whose id is new to the line and whose epoch is the
lane's. -/
def LLine.judgeL (t : Table) (ll : LLine) (r : LRecord) : Verdict :=
  match ll.treeRefusal t r with
  | some w => .refused w
  | none =>
    if r.op.isTreeAct then ll.judgeTreeAct t r
    else judge9 t (ll.baseFor r) (ll.judgingState r) r.coreAct

/-- Today's `Line.answer`, with the verdict on an act whose id is new given as
`fresh`. -/
def answerWith (t : Table) (l : Line) (a : Act) (fresh : Verdict) : Answer :=
  if !t.idsOnce then .judged fresh
  else if !a.idOk then .judged (.refused .code)
  else
    match l.held a.id with
    | some j => if (t.idsOf j.act).sent == (t.idsOf a).sent then .again j.verdict else .used
    | none =>
      if (match a.id.lane?, l.state.line, l.laneOf with
          | some x, .base, _ => x != t.code.baseLane
          | some x, .lane n, _ => x != n
          | some x, .notSaid, some y => x != y
          | _, _, _ => false) then .judged (.refused .code)
      else if t.causes && a.sender.who.isReaction && !l.causeOk a then .judged (.refused .code)
      else .judged fresh

/-- What the lane says to a record that lands. Rule 4 first: when the lane's
epoch has moved, the record is not judged and its id is not used. Then law 54
on what was sent, op included, and then the judge. -/
def LLine.answer (t : Table) (ll : LLine) (r : LRecord) : LAnswer :=
  if r.reading.epoch ≠ ll.facts.epoch then .sendAgain
  else .core (answerWith t ll.line r.sentAct (ll.judgeL t r))

/-- The level a lane is made at (rule 2): 1 with no parents, else one more than
the highest level read for its parents. -/
def levelOf (anc : List AncReading) (ps : List LaneId) : Nat :=
  if ps.isEmpty then 1 else 1 + maxOf ((anc.filter (fun e => ps.contains e.lane)).map (·.level))

/-- What a taken record does to the facts of the tree. The level, the parents
it was made on and the rights it was made on are written once, at making. A
making act that names parents changes the parents, so it moves the epoch. -/
def LLine.applyOp (ll : LLine) (r : LRecord) : LaneFacts :=
  let f := ll.facts
  match r.op with
  | .none => f
  | .make ps =>
    if f.made then f
    else { f with made := true, parents := ps, madeOn := ps,
                  madeWith := r.coreAct.standsOn.filter (fun i => ps.any (fun p =>
                    (r.entry p).any (fun e => e.items.any (fun it => it.id == i && makesLanes it)))),
                  level := levelOf r.reading.ancestors ps,
                  epoch := if ps.isEmpty then f.epoch else f.epoch + 1 }
  | .leave p => { f with parents := f.parents.erase p, epoch := f.epoch + 1 }
  | .drop c => { f with dropped := f.dropped ++ [c] }
  | .setCap c => { f with cap := c }
  | .setDepot d => { f with depot := d }

/-- The one more table after a taken act: its place has reached the act's
judging point, and the policy reading there is the record's own, or the one
the place had reached. -/
def LLine.newPols (ll : LLine) (r : LRecord) (now : Stamp) : List (Place × PolicyReading) :=
  let pl := r.coreAct.place
  let p := if now.base = r.reading.policy.pos then r.reading.policy
           else (ll.polOf pl).getD r.reading.policy
  (pl, p) :: ll.pols.filter (·.1 != pl)

/-- Stage 2 on one record of the lane's log. A judged record is kept, taken or
refused, as today (`Line.step`): the record keeps what was sent, op
included; the act is counted to its root on the state it was judged on
(law 43); a taken one changes the state, the facts and the table. A record
under a moved epoch changes nothing. Every record moves `pos`. -/
def LLine.step (t : Table) (ll : LLine) (r : LRecord) : LLine :=
  let a := r.coreAct
  let base := ll.baseFor r
  let s' := ll.judgingState r
  match ll.answer t r with
  | .core (.judged v) =>
    let now := judgingPoint t s' a
    let root := actRoot a s'.started (base.at now.base).agents
    { ll with
      line := { state := if v == .taken then ll.line.state.take (t.idsOf a) now root
                         else ll.line.state,
                record := ll.line.record ++ [⟨t.idsOf r.sentAct, v, now, root⟩] },
      facts := if v == .taken then ll.applyOp r else ll.facts,
      pols := if v == .taken then ll.newPols r now else ll.pols,
      pos := ll.pos + 1 }
  | _ => { ll with pos := ll.pos + 1 }

/-- Stage 2 over a log. -/
def LLine.run (t : Table) (ll : LLine) (rs : List LRecord) : LLine :=
  rs.foldl (LLine.step t) ll

/-! ## What a read of a lane returns -/

/-- An item with the right it gives now on the part its own right is on
(narrowed, and capped by what it is lent from: laws 25, 26). -/
def nowItem (s : State) (it : Item) : Item :=
  if it.kind == .given || it.kind == .lent then
    match it.payload with
    | .body (.right r) =>
      match rightNow s.started it (.part r.part) with
      | some q => { it with payload := .body (.right q) }
      | none => it
    | _ => it
  else it

/-- The page's `:items` of a state for an act that names `ids`: the standing
items it names, and those they hang on, each with the right it gives now. -/
def itemsFor (s : State) (ids : List Id) : List Item :=
  let named := s.started.filter (fun it => ids.contains it.id && stands s.started s.ended it.id)
  let up := named.flatMap (fun it => ancestors s.started true (s.started.length + 1) it.id)
  (s.started.filter (fun it => named.any (·.id == it.id) || up.contains it.id)).map (nowItem s)

/-- What stage 1 reads of a lane when it visits it as an ancestor for an act
that names `ids`, at the position it has judged to. -/
def LLine.viewFor (ll : LLine) (ids : List Id) : AncReading :=
  { lane := ll.id, pos := ll.pos, made := ll.facts.made,
    closed := openOf ll.line.state == .closed,
    dropped := ll.facts.dropped, level := ll.facts.level, parents := ll.facts.parents,
    cap := ll.facts.cap, items := itemsFor ll.line.state ids }

/-! ## The system: doors, stage 1, the logs, stage 2 -/

/-- An act as a door appends it to its depot. -/
structure Job where
  lane : LaneId
  door : Door
  act : Act
  op : TreeOp := .none
  stamps : Stamps
  signature : Option Nat := none
deriving DecidableEq, Repr

/-- Stage 1's reading of one job, as far as it has gone. -/
structure Pending where
  epoch : Option Nat := none
  policy : Option PolicyReading := none
  ancestors : List AncReading := []
deriving DecidableEq, Repr

/-- The whole machine: the doors' depots, stage 1's readings in progress, each
lane's log, how far stage 2 has judged it, what stage 2 has made of it, and
the policy copy on each lane's task. -/
structure Sys where
  jobs : List (Nat × Job) := []
  stage1 : List (Nat × Pending) := []
  log : LaneId → List LRecord
  done : LaneId → Nat
  lanes : LaneId → LLine
  copy : LaneId → PolicyReading

/-- One step of the machine. What a read returns is the event's parameter:
which value it is, is an assumption (`M1`). -/
inductive Ev where
  /-- An act comes to a door as arrival `k`. The door appends it only if it is
  the door the lane's `:depot` picks (rule 10). -/
  | arrive (k : Nat) (j : Job)
  /-- Stage 1 of arrival `k` begins (again, after a failure): it reads the
  lane's parents-epoch. -/
  | begin (k : Nat) (epoch : Nat)
  /-- Stage 1 of arrival `k` visits one ancestor. -/
  | visit (k : Nat) (x : AncReading)
  /-- Stage 1 of arrival `k` reads the policy copy on the lane's task. -/
  | readPolicy (k : Nat) (p : PolicyReading)
  /-- Stage 1 of arrival `k` appends its record to the lane log. It may do so
  more than once. -/
  | land (k : Nat)
  /-- Stage 2 of a lane judges the next record of its log. -/
  | judge (L : LaneId)
  /-- The policy copy on a lane's task is written. -/
  | writeCopy (L : LaneId) (p : PolicyReading)
deriving DecidableEq, Repr

/-- The same function, changed at one lane. -/
def upd {α : Type} (f : LaneId → α) (L : LaneId) (v : α) : LaneId → α :=
  fun L' => if L' = L then v else f L'

def Sys.jobOf (σ : Sys) (k : Nat) : Option Job :=
  (σ.jobs.find? (·.1 == k)).map (·.2)

def Sys.pendingOf (σ : Sys) (k : Nat) : Pending :=
  ((σ.stage1.find? (·.1 == k)).map (·.2)).getD {}

def Sys.setPending (σ : Sys) (k : Nat) (p : Pending) : Sys :=
  { σ with stage1 := (k, p) :: σ.stage1.filter (·.1 != k) }

/-- The record arrival `k` lands, if its stage 1 has read the epoch and the
policy. -/
def Sys.recordOf (σ : Sys) (k : Nat) : Option LRecord :=
  match σ.jobOf k, (σ.pendingOf k).epoch, (σ.pendingOf k).policy with
  | some j, some e, some pr =>
    some { job := k, act := j.act, op := j.op, stamps := j.stamps, signature := j.signature,
           reading := { epoch := e, policy := pr, ancestors := (σ.pendingOf k).ancestors } }
  | _, _, _ => none

def Sys.exec (t : Table) (σ : Sys) : Ev → Sys
  | .arrive k j =>
    if (σ.jobOf k).isSome || j.door != (σ.lanes j.lane).facts.depot then σ
    else { σ with jobs := σ.jobs ++ [(k, j)] }
  | .begin k e => σ.setPending k { epoch := some e }
  | .visit k x =>
    let p := σ.pendingOf k
    σ.setPending k { p with ancestors := p.ancestors ++ [x] }
  | .readPolicy k pr =>
    let p := σ.pendingOf k
    σ.setPending k { p with policy := some pr }
  | .land k =>
    match σ.jobOf k, σ.recordOf k with
    | some j, some r => { σ with log := upd σ.log j.lane (σ.log j.lane ++ [r]) }
    | _, _ => σ
  | .judge L =>
    match (σ.log L)[σ.done L]? with
    | some r => { σ with done := upd σ.done L (σ.done L + 1),
                         lanes := upd σ.lanes L ((σ.lanes L).step t r) }
    | none => σ
  | .writeCopy L p => { σ with copy := upd σ.copy L p }

def Sys.run (t : Table) (σ : Sys) (evs : List Ev) : Sys :=
  evs.foldl (Sys.exec t) σ

/-- The machine before any act: every lane empty, every log empty. -/
def Sys.init : Sys :=
  { log := fun _ => [], done := fun _ => 0, lanes := LLine.empty, copy := fun _ => ⟨0, {}⟩ }

/-- `P` holds of each event of a trace, at the state it is applied to. -/
def Along (P : Sys → Ev → Prop) (t : Table) : Sys → List Ev → Prop
  | _, [] => True
  | σ, e :: es => P σ e ∧ Along P t (σ.exec t e) es

/-! ## The machine's assumptions that the statements use (the page's names) -/

/-- **M1.** A read at stage 1 sees what is kept where it reads, at the moment
it reads: a visit returns the ancestor's kept state, at the position its
stage 2 has judged to, for the act being read; the epoch is the lane's kept
one; the policy is the copy on the lane's task. This is stronger than the
page's M1, which does not say "at the moment it reads" (`A-assumptions.md`). -/
def M1 (σ : Sys) : Ev → Prop
  | .visit k x => ∀ j, σ.jobOf k = some j → x = (σ.lanes x.lane).viewFor j.act.standsOn
  | .begin k e => ∀ j, σ.jobOf k = some j → e = (σ.lanes j.lane).facts.epoch
  | .readPolicy k p => ∀ j, σ.jobOf k = some j → p = σ.copy j.lane
  | _ => True

/-- **M2.** Every reading is taken after the act was appended at the door. -/
def M2 (σ : Sys) : Ev → Prop
  | .begin k _ => (σ.jobOf k).isSome = true
  | .visit k _ => (σ.jobOf k).isSome = true
  | .readPolicy k _ => (σ.jobOf k).isSome = true
  | _ => True

/-! ## Words the statements use -/

/-- The ids an act's standing reads: those it names, and every id they hang on,
through lends. A give does not hang on what it was given from (law 26). -/
def standingOf (s : State) (a : Act) : List Id :=
  a.standsOn ++ a.standsOn.flatMap (fun i => ancestors s.started true (s.started.length + 1) i)

/-- One lane lists another among its parents, through one parent or more. -/
inductive ParentPath (σ : Sys) : LaneId → LaneId → Prop where
  | one {L p : LaneId} : p ∈ (σ.lanes L).facts.parents → ParentPath σ L p
  | more {L p q : LaneId} : p ∈ (σ.lanes L).facts.parents → ParentPath σ p q → ParentPath σ L q

/-- The machine with the door of one arrival changed. -/
def Sys.withDoor (σ : Sys) (k : Nat) (d : Door) : Sys :=
  { σ with jobs := σ.jobs.map (fun x => if x.1 = k then (x.1, { x.2 with door := d }) else x) }

end Lanes
