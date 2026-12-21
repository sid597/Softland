import Machine.LawsDefs

/-!
# Lanes under lanes: the model and the new judge (brief A, part A1)

The specification is `proposal/LANES-UNDER-LANES.md` ("the page"). Every line
here is a session's; the page, and `proofs/LAWS.md` where the page does not
change it, are the authority. Nothing here changes `Machine/`: the new judge
is built on the core's `judge`, and the flat case is proved to be it
(`Lanes/Flat.lean`). The statements of theorems 2 to 11 are in
`Lanes/Statements.lean`.

## What is modelled

- A lane has facts on its fixed path (`LaneFacts`): its parents, its level,
  its parents-epoch, whether it is made, the children it has dropped, the cap
  it sets beneath it, and its door.
- An act arrives at a door, and the door stamps four things (`Stamps`). The
  base point is no longer a stamp: stage 1 reads the root policy.
- Stage 1 reads, each in a step of its own: the lane's parents-epoch, each
  ancestor (`AncReading`), and the policy copy on the lane's task
  (`PolicyReading`). Then the record lands in the lane's log (`LRecord`).
- Stage 2, the judge, reads the lane's own state and the record, and nothing
  else (`LLine.step`). It is today's judge (`Machine.judge`) given:
  - a base record made from the record's policy reading and from the policy
    readings this lane has landed before (`LLine.baseFor`); law 7 judges an
    act at the later of its own point and what its place has reached, and the
    values at the reached point are in this lane's own log;
  - the policy with the lowest cap of the ancestors in force, whose agent an
    agent is by its id (rule 9), and the rights to make lanes read at the
    parents (rule 8) where the lane has parents (`LLine.policyFor`);
  - its own state, with the `[:beneath]` permissions read at the ancestors in
    force added as given permissions on the act's part
    (`LLine.judgingState`).
  Before that it refuses: with a word to send again when the lane's
  parents-epoch has moved (rule 4); in the code's name when the reading misses
  an ancestor; with `close` when an ancestor in force is closed (call d); with
  `policy` when the maker of a lane does not hold a right to make lanes in
  each parent it names (rule 1). A leave is judged without any ancestor
  (rule 7).
- The system (`Sys`, `Ev`): doors, stage 1's steps, the logs and stage 2, as
  events in any order. An act may land twice; any act may land before any
  other. What a read at stage 1 returns is a parameter of its event, so that
  each assumption on the machine (`M1`, `M2`) is a hypothesis of the theorem
  that needs it, by its name on the page.

## Two devices of the model

The core has no cover `[:beneath]` and no right to make lanes that sits in a
lane (law 55 puts it in the base). So that today's core can give, lend,
narrow and end both, the model writes each as a right on a part number set
aside (`beneathPart`, `makerPart`). An ancestor's view (`LLine.view`) reads
them back. A2, or the build, replaces the device with the shapes Sid freezes.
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

/-- Rule 9: the sender is the hash of the stamp's person and pick. A person is
`person p`; an agent or a run is the agent whose id is made from the stamp's
person and pick (law 60's id, `AgentId`). Any other party is as stamped. -/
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

/-- A permission with the cover `[:beneath]`, as stage 1 reads it at an
ancestor: its id, its holder, what is left of it there (narrowed, and capped
by what it is lent from), and the person its act was counted to. -/
structure Grant where
  id : Id
  holder : Party
  see : Bool := false
  write : Bool := false
  give : Bool := false
  root : Party := .system
deriving DecidableEq, Repr

/-- A right to make lanes as read at a parent: its id, its holder, and the
person at its root. The same shape as `Policy.makers`. -/
abbrev MakerRight := Id × Party × Nat

/-- What stage 1 reads of one ancestor (the page's `:ancestors` entry).
`dropped` is the page's `:dropped-this-child?`, written as the list of lanes
the ancestor has dropped: with several parents and more than one level, one
flag per ancestor cannot say which child it dropped (see the report).
`grants` and `makers` are the page's `:items`. -/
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
  grants : List Grant
  makers : List MakerRight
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

/-! ## A lane -/

/-- The facts of the lane tree on a lane's fixed path. -/
structure LaneFacts where
  made : Bool := false
  parents : List LaneId := []
  /-- The parents named at making, never changed: where the right the lane
  was made on sits (rule 8). Empty for a lane made under the root alone. -/
  madeOn : List LaneId := []
  /-- Written by the judge at making, never changed. 0 before making. -/
  level : Nat := 0
  /-- How many times `parents` has changed (a leave). -/
  epoch : Nat := 0
  /-- The children this lane has dropped, each named. It keeps no list of its
  children. -/
  dropped : List LaneId := []
  /-- The cap this lane sets on every lane beneath it. -/
  cap : Option Nat := none
  depot : Door := .fast
deriving DecidableEq, Repr

/-- A lane as stage 2 keeps it: today's line (its state and the record of
every act it judged), the facts of the tree, the policy readings of the
records it has landed (law 7's memory: the values at a point its places have
reached), and how many records of its log it has judged (`pos`, what an
ancestor's `:at` names). -/
structure LLine where
  id : LaneId
  line : Line
  facts : LaneFacts := {}
  mem : List (Nat × Policy) := []
  pos : Nat := 0
deriving DecidableEq, Repr

/-- A lane before any act: today's empty state, saying which lane it is. -/
def LLine.empty (L : LaneId) : LLine :=
  { id := L, line := ⟨{ line := .lane L }, []⟩ }

/-! ## The ancestors in force -/

/-- The ancestors in force, found by following parents from `child` through the
reading: a parent that has dropped the child is not followed. `none` when the
reading misses a parent it has to follow, or when the fuel runs out with
parents left (a loop in the readings). -/
def walk (anc : List AncReading) : Nat → LaneId → List LaneId → Option (List AncReading)
  | 0, _, ps => if ps.isEmpty then some [] else none
  | fuel + 1, child, ps =>
    ps.foldl (fun acc p => acc.bind (fun xs =>
      match anc.find? (·.lane == p) with
      | none => none
      | some e =>
        if e.dropped.contains child then some xs
        else (walk anc fuel p e.parents).map (fun ys => xs ++ e :: ys))) (some [])

/-- The parents the record is judged under: those its making act names, else
the lane's. -/
def LLine.parentsFor (ll : LLine) (r : LRecord) : List LaneId :=
  match r.op with
  | .make ps => ps
  | _ => ll.facts.parents

/-- The parents the lane was made on: those its making act names, else the
lane's fact. -/
def LLine.madeOnFor (ll : LLine) (r : LRecord) : List LaneId :=
  match r.op with
  | .make ps => if ll.facts.made then ll.facts.madeOn else ps
  | _ => ll.facts.madeOn

/-- The ancestors in force for a record. A leave is judged without asking any
parent (rule 7). -/
def LLine.inForce (ll : LLine) (r : LRecord) : Option (List AncReading) :=
  match r.op with
  | .leave _ => some []
  | _ => walk r.reading.ancestors (r.reading.ancestors.length + 1) ll.id (ll.parentsFor r)

/-! ## What the judge gives today's core -/

/-- The model's `[:beneath]`: a right on this part of a lane stands for a
permission over every part of every lane beneath it. -/
def beneathPart : Nat := 1000001

/-- The model's right to make lanes in a lane: write on this part. -/
def makerPart : Nat := 1000002

/-- A `[:beneath]` permission read at an ancestor, as today's core is given it
in a lane beneath: a given permission on the act's part `n`, held by its
holder, standing on its own. It is placed on the fixed path so that no limit
of the part counts it. -/
def Grant.toItem (g : Grant) (n : Nat) : Item :=
  { id := g.id, kind := .given, holder := g.holder,
    payload := .body (.right { covers := .part n, see := g.see, write := g.write, give := g.give }),
    place := .fixed, root := g.root }

/-- The `[:beneath]` permissions of the ancestors in force, for an act on a
part. No right reaches the fixed path (law 56). -/
def LLine.grantsFor (ll : LLine) (r : LRecord) : List Item :=
  match r.coreAct.place, ll.inForce r with
  | .part n, some es => es.flatMap (fun e => e.grants.map (·.toItem n))
  | _, _ => []

/-- A state with items added to what it has started. -/
def inject (s : State) (xs : List Item) : State :=
  { s with started := s.started ++ xs }

/-- The state today's core judges the act on: the lane's own, with the
ancestors' grants (rule 5: "a grant from any one ancestor counts"). -/
def LLine.judgingState (ll : LLine) (r : LRecord) : State :=
  inject ll.line.state (ll.grantsFor r)

/-- The lowest of a cap and some caps. -/
def capMin (c : Option Nat) (cs : List Nat) : Option Nat :=
  cs.foldl (fun acc x => some (match acc with
    | some y => min y x
    | none => x)) c

/-- Rule 9: whose agent an agent is, by its id, for every agent the act names.
No record of the base is read. -/
def hashAgents (a : Act) : List (AgentId × Nat) :=
  (Act.agentsNamed a).map (fun n => (n, n.person))

/-- The policy today's core is given, from a policy of the root: the lowest
cap of the root and of the ancestors in force (rule 5); whose agent an agent
is, by its id (rule 9); and, where the lane has parents, the rights to make
lanes read at those parents in force that it was made on, in place of the
base's (rules 1 and 8, ruling 5). A lane made under the root alone reads the
base's, as today. A lane made under parents never falls back to the base's
when it leaves them. -/
def LLine.policyFor (ll : LLine) (r : LRecord) (pol : Policy) : Policy :=
  let es := (ll.inForce r).getD []
  let ps := ll.madeOnFor r
  { pol with
    cap := capMin pol.cap (es.filterMap (·.cap)),
    agents := hashAgents r.coreAct,
    makers := if ps.isEmpty then pol.makers
              else (es.filter (fun e => ps.contains e.lane)).flatMap (·.makers) }

/-- The root's policy at a point, as this lane knows it: the record's own
reading at its point, else the first reading it landed at that point. -/
def LLine.polAt (ll : LLine) (r : LRecord) (n : Nat) : Policy :=
  if n = r.reading.policy.pos then r.reading.policy.values
  else ((ll.mem.find? (·.1 == n)).map (·.2)).getD {}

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

/-- The ops that sit on the lane's fixed path (rules 5, 7, 10). -/
def TreeOp.onFixedPath : TreeOp → Bool
  | .leave _ | .drop _ | .setCap _ | .setDepot _ => true
  | _ => false

/-- What the tree refuses before today's core is asked. -/
def LLine.treeRefusal (ll : LLine) (r : LRecord) : Option Why :=
  let a := r.coreAct
  match r.op with
  | .leave p =>
    -- rule 7: on its own fixed path, a parent it has; no parent is asked
    if a.place != .fixed || !ll.facts.parents.contains p then some .code else none
  | op =>
    match ll.inForce r with
    -- the reading misses an ancestor it has to follow
    | none => some .code
    | some es =>
      if op.onFixedPath && a.place != .fixed then some .code
      else if es.any (fun e => !e.made) then some .code
      -- call d: a closed ancestor refuses every act beneath
      else if es.any (·.closed) then some .close
      -- rule 5, law 25: nothing beneath ends what lives in an ancestor
      else if a.ends.any (fun x => (ll.grantsFor r).any (·.id == x)) then some .code
      else
        match op with
        -- rule 1: the maker holds a right to make lanes in each parent
        | .make ps =>
          if ps.all (fun p => es.any (fun e => e.lane == p &&
              e.makers.any (fun m => m.2.1 == a.sender.who))) then none
          else some .policy
        | _ => none

/-- The judge, on a record whose id is new to the line. -/
def LLine.judgeL (t : Table) (ll : LLine) (r : LRecord) : LAnswer :=
  if r.reading.epoch ≠ ll.facts.epoch then .sendAgain
  else
    match ll.treeRefusal r with
    | some w => .core (.judged (.refused w))
    | none => .core (.judged (judge t (ll.baseFor r) (ll.judgingState r) r.coreAct))

/-- Today's `Line.answer`, with what it says to an act whose id is new given
as `fresh`. -/
def answerWith (t : Table) (l : Line) (a : Act) (fresh : LAnswer) : LAnswer :=
  if !t.idsOnce then fresh
  else if !a.idOk then .core (.judged (.refused .code))
  else
    match l.held a.id with
    | some j =>
      if (t.idsOf j.act).sent == (t.idsOf a).sent then .core (.again j.verdict) else .core .used
    | none =>
      if (match a.id.lane?, l.state.line, l.laneOf with
          | some x, .base, _ => x != t.code.baseLane
          | some x, .lane n, _ => x != n
          | some x, .notSaid, some y => x != y
          | _, _, _ => false) then .core (.judged (.refused .code))
      else if t.causes && a.sender.who.isReaction && !l.causeOk a then
        .core (.judged (.refused .code))
      else fresh

/-- What the lane says to a record that lands (law 54 first, then the judge). -/
def LLine.answer (t : Table) (ll : LLine) (r : LRecord) : LAnswer :=
  answerWith t ll.line r.coreAct (ll.judgeL t r)

/-- The level a lane is made at (rule 2): 1 with no parents, else one more than
the highest level read for its parents. -/
def levelOf (anc : List AncReading) (ps : List LaneId) : Nat :=
  if ps.isEmpty then 1 else 1 + maxOf ((anc.filter (fun e => ps.contains e.lane)).map (·.level))

/-- What a taken record does to the facts of the tree. The level is written
once, at making. -/
def LLine.applyOp (ll : LLine) (r : LRecord) : LaneFacts :=
  let f := ll.facts
  match r.op with
  | .none => f
  | .make ps =>
    if f.made then f
    else { f with made := true, parents := ps, madeOn := ps,
                  level := levelOf r.reading.ancestors ps }
  | .leave p => { f with parents := f.parents.erase p, epoch := f.epoch + 1 }
  | .drop c => { f with dropped := f.dropped ++ [c] }
  | .setCap c => { f with cap := c }
  | .setDepot d => { f with depot := d }

/-- Stage 2 on one record of the lane's log. A judged record is kept, taken or
refused, as today (`Line.step`); a taken one changes the state and the facts.
Every record moves `pos` and is remembered for its policy reading. -/
def LLine.step (t : Table) (ll : LLine) (r : LRecord) : LLine :=
  let a := r.coreAct
  let base := ll.baseFor r
  let s' := ll.judgingState r
  let mem := ll.mem ++ [(r.reading.policy.pos, r.reading.policy.values)]
  match ll.answer t r with
  | .core (.judged v) =>
    let now := judgingPoint t s' a
    let root := actRoot a ll.line.state.started (base.at now.base).agents
    { ll with
      line := { state := if v == .taken then ll.line.state.take (t.idsOf a) now root
                         else ll.line.state,
                record := ll.line.record ++ [⟨t.idsOf a, v, now, root⟩] },
      facts := if v == .taken then ll.applyOp r else ll.facts,
      mem := mem, pos := ll.pos + 1 }
  | _ => { ll with mem := mem, pos := ll.pos + 1 }

/-- Stage 2 over a log. -/
def LLine.run (t : Table) (ll : LLine) (rs : List LRecord) : LLine :=
  rs.foldl (LLine.step t) ll

/-! ## What a read of a lane returns -/

/-- The standing `[:beneath]` permissions of a state, each with what is left of
it. -/
def beneathGrants (s : State) : List Grant :=
  s.started.filterMap (fun it =>
    if (it.kind == .given || it.kind == .lent) && stands s.started s.ended it.id then
      (rightNow s.started it (.part beneathPart)).map (fun r =>
        { id := it.id, holder := it.holder, see := r.see, write := r.write, give := r.give,
          root := it.root })
    else none)

/-- The standing rights to make lanes of a state. -/
def makerRights (s : State) : List MakerRight :=
  s.started.filterMap (fun it =>
    if (it.kind == .given || it.kind == .lent) && stands s.started s.ended it.id then
      match rightNow s.started it (.part makerPart) with
      | some r =>
        if r.write then
          some (it.id, it.holder,
            match rootHolder s.started (s.started.length + 1) it.id with
            | some (.person p) => p
            | _ => 0)
        else none
      | none => none
    else none)

/-- What stage 1 reads of a lane when it visits it as an ancestor: everything
kept there, at the position it has judged to. -/
def LLine.view (ll : LLine) : AncReading :=
  { lane := ll.id, pos := ll.pos, made := ll.facts.made,
    closed := openOf ll.line.state == .closed,
    dropped := ll.facts.dropped, level := ll.facts.level, parents := ll.facts.parents,
    cap := ll.facts.cap, grants := beneathGrants ll.line.state,
    makers := makerRights ll.line.state }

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
  /-- A door appends an act to its depot, as arrival `k`. -/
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
  | .arrive k j => if (σ.jobOf k).isSome then σ else { σ with jobs := σ.jobs ++ [(k, j)] }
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

/-- **M1.** A read at stage 1 sees only what was kept where it reads: a visit
returns the ancestor's kept state at the position its stage 2 has judged to;
the epoch is the lane's kept one; the policy is the copy on the lane's task. -/
def M1 (σ : Sys) : Ev → Prop
  | .visit _ x => x = (σ.lanes x.lane).view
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

/-- The ids an act's standing reads: those it names, and every id above them in
their chains. -/
def standingOf (s : State) (a : Act) : List Id :=
  a.standsOn ++ a.standsOn.flatMap (fun i => ancestors s.started false (s.started.length + 1) i)

/-- The record is accepted on `x`: it is judged and taken, and `x` is part of
its standing and stands in the state it was judged on. -/
def LLine.acceptedOn (t : Table) (ll : LLine) (r : LRecord) (x : Id) : Prop :=
  ll.answer t r = .core (.judged .taken) ∧
  stands (ll.judgingState r).started (ll.judgingState r).ended x = true ∧
  x ∈ standingOf (ll.judgingState r) r.coreAct

/-- One lane lists another among its parents, through one parent or more. -/
inductive ParentPath (σ : Sys) : LaneId → LaneId → Prop where
  | one {L p : LaneId} : p ∈ (σ.lanes L).facts.parents → ParentPath σ L p
  | more {L p q : LaneId} : p ∈ (σ.lanes L).facts.parents → ParentPath σ p q → ParentPath σ L q

/-- The same events with every arrival sent through the door `f` picks. -/
def Ev.viaDoor (f : Nat → Door) : Ev → Ev
  | .arrive k j => .arrive k { j with door := f k }
  | e => e

end Lanes
