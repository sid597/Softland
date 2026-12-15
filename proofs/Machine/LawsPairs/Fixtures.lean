import Machine.LawsDefs
import Machine.Pairs

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## Fixtures -/

/-- A row of value `v` into cell (1, `c`) of a part. -/
def rowIn (id : Id) (s : Sender) (part : Nat) (src : Id) (c : Nat) (v : Nat := 1)
    (stamp : Stamp := {}) : Act :=
  { id := own s id, sender := s, place := .part part, stamp := stamp,
    starts := [{ id := id, kind := .row, holder := s.who, payload := .body (.row (.value v)),
                 slot := some (1, c), src := some src }],
    standsOn := [src] }

/-- The one thing that `a` starts. -/
def firstStart (a : Act) : Start :=
  a.starts.headD { id := 0, kind := .row, holder := .system, payload := .body .none }

/-- A and B give `act` their voices, in a lane with signatures on, and A sends
it signed. -/
def passSigned (act : List Id → Act) : List Act :=
  [voice 811 1 101 (act []) (some 100) (some 11),
   voice 812 2 102 (act []) (some 100) (some 12), act [811, 812]]

/-- The owner state of A, B and C with one more owner, person `p`. -/
def osPlus (p : Nat) (signatures : Bool) : OwnerState :=
  { seats := threeOwners ++ [⟨104, p, 1⟩], T := 2, timer := none, signatures := signatures }

/-- The owner act that adds person `p` as a fourth owner. -/
def addOwner (p : Nat) (signatures : Bool) (v : List Id) : Act :=
  ownerAct 900 (me 1) 100 (osPlus p signatures) v [⟨104, p, 1⟩]

/-- `removesBySilence`, by evaluation. -/
def silent (started : List Item) (sent : List Sent) (now : Stamp) (a : Act) (os : OwnerState) :
    Bool :=
  !a.ends.isEmpty && a.starts.length == 1 &&
  a.ends.all (fun o => os.seats.any (fun seat =>
    seat.id == o && timedOut .v3 started sent os.timer now seat.person)) &&
  startsState a == some { os with
    seats := os.seats.filter (fun seat => !a.ends.contains seat.id),
    T := min os.T (((os.seats.filter (fun seat => !a.ends.contains seat.id)).map
      (·.weight)).foldl (· + ·) 0) } &&
  (os.family.silence (os.personsOf a.ends)).wins (votersOf a started)

/-- `isRemovalBySilence`, by evaluation. -/
def silentIn (s : State) (now : Stamp) (a : Act) : Bool :=
  (ownerState s.started).any (fun x => silent s.started s.sent now a x.2)

/-- A's "I am here", signed with her key 11. -/
def hereA : Act := here 712 1 101 {} 7 (some 11)

/-- A rule on part 5: no value over 5. -/
def ruleAt5 : Act := control 341 (me 1) 101 5 .rule (.rule (.valueAtMost 5))

/-- Whether B's time has run out at time `now`, with the timer at 10. -/
def bIsOut (h : List Act) (now : Nat) : Bool :=
  let s := (run .v3 b0 lane3t h).state
  timedOut .v3 s.started s.sent (some 10) { time := now } 2

/-- A limit of 2 on part 5. -/
def limit2 : Act := control 340 (me 1) 101 5 .limit (.num 2)

/-- `backedByTheirOwners`, by evaluation. -/
def backed (l : Line) (now : Stamp) (a : Act) : Bool :=
  match ownerState l.state.started with
  | none => false
  | some (x, os) =>
    (citedVoices a l.state.started).all (fun v =>
      stands l.state.started l.state.ended v.id &&
      v.payload == .names (contentOf a) (some x) &&
      os.seats.any (fun seat =>
        v.src == some seat.id && v.holder == .person seat.person &&
        l.record.any (fun j =>
          j.verdict == .taken && j.act.sender.who == .person seat.person &&
          j.act.starts.any (fun st => st.kind == .voice && st.id == v.id)))) &&
    (os.family.wins (votersOf a l.state.started) || silent l.state.started l.state.sent now a os)

end Machine.LawsPairs
