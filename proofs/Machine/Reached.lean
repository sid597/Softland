import Machine.Core
import Machine.LawsDefs

/-!
# A reached state (run 4, rule 4)

The one definition of a state the machine reaches. From run 4 on, a statement
is said of reached states unless its law speaks of every state. This file is
frozen with the core (rule 2).

**What it covers.** The machine is the base and its lanes, run together
(`Whole`, laws 3 and 4). It begins where a deploy leaves it: the base in the
first state a deploy writes (law 23, `Deploy`), and each lane an empty line,
not made yet (law 55). Acts then arrive, at the base or at a lane, in any
order that keeps each line's own (`Whole.run`). An act at the base is judged
at its own position in the base's line (law 7, `baseStep`). An act at a lane
is judged under the base's record as the base holds it when the act arrives
(law 3), and the door stamps only a base point that exists in that record
(law 5, `Whole.pointsExist`). A reached line is the base's line or a lane's
line of such a run; a reached state is the state of a reached line.

- *A lane* is reached from its empty line; its making is its first taken act,
  so "from its making" is a case of it. A lane made by hand (`State.lane`, as
  the older pairs have it) is not a first state: it is reached, if it is, by a
  making act and owner acts.
- *The base* is reached from the state a deploy writes. A deploy here may name
  several owners: it is what the first owner and her owner acts reach, and it
  lets the base of the pairs (`aBase3`) be a deploy (assumed, not proved).
- *A draft lane* (law 55) is a lane whose making act an agent sent: in it the
  agent stands on its lend in the base, which the judge reads from the base's
  record at the act's point (`draftPairs`). It needs no case of its own: the
  lend is in the record because the base took it.

The table is a parameter: every definition here is said for any `t`, and the
invariants are claimed for `Table.v3` and `Table.v5` (made ids on).

**How run 3's five fold into it.**

1. `reachedLane base s` (`Laws/D_Owners.lean:26`): a run under `Table.v3`
   from any well-begun state with at most one "open", under one fixed base
   record. Its start was given by hand, which let a begun state hold what no
   history starts (K314: a hand held by an agent). Here a lane starts empty,
   and `{}` is well begun with no "open"; with law 5 a lane's run is a run
   under the base's newest record (`aLaneRunsUnderItsBaseRecord`), so every
   reached lane is a `reachedLane` with `s₀ = {}`.
2. `run Table.v3 b₀ {} h` (`Laws/A_Record.lean:134`): the same, said
   directly; it is the form `aLaneRunsUnderItsBaseRecord` gives.
3. `ReachedState` (`Laws/F_Identity.lean:22`): a lane from its empty line, or
   the base from any `placedStart` state, and sound. The lane half is (2).
   The base half began from any placed state; here it begins from the one a
   deploy writes, which is placed (`State.base3` puts each item where its kind
   sits, checked on the examples below), and soundness is the invariant
   `everyReachedStateIsWellMade`, not a hypothesis.
4. `placedStart` (`Laws/F_Identity.lean:12`): a property of `Deploy.state`.
5. `BaseStart` (`Laws/B_Judging.lean:18`): the same, for the kinds the policy
   is read from (`policyPlaced`); it is kept along the base's run by
   `theBaseStaysPlacedAndSound`.

Imports `Machine.Core` and `Machine.LawsDefs` only.
-/

namespace Machine

/-! ## What a deploy writes (law 23) -/

/-- The base's first state, as a deploy writes it (law 23): its owners and
their owner state, the sign-in ways of its policy, each person's key and her
entry in the email vault, in her own record (law 56). Ids are numbers: no act
of the line made them (`Id.ofNat`). -/
structure Deploy where
  seats : List Seat
  T : Nat
  stateId : Id
  ways : List (Id × Nat)
  keys : List (Id × Nat × Nat)
  persons : List (Id × Nat)
deriving DecidableEq, Repr

/-- The owner state a deploy writes: signatures on, as in the base (law 32). -/
def Deploy.owners (d : Deploy) : OwnerState :=
  { seats := d.seats, T := d.T, timer := none, signatures := true }

def Deploy.state (d : Deploy) : State :=
  State.base3 d.seats d.T d.stateId d.ways d.keys d.persons

/-- What a deploy must hold for its first state to be one a history could
begin from (K262, K314): well made, with no voice given; its owner state meets
laws 17 and 18 (T can be reached, one seat a person); "whoever deploys names
the base's first owner, with her key" (law 23), so each owner has signed in
and holds a key (law 16); and a key is only for a person who has signed in
(law 56). It holds nothing for an agent: agents only borrow (law 25). -/
def Deploy.ok (d : Deploy) : Bool :=
  d.state.wellBegun && d.owners.meetsLaws17And18 &&
    d.seats.all (fun seat =>
      d.persons.any (·.2 == seat.person) && d.keys.any (·.2.1 == seat.person)) &&
    d.keys.all (fun k => d.persons.any (·.2 == k.2.1))

/-! ## The one definition -/

/-- **(Edition 4, D1)** The machine before any act: the base an empty line
that says it is the base, with the one point of its record (no way, no key,
nobody signed in), and the lanes `ns`, each an empty line that says its
number (D2); a lane numbered as the base is dropped. The base's first acts
are the first arrivals of a history, judged as any act is (answer B, road
(b)): nothing reached begins from a written state. -/
def Whole.empty (t : Table) (ns : List Nat) : Whole :=
  { base := (⟨{ line := .base }, []⟩, [policyOf { line := .base }]),
    lanes := (ns.filter (· != t.code.baseLane)).map (fun n => (n, ⟨{ line := .lane n }, []⟩)) }

/-- The machine begun from a written deploy (`Deploy.state`), its lines not
saying which they are: what the pairs written before edition 4 run beside.
**Not a reached start** from edition 4 on (D1): no act made its items. -/
def Whole.begin (d : Deploy) (ns : List Nat) : Whole :=
  { base := (⟨d.state, []⟩, [policyOf d.state]),
    lanes := ns.map (fun n => (n, ⟨{}, []⟩)) }

/-- A whole the machine reaches under the table `t` (laws 3, 5, 7, 23, 55):
**(edition 4, D1)** from the empty machine, by any history of arrivals at the
base and at the lanes, the base's first acts among them, in which every act
at a lane finds its base point in the base's record as it then stands. -/
def ReachedWhole (t : Table) (w : Whole) : Prop :=
  ∃ (ns : List Nat) (h : List Arrival),
    Whole.pointsExist t (Whole.empty t ns) h = true ∧ w = Whole.run t (Whole.empty t ns) h

/-- A reached line of the base, with its record. The next act at the base is
judged at its own position, `b.length` (law 7: `Act.atBasePoint`). -/
def ReachedBase (t : Table) (b : BaseRecord) (l : Line) : Prop :=
  ∃ w, ReachedWhole t w ∧ w.base = (l, b)

/-- A reached line of a lane (a draft among them), with the base's record that
the next act at it reads (law 3). -/
def ReachedLane (t : Table) (b : BaseRecord) (l : Line) : Prop :=
  ∃ w n, ReachedWhole t w ∧ w.base.2 = b ∧ w.lanes.line n = some l

/-- **A reached state**: the state of a reached line, of the base or of a
lane. -/
def Reached (t : Table) (s : State) : Prop :=
  ∃ b l, (ReachedBase t b l ∨ ReachedLane t b l) ∧ l.state = s

/-- The world of the lane `n` before any act: its empty line, which says its
number (D2), with no bytes beside it, and the index `i`. -/
def World.emptyLane {ι : Type} (n : Nat) (i : ι) : World ι :=
  ⟨⟨{ line := .lane n }, []⟩, [], i⟩

/-- **(Edition 4, D15, K331) A reached world** (laws 46 to 48): a lane's line
with the bytes beside it, run by the world's step (`World.step`) from the
lane before any act and no bytes, under the base's record `b`, each act the
next act at the line it arrives at: that line is a reached line of a lane
under `b`, and the act is judged at a base point that exists in `b` (the
lane's half of `nextActAt`, `NextAct.lean`, K330, said here since
`NextAct.lean` imports this file). The bytes come only by the world's steps
from none, and the line it ends at is a reached line of a lane. -/
def ReachedWorld {ι : Type} (t : Table) (b : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) : Prop :=
  ∃ (n : Nat) (i : ι) (h : List (Act × List Nat)),
    w = World.run t b fold (World.emptyLane n i) h ∧
    ReachedLane t b w.line ∧
    ∀ (k : Nat) (hk : k < h.length),
      ReachedLane t b (World.run t b fold (World.emptyLane n i) (h.take k)).line ∧
      (judgingPoint t (World.run t b fold (World.emptyLane n i) (h.take k)).line.state
        (h[k]'hk).1).base < b.length

/-- The kinds the base's policy and its record of the persons are read from
(`policyOf`): run 3's `isPolicyKind`. -/
def Kind.readByPolicy (k : Kind) : Bool :=
  k == .signInWay || k == .key || k == .lendMax || k == .vault || k == .cap ||
    k == .globalRule || k == .lanesBy || k == .agentOf || k == .maker ||
    -- edition 4 (D8)
    k == .lanesPace || k == .doorDistances

/-- Every item the policy is read from sits in the policy or in a person's
record (run 3's `BaseStart`, as a check). -/
def policyPlaced (s : State) : Bool :=
  s.started.all (fun it =>
    !it.kind.readByPolicy || it.place == .policy || it.place.owner?.isSome)

/-! ## The invariants (stated; their proofs are stage 3's, `R4/briefs/3-contract.md`)

Each is claimed for `Table.v3` and `Table.v5`. -/

/-- Laws 3 and 5, the fold of run 3's lane forms: a reached lane is the line
that a run under the base's newest record gives from the empty line. Each act
read the base at a point that existed when it arrived (law 5), and the base's
record only grows, so that point reads the same in the newest record. -/
def aLaneRunsUnderItsBaseRecord (t : Table) : Prop :=
  ∀ b l, ReachedLane t b l → ∃ (n : Nat) (h : List Act), l = run t b { line := .lane n } h

/-- Laws 17 and 34 (§11: an ownership sits on the fixed path; no right
reaches it, law 28). Every ownership of a reached state sits on the fixed
path. Run 3's `NoOwnPart` (`Proofs/Laws/A_Record_Proofs4.lean:109`). -/
def ownershipsSitOnTheFixedPath (t : Table) : Prop :=
  ∀ s, Reached t s → ∀ it ∈ s.started, it.kind = .ownership → it.place = .fixed

/-- §7, §11 and law 25 (what is lent hangs on its source and sits in no slot;
what lasts until it is replaced sits in a slot; anything else does neither).
Every item of a reached state has the shape its kind lasts by. Run 3's
`shaped_reached` (`Proofs/Laws/D_Owners_Proofs3.lean:56`), there of a lane
only. -/
def everyItemHasItsShape (t : Table) : Prop :=
  ∀ s, Reached t s → ∀ it ∈ s.started, it.shaped = true

/-- Laws 3, 7, 22 and 56: the base's invariant. In a reached base every item
the policy is read from sits in the policy or in a person's record, the state
is sound, and the newest point of its record is the policy it holds. Run 3's
`inv_runBase` (`Proofs/Laws/B_Judging_Proofs2.lean:256`), there from any
`BaseStart` sound state. -/
def theBaseStaysPlacedAndSound (t : Table) : Prop :=
  ∀ b l, ReachedBase t b l →
    policyPlaced l.state = true ∧ l.state.sound = true ∧ b.getLast? = some (policyOf l.state)

/-- Law 18: "a person holds one ownership in a lane at a time" (K256). In a
reached state, of the base or of a lane, no person holds two live
ownerships. -/
def aPersonHoldsOneOwnership (t : Table) : Prop :=
  ∀ s, Reached t s → ∀ p : Nat,
    (s.started.filter (fun it =>
      it.kind == .ownership && it.holder == .person p && !s.ended.contains it.id)).length ≤ 1

/-- Laws 17, 18, 25, 54 (`State.wellMade`: ids differ, shapes, what hangs comes
from an earlier ownership or permission, one owner slot, the owner state says
who owns, one seat a person). Every reached state is well made: D's
`aWellMadeStateStaysWellMade`, said of reached states. -/
def everyReachedStateIsWellMade (t : Table) : Prop :=
  ∀ s, Reached t s → s.wellMade = true

/-! ### Stated in run 5, stage 1, change 2 (what the ten tries' proofs lack)

Each is a part of a well-made state, or a fact of the record, said on its own
so that a prover can ask for it by name. Their proofs, where given, are in
`Proofs/Ed4/`; `R5/contract-report.md` says which. -/

/-- (J, laws 2 and 54) The ids of a reached state's started items differ. -/
def startedIdsDiffer (t : Table) : Prop :=
  ∀ s, Reached t s → distinct (s.started.map (·.id)) = true

/-- (J, laws 39 and 53) Every ended id of a reached state is the id of a
started item, and that item is not a row: a row is replaced, never ended. -/
def everyEndedIdIsOfAStartedItemNotARow (t : Table) : Prop :=
  ∀ s, Reached t s → ∀ e ∈ s.ended, ∃ it ∈ s.started, it.id = e ∧ it.kind ≠ .row

/-- (T, laws 1, 2, 54) Every item a reached line has started was started by an
act its record keeps as taken. -/
def everyStartedItemHasItsTakenAct (t : Table) : Prop :=
  ∀ b l, (ReachedBase t b l ∨ ReachedLane t b l) → ∀ it ∈ l.state.started,
    ∃ j ∈ l.record, j.verdict = .taken ∧ j.act.starts.any (·.id == it.id) = true

/-- (D, law 25, C2, C3) What hangs in a reached state hangs on an item started
before it, and that item is an ownership, a given, a lent, a hand (for a lent
piece) or a right to make lanes (`hangsOnEarlier`); claimed for `Table.v5`. -/
def whatHangsHangsOnAnEarlierSource (t : Table) : Prop :=
  ∀ s, Reached t s → hangsOnEarlier s.started [] = true

/-- (Laws 17, 18) The owner state of a reached state says who owns: its seats
are the live ownerships (`State.ownersAsSaid`), a theorem where
`everyReachedStateIsWellMade` holds. -/
def everyReachedStateHasItsOwnersAsSaid (t : Table) : Prop :=
  ∀ s, Reached t s → s.ownersAsSaid = true

/-- (Laws 17, 55) An ownership started in a reached state sits beside an owner
state: the act that starts the first ownership starts its owner state. -/
def anOwnershipSitsBesideAnOwnerState (t : Table) : Prop :=
  ∀ s, Reached t s → s.started.any (·.kind == .ownership) = true →
    (ownerState s.started).isSome = true

/-- (§7, law 59; K339) A voice of a reached state sits in no slot. -/
def voicesSitInNoSlot (t : Table) : Prop :=
  ∀ s, Reached t s → ∀ it ∈ s.started, it.kind = .voice → it.slot = none

/-! ## Proved: the first states are reached -/

/-- **(Edition 4)** The empty base is reached. -/
theorem reachedEmptyBase {t : Table} :
    ReachedBase t [policyOf { line := .base }] ⟨{ line := .base }, []⟩ :=
  ⟨_, ⟨[], [], rfl, rfl⟩, rfl⟩

theorem reachedEmptyBaseState {t : Table} : Reached t { line := .base } :=
  ⟨_, _, Or.inl reachedEmptyBase, rfl⟩

/-- A lane's empty line, saying its number, is reached beside the empty base. -/
theorem reachedEmptyLane {t : Table} (n : Nat) (hn : (n != t.code.baseLane) = true) :
    ReachedLane t [policyOf { line := .base }] ⟨{ line := .lane n }, []⟩ := by
  refine ⟨_, n, ⟨[n], [], rfl, rfl⟩, rfl, ?_⟩
  simp [Whole.empty, Whole.run, Store.line, List.filter_cons, hn]

end Machine

/-! ## The definition is not empty

The four cases of the brief, run under `Table.v3` and `Table.v5`. Ids are
written as the gate makes them under `Table.v5` (`⟨act id, index⟩`), so one
history serves both tables. -/

namespace Machine.ReachedExamples

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }

/-- Person 4's agent 9, made from her (law 60). -/
def ag9 : Sender := { who := .agent ⟨4, 9⟩, verifier := 7 }

/-- One owner, person 1, with her key; person 4 has signed in and holds no
key. -/
def d1 : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4)] }

#guard d1.ok
theorem d1_ok : d1.ok = true := by decide

/-- A making act: the lane, one ownership for `owner`, its owner state. -/
def mk (s : Sender) (v owner : Nat) (base : Nat := 0) : Act :=
  let i : ActId := .picked s.who 0 v
  { id := i, sender := s, place := .fixed, stamp := { base := base },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner,
                 payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

/-- The ownership a making act starts. -/
def seatOf (s : Sender) (v : Nat) : Id := ⟨.picked s.who 0 v, 1⟩

/-- A row into cell (1, 1) of part 5, standing on `src`. -/
def wr (s : Sender) (v : Nat) (src : Id) : Act :=
  let i : ActId := .picked s.who 0 v
  { id := i, sender := s, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := s.who,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some src }],
    standsOn := [src] }

/-- Person `p` adds her first key, in her own record (laws 32, 56). -/
def addKey (p v k : Nat) : Act :=
  let i : ActId := .picked (.person p) 0 v
  { id := i, sender := pers p, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .key, holder := .person p, payload := .body (.num k) }] }

/-- Owner 1 gives person 4 a right to make lanes, in her record (law 55). -/
def giveMaker : Act :=
  let i : ActId := .picked (.person 1) 0 641
  { id := i, sender := pers 1, place := .person 4,
    starts := [{ id := ⟨i, 0⟩, kind := .maker, holder := .person 4, payload := .body .none }],
    standsOn := [101] }

/-- Person 4 says agent 9 is hers (law 60). -/
def hers : Act :=
  let i : ActId := .picked (.person 4) 0 670
  { id := i, sender := pers 4, place := .person 4,
    starts := [{ id := ⟨i, 0⟩, kind := .agentOf, holder := .agent ⟨4, 9⟩,
                 payload := .body .none }] }

/-- Person 4 lends her right to make lanes to agent 9 (law 55). -/
def lendMaker : Act :=
  let i : ActId := .picked (.person 4) 0 672
  let src : Id := ⟨.picked (.person 1) 0 641, 0⟩
  { id := i, sender := pers 4, place := .person 4,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩, payload := .body .none,
                 src := some src, hangs := true }],
    standsOn := [src] }

/-- The four histories. -/
def hEmpty : List Arrival := []
def hWrite : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 (wr (pers 1) 20 (seatOf (pers 1) 10))]
def hKey : List Arrival := [.base (addKey 4 650 44)]
/-- The base takes the three acts; each changes a person's record, so the
base's record has four points, and the making act is stamped at the last. -/
def hDraft : List Arrival :=
  [.base giveMaker, .base hers, .base lendMaker, .lane 5 (mk ag9 10 4 (base := 3))]

def wOf (t : Table) (h : List Arrival) : Whole := Whole.run t (Whole.begin d1 [5]) h

/-- The Bool half of `ReachedWhole` for these histories. -/
def ok (t : Table) (h : List Arrival) : Bool :=
  d1.ok && Whole.pointsExist t (Whole.begin d1 [5]) h

def laneOf (t : Table) (h : List Arrival) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩

def owners (s : State) : List Party :=
  (s.started.filter (fun it => it.kind == .ownership && !s.ended.contains it.id)).map (·.holder)

def allTaken (l : Line) : Bool := l.record.all (·.verdict == .taken)

def tables : List Table := [Table.v3, Table.v5]

-- the empty line is reached
#guard tables.all fun t => ok t hEmpty && laneOf t hEmpty == ⟨{}, []⟩

-- a lane with one owner and one write: both acts taken, one owner, one row
#guard tables.all fun t =>
  ok t hWrite && allTaken (laneOf t hWrite) && (laneOf t hWrite).record.length == 2 &&
    owners (laneOf t hWrite).state == [.person 1] &&
    ((laneOf t hWrite).state.started.filter (·.kind == .row)).length == 1

-- the base after one key: taken, and the newest point holds person 4's key
#guard tables.all fun t =>
  ok t hKey && allTaken (wOf t hKey).base.1 && (wOf t hKey).base.1.record.length == 1 &&
    (wOf t hKey).base.2.getLast?.any (fun p => p.keys.contains (4, 44))

-- a draft lane made by agent 9 on its lend in the base: the base took the
-- three acts, the lane took the making, and person 4 is its one owner
#guard tables.all fun t =>
  ok t hDraft && allTaken (wOf t hDraft).base.1 && (wOf t hDraft).base.1.record.length == 3 &&
    allTaken (laneOf t hDraft) && (laneOf t hDraft).record.length == 1 &&
    owners (laneOf t hDraft).state == [.person 4]

-- the deploy is placed as run 3's `placedStart` and `BaseStart` ask
#guard policyPlaced d1.state
#guard d1.state.started.all (fun it =>
  (!it.kind.onFixedPath || it.place == .fixed) && (!it.kind.onAPart || it.place.isPart))

-- and the hypotheses of the invariants hold together on the reached states
#guard tables.all fun t =>
  [laneOf t hWrite, laneOf t hDraft, (wOf t hKey).base.1, (wOf t hDraft).base.1].all
    (fun l => l.state.wellMade)

/-! ### Edition 4 (D1, D2): the reached definition, from the empty machine

The examples above run beside a written deploy (`Whole.begin d1`), as the
pairs do; they are kept for the pairs. These run the definition itself. The
base's first acts by road (b) (answer B; laws 16, 23, 31, 56): person 1's
first key (11), unsigned, with the deploy's outcome; her seat and the base's
first owner state, signed with it; her voice; the act that adds sign-in way 7
on it; then the door's vault entries for persons 1 and 4, through way 7. Ids
are the ones the gate makes, picked at the base (lane `Code.baseLane`, 0); a
lane's acts pick theirs at lane 5. -/

def p1 (v : Nat) : ActId := .picked (.person 1) 0 v
def atDeploy (key : Option Nat := none) : Sender := { who := .person 1, key := key, deploy := true }

def firstKey1 : Act :=
  { id := p1 1, sender := atDeploy, place := .person 1,
    starts := [{ id := ⟨p1 1, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 11) }] }

def seat1 : Id := ⟨p1 2, 0⟩
def state1 : Id := ⟨p1 2, 1⟩

def seated1 : Act :=
  { id := p1 2, sender := atDeploy (some 11), place := .fixed,
    starts := [{ id := seat1, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := state1, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

def way7 (v : List Id) : Act :=
  { id := p1 4, sender := atDeploy, place := .policy,
    starts := [{ id := ⟨p1 4, 0⟩, kind := .signInWay, holder := .person 1,
                 payload := .body (.num 7) }],
    standsOn := v }

def voiceFor7 : Act :=
  { id := p1 3, sender := atDeploy (some 11), place := .fixed,
    starts := [{ id := ⟨p1 3, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (way7 [])) (some state1), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }

def door (p v : Nat) : Act :=
  let i : ActId := .picked .system 0 v
  { id := i, sender := { who := .system, verifier := 7 }, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .vault, holder := .person p, payload := .body .none }] }

def firstActs : List Arrival :=
  [.base firstKey1, .base seated1, .base voiceFor7, .base (way7 [⟨p1 3, 0⟩]), .base (door 1 5),
   .base (door 4 6)]

def wE (t : Table) (h : List Arrival) : Whole := Whole.run t (Whole.empty t [5]) (firstActs ++ h)
def okE (t : Table) (h : List Arrival) : Bool :=
  Whole.pointsExist t (Whole.empty t [5]) (firstActs ++ h)
def laneE (t : Table) (h : List Arrival) : Line := ((wE t h).lanes.line 5).getD ⟨{}, []⟩

/-- A making act at lane 5, its id picked at lane 5, at the base's point `b`. -/
def mk5 (s : Sender) (v owner b : Nat) : Act :=
  let i : ActId := .picked s.who 5 v
  { id := i, sender := s, place := .fixed, stamp := { base := b },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner,
                 payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

def wr5 (s : Sender) (v : Nat) (src : Id) : Act :=
  let i : ActId := .picked s.who 5 v
  { id := i, sender := s, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := s.who,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some src }],
    standsOn := [src] }

-- the base's first acts are taken from the empty base under both tables, and
-- leave her key, way 7 and both persons signed in; no item is `:system`'s
#guard tables.all fun t =>
  okE t [] && allTaken (wE t []).base.1 && (wE t []).base.1.record.length == 6 &&
    (wE t []).base.2.getLast?.any (fun p =>
      p.ways == [7] && p.keys == [(1, 11)] && p.signedIn == [1, 4]) &&
    !(wE t []).base.1.state.started.any (·.holder == .system)

-- (D10) the base's six acts are kept at points that existed: 0, 1, 1, 1, 2, 3
#guard tables.all fun t => (wE t []).base.1.record.map (·.point.base) == [0, 1, 1, 1, 2, 3]

-- a lane made at lane 5 at the base's newest point, and one write there: both
-- taken
#guard tables.all fun t =>
  let h : List Arrival :=
    [.lane 5 (mk5 (pers 1) 10 1 4),
     .lane 5 { wr5 (pers 1) 20 ⟨.picked (.person 1) 5 10, 1⟩ with stamp := { base := 4 } }]
  okE t h && allTaken (laneE t h) && (laneE t h).record.length == 2

-- (D2) the same making act with its id picked at lane 0 is refused at lane 5
#guard tables.all fun t =>
  (laneE t [.lane 5 { mk5 (pers 1) 10 1 4 with id := .picked (.person 1) 0 10 }]).verdicts ==
    [.refused .code]

/-- Proved: the empty base, and an empty lane, are reached. -/
example (t : Table) : Reached t { line := .base } := reachedEmptyBaseState
example : Reached Table.v5 { line := .lane 5 } := ⟨_, _, Or.inr (reachedEmptyLane 5 rfl), rfl⟩

end Machine.ReachedExamples
