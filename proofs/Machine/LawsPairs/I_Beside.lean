import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.I_Beside

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## I. Beside the lines -/

/-- A second upload of D's, into another cell. -/
def up2 : Act :=
  { id := own (me 4) 403, sender := me 4, place := .part 5,
    starts := [{ id := 403, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1) (some 78)), slot := some (1, 2),
                 src := some 301 },
               { id := 404, kind := .hold, holder := .person 4, payload := .body .none,
                 src := some 403 }],
    standsOn := [301] }

-- readingBytesNeedsSee: D may see part 5 and reads the bytes; agent 9 may not
#guard (world [1, 2, 3] [g1, up]).read (.person 4) 401 == some [1, 2, 3]
#guard (world [1, 2, 3] [g1, up]).read (.agent 9) 401 == none
#guard (world [1, 2, 3] [g1, up]).read (.person 1) 401 == some [1, 2, 3]
-- the hold names row 400, which carries a digest, in part 5
#guard (find (world [1, 2, 3] [g1, up]).line.state.started 401).map (·.src) == some (some 400)
#guard (find (world [1, 2, 3] [g1, up]).line.state.started 400).map (·.place) == some (.part 5)
-- a row's id reads nothing; an erased hold reads nothing, even for its writer
#guard (world [1, 2, 3] [g1, up]).read (.person 4) 400 == none
#guard (world [1, 2, 3] [g1, up, endOf 402 (me 4) (.part 5) [401]]).read (.person 4) 401 == none

-- aHoldIsMadeOnlyByUploading: a hold with no row, and a hold on a row that
-- carries no digest, are refused; the writer of bytes that an agent uploads is
-- the person at the root of its lend
#guard (stateOf [g1]).wellMade == true
#guard judge .v3 b0 (stateOf [g1]) up == .taken
#guard verdicts .v3 b0 lane3 [g1, up] == [T, T]
-- the agent's row is written under lend 302, whose top holder is D
#guard rootHolder (stateOf [g1, g2]).started 10 302 == some (.person 4)
#guard (stateOf [g1, g2]).wellMade == true
#guard verdicts .v3 b0 lane3 [g1, { up with starts := up.starts.drop 1 }] == [T, R .live]  -- edition 3: law 59 (C5), was R .backed
#guard verdicts .v3 b0 lane3
  [g1, { up with starts := (rowIn 400 (me 4) 5 301 1).starts ++ up.starts.drop 1 }] ==
  [T, R .backed]
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.person 4)] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.agent 9)] == [T, T, R .backed]

-- bytesAreKeptOnlyForATakenUpload: a taken upload keeps its bytes; a refused
-- one keeps none; a row that only names a digest keeps none
#guard (world [1, 2, 3] [g1, up]).bytes == [(401, [1, 2, 3])]
#guard (world [1, 2, 3] [up]).bytes == []
#guard !(world [1, 2, 3] [g1, up]).line.state.ended.contains 401
-- an agent's taken upload keeps its bytes too (the store does not drop them)
#guard (world [5] [g1, g2, agentUp (.person 4)]).bytes == [(411, [5])]
#guard (world [5] [g1, g2, agentUp (.person 4)]).read (.person 4) 411 == some [5]
#guard (world [1, 2, 3] [g1, { up with starts := up.starts.take 1 }]).line.verdicts == [T, T]
#guard (world [1, 2, 3] [g1, { up with starts := up.starts.take 1 }]).bytes == []

-- erasingOneHoldRemovesNoOther: D erases the first of her two holds
#guard (world [7] [g1, up, up2]).bytes == [(401, [7]), (404, [7])]
#guard (world [7] [g1, up, up2, endOf 402 (me 4) (.part 5) [401]]).bytes == [(404, [7])]
-- a refused erase removes nothing
#guard (world [7] [g1, up, up2, endOf 420 (me 1) (.part 5) [401] [101]]).bytes ==
  [(401, [7]), (404, [7])]

-- bytesAndAVaultEntryAreErasedByTheirPersonOrByT: D erases her own bytes; one
-- owner alone does not; A and B by T do. D erases her own vault entry; one
-- owner of the base alone does not; A and B by T do.
#guard (stateOf [g1, up]).wellMade == true
#guard verdicts .v3 b0 lane3 [g1, up, endOf 402 (me 4) (.part 5) [401]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, up, endOf 420 (me 1) (.part 5) [401] [101]] == [T, T, R .backed]
#guard (verdicts .v3 b0 lane3 (hErase true)).getLast? == some T
#guard base3 [endOf 654 (me 4) (.person 4) [97]] == [T]
#guard base3 [endOf 654 (me 1) (.person 4) [97] [101]] == [R .backed]
#guard base3 (passBase (fun v => endOf 654 (me 1) (.person 4) [97] v)) == [T, T, T]

-- ... and when the owners have let voices outlive their state (law 53), an
-- erase citing voices given under the old state is taken; with the default on,
-- the same erase is refused
def osKeepI : OwnerState := { os3 2 with voiceDiesWithState := false }
def keepI (os : OwnerState) (v : List Id) : Act := ownerAct 612 (me 2) 100 os v
def erI (v : List Id) : Act := endOf 420 (me 1) (.part 5) [401] v
def histI (os : OwnerState) : List Act :=
  [g1, up, voice 421 1 101 (erI []) (some 100), voice 422 2 102 (erI []) (some 100),
   voice 613 2 102 (keepI os []) (some 100), voice 614 3 103 (keepI os []) (some 100),
   keepI os [613, 614]]
#guard verdicts .v3 b0 lane3 (histI osKeepI ++ [erI [421, 422]]) == List.replicate 8 T
-- (run 5, after the read: law 59, D13) her dead voices count for nothing and
-- she names no ownership, so D's hold is answered as one that is not there
#guard (verdicts .v3 b0 lane3 (histI (os3 2) ++ [erI [421, 422]])).getLast? == some (R .live)
#guard (stateOf (histI osKeepI)).wellMade == true

end Machine.LawsPairs

/-! ## I on reached lines (run 4, stage 3)

Each statement's pair at lane 5 of a machine a `Deploy.ok` deploy begins
(`ok t h` is the Bool half of `ReachedWhole`; `point t h a` the Bool half of
`nextActAt` at a lane). A world is lane 5's line from its empty start, with
the bytes each act uploads, under the base's record (no act at the base).
Ids are written as `Table.v5` makes them, so one history serves `Table.v3`
and `Table.v5`. Person 1 makes the lane and owns it (seat `S`) and gives
person 4 every right on part 5 (`G`); person 5 holds nothing. Probe:
`proofs/.lake/scratch/H_I/probe.lean`. -/

namespace Machine.LawsPairs.I4

open Machine Machine.Laws

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def eD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }
def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def S : Id := mid (pers 1) 10 1
def give (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
/-- An upload: a row that names the bytes by digest 77, and a hold on it. -/
def upload (s : Sender) (v part : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .row, holder := s.who,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some src },
               { id := mid s v 1, kind := .hold, holder := s.who, payload := .body .none,
                 src := some (mid s v) }], standsOn := [src] }
def endOf (s : Sender) (v : Nat) (pl : Place) (ends standsOn : List Id) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := standsOn }

def wOf (t : Table) (h : List Act) : Whole := Whole.run t (Whole.begin eD [5]) (h.map (.lane 5))
def ok (t : Table) (h : List Act) : Bool :=
  eD.ok && Whole.pointsExist t (Whole.begin eD [5]) (h.map (.lane 5))
def lineOf (t : Table) (h : List Act) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def bOf (t : Table) (h : List Act) : BaseRecord := (wOf t h).base.2
def vs (t : Table) (h : List Act) : List Verdict := (lineOf t h).verdicts
def point (t : Table) (h : List Act) (a : Act) : Bool :=
  ok t h && decide ((judgingPoint t (lineOf t h).state a).base < (bOf t h).length)
def worldOf (t : Table) (bytes : List Nat) (h : List Act) : World Nat :=
  World.run t (bOf t []) (fun n _ => n + 1) ⟨⟨{}, []⟩, [], 0⟩ (h.map (fun a => (a, bytes)))
def tables : List Table := [Table.v3, Table.v5]

def full : Right := ⟨5, true, true, true⟩
def G : Id := mid (pers 1) 20
def hG : List Act := [mk (pers 1) 10 1, give (pers 1) 20 S (.person 4) full]
def up := upload (pers 4) 70 5 G
/-- The hold `up` starts, under the id the gate makes. -/
def H : Id := mid (pers 4) 70 1
def upNoRow : Act := { up with starts := up.starts.drop 1 }
def erase4 := endOf (pers 4) 71 (.part 5) [H] [G]
def erase5 := endOf (pers 5) 71 (.part 5) [H] []

-- the world's line is the reached lane
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up])).line == lineOf t (hG ++ [up])

-- readingBytesNeedsSee: person 4 reads the bytes, person 5 (no see) does not
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up])).read (.person 4) H == some [1, 2]
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up])).read (.person 5) H == none
#guard (find (worldOf .v5 [1, 2] (hG ++ [up])).line.state.started H).map (·.src) ==
  some (some (mid (pers 4) 70))

-- aHoldIsMadeOnlyByUploading: the upload is taken; a hold that names no row
-- of its act is refused
#guard tables.all fun t => point t hG up && vs t (hG ++ [up]) == [.taken, .taken, .taken]
#guard vs .v5 (hG ++ [upNoRow]) == [.taken, .taken, .refused .backed]
#guard vs .v3 (hG ++ [upNoRow]) == [.taken, .taken, .refused .live]
#guard judge .v5 (bOf .v5 hG) (lineOf .v5 hG).state up == .taken

-- bytesAreKeptOnlyForATakenUpload: the taken upload keeps its bytes under the
-- made id of its hold; the refused one keeps none
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up])).bytes == [(H, [1, 2])]
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [upNoRow])).bytes == []

-- erasingOneHoldRemovesNoOther and bytesAndAVaultEntryAreErasedByTheirPersonOrByT:
-- person 4 erases her own hold, taken, and its bytes are gone; person 5's
-- erasure of it is refused, and the bytes stay
#guard tables.all fun t => point t (hG ++ [up]) erase4 &&
  vs t (hG ++ [up, erase4]) == [.taken, .taken, .taken, .taken]
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up, erase4])).bytes == []
#guard tables.all fun t => vs t (hG ++ [up, erase5]) == [.taken, .taken, .taken, .refused .live]
#guard tables.all fun t => (worldOf t [1, 2] (hG ++ [up, erase5])).bytes == [(H, [1, 2])]
-- the hypotheses hold together: the erasure is taken at a reached line, ends
-- a hold the line holds, and its holder sent it
#guard judge .v5 (bOf .v5 (hG ++ [up])) (lineOf .v5 (hG ++ [up])).state erase4 == .taken &&
  (find (lineOf .v5 (hG ++ [up])).state.started H).any
    (fun it => it.kind == .hold && it.holder == .person 4)

end Machine.LawsPairs.I4

/-! ### Run 4, stage 3, second mend: the breaker's draft lane, now caught

`Reached.lean`'s `hDraft`: agent ⟨4, 9⟩ made lane 5 on person 4's lend in the
base. It uploads: a row under that lend, and the hold. The core takes the
hold held by person 4 and refuses it held by the agent. The lane has not
started the lend; the base's record names person 4 for it, so the mended last
clause holds of the taken upload (history of
`.lake/scratch/I_Beside/Break4.lean`). -/

namespace Machine.LawsPairs.I4b

open Machine Machine.Laws Machine.ReachedExamples

def lendMk : Id := ⟨.picked (.person 4) 0 672, 0⟩
def upId : ActId := .picked (.agent ⟨4, 9⟩) 0 50
def upRow : Start :=
  { id := ⟨upId, 0⟩, kind := .row, holder := .agent ⟨4, 9⟩,
    payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some lendMk }
def upHold : Start :=
  { id := ⟨upId, 1⟩, kind := .hold, holder := .person 4, payload := .body .none,
    src := some ⟨upId, 0⟩ }
def up : Act :=
  { id := upId, sender := ag9, place := .part 5, stamp := { base := 3 },
    starts := [upRow, upHold], standsOn := [lendMk] }
def upAgent : Act := { up with starts := [upRow, { upHold with holder := .agent ⟨4, 9⟩ }] }

def wD : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hDraft
def bD : BaseRecord := wD.base.2
def lD : Line := (wD.lanes.line 5).getD ⟨{}, []⟩

#guard lD.record.map (·.verdict) == [.taken]
#guard judge Table.v5 bD lD.state up == .taken
#guard judge Table.v5 bD lD.state upAgent != .taken
-- the lane has not started the lend: run 3's clause found no root
#guard (find lD.state.started lendMk).isNone
#guard rootHolder lD.state.started (lD.state.started.length + 1) lendMk == none
-- the base's record names person 4 for it: the mended clause's right side
#guard (bD.at (judgingPoint Table.v5 lD.state up).base).makers.contains
  (lendMk, ag9.who, 4)
-- and names no one else for it, so a hold held by the agent would not meet it
#guard ((bD.at (judgingPoint Table.v5 lD.state up).base).makers.filter
  (fun m => m.1 == lendMk && m.2.1 == ag9.who)).map (·.2.2) == [4]

end Machine.LawsPairs.I4b

/-! ### Run 5, stage 3 (edition 4): the writer of an agent's bytes (law 47,
3rd A, D3), and a reached world (D15)

On the machine begun empty (`firstActs`, road (b)): person 1 says at the base
that agent ⟨1, 9⟩ is hers; at lane 5 she makes the lane and gives person 4
every right on part 5 (`G`); person 4 lends see and write on part 5 to the
agent (a lend to someone else's agent). The agent uploads on that lend: its
hold held by person 1 (whose agent it is) is taken, held by person 4 (the
root of its lend) refused. Twin: with no fact of whose agent it is, the root
of its lend is the writer, and person 1 is refused. -/

namespace Machine.LawsPairs.I5

open Machine Machine.Laws Machine.ReachedExamples

def lid (v : Nat) : ActId := .picked (.person 1) 5 v
def pid (v : Nat) : ActId := .picked (.person 4) 5 v
def S : Id := ⟨lid 10, 1⟩
def G : Id := ⟨lid 20, 0⟩
def L : Id := ⟨pid 30, 0⟩
def B : Nat := 5

/-- Person 1 says agent ⟨1, 9⟩ is hers, in her record at the base (law 60). -/
def hers1 : Act :=
  let i : ActId := .picked (.person 1) 0 670
  { id := i, sender := pers 1, place := .person 1,
    starts := [{ id := ⟨i, 0⟩, kind := .agentOf, holder := .agent ⟨1, 9⟩,
                 payload := .body .none }] }
def ag19 : Sender := { who := .agent ⟨1, 9⟩, verifier := 7 }

def mkL : Act := mk5 (pers 1) 10 1 B
def giveG : Act :=
  { id := lid 20, sender := pers 1, place := .part 5, stamp := { base := B },
    starts := [{ id := G, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some S }],
    standsOn := [S] }
def lend4 : Act :=
  { id := pid 30, sender := pers 4, place := .part 5, stamp := { base := B },
    starts := [{ id := L, kind := .lent, holder := .agent ⟨1, 9⟩,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some G, hangs := true }],
    standsOn := [G] }
def aid (v : Nat) : ActId := .picked (.agent ⟨1, 9⟩) 5 v
/-- The agent's upload on `L`: a row naming digest 77, and a hold held by `w`. -/
def agUp (w : Party) : Act :=
  { id := aid 40, sender := ag19, place := .part 5, stamp := { base := B },
    starts := [{ id := ⟨aid 40, 0⟩, kind := .row, holder := .agent ⟨1, 9⟩,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some L },
               { id := ⟨aid 40, 1⟩, kind := .hold, holder := w, payload := .body .none,
                 src := some ⟨aid 40, 0⟩ }],
    standsOn := [L] }

def lanePart : List Act := [mkL, giveG, lend4]
def hKept : List Arrival := [.base hers1] ++ lanePart.map (Arrival.lane 5)
/-- Without `hers1` the base's record has one point fewer: the same acts,
stamped at its newest point. -/
def at4 (a : Act) : Act := { a with stamp := { base := 4 } }
def hNone : List Arrival := lanePart.map (fun a => Arrival.lane 5 (at4 a))

-- kept for person 1: her hold is taken, person 4's refused
#guard okE Table.v5 (hKept ++ [.lane 5 (agUp (.person 1))]) &&
  (laneE Table.v5 (hKept ++ [.lane 5 (agUp (.person 1))])).verdicts == List.replicate 4 .taken
#guard (laneE Table.v5 (hKept ++ [.lane 5 (agUp (.person 4))])).verdicts ==
  [.taken, .taken, .taken, .refused .backed]
-- kept for nobody: the root of its lend, person 4, is taken; person 1 refused
#guard okE Table.v5 (hNone ++ [.lane 5 (at4 (agUp (.person 4)))]) &&
  (laneE Table.v5 (hNone ++ [.lane 5 (at4 (agUp (.person 4)))])).verdicts == List.replicate 4 .taken
#guard (laneE Table.v5 (hNone ++ [.lane 5 (at4 (agUp (.person 1)))])).verdicts ==
  [.taken, .taken, .taken, .refused .backed]
-- the hypotheses hold together: the next act at a reached line, taken, starts
-- a hold, and the base keeps the agent for person 1 at its judging point
#guard okE Table.v5 hKept &&
  decide ((judgingPoint Table.v5 (laneE Table.v5 hKept).state (agUp (.person 1))).base <
    (wE Table.v5 hKept).base.2.length) &&
  judge Table.v5 (wE Table.v5 hKept).base.2 (laneE Table.v5 hKept).state (agUp (.person 1)) == .taken &&
  keptFor ((wE Table.v5 hKept).base.2.at
      (judgingPoint Table.v5 (laneE Table.v5 hKept).state (agUp (.person 1))).base).agents
    (.agent ⟨1, 9⟩) == some 1 &&
  ((Table.v5.idsOf (agUp (.person 1))).starts.any (·.kind == .hold))
#guard keptFor ((wE Table.v5 hNone).base.2.at
      (judgingPoint Table.v5 (laneE Table.v5 hNone).state (at4 (agUp (.person 4)))).base).agents
    (.agent ⟨1, 9⟩) == none

-- a reached world (D15): the lane's acts run by the world's step from the
-- empty lane and no bytes, under the base's record, give the reached lane;
-- the upload keeps its bytes under its hold, which person 1 and person 4 (who
-- see part 5) read, and an erase by the hold's holder removes them
def bK : BaseRecord := (wE Table.v5 hKept).base.2
def H : Id := ⟨aid 40, 1⟩
def erase1 : Act :=
  { id := lid 80, sender := pers 1, place := .part 5, stamp := { base := B },
    ends := [H], standsOn := [S] }
def wK (h : List Act) : World Nat :=
  World.run Table.v5 bK (fun n _ => n + 1) (World.emptyLane 5 0) (h.map (fun a => (a, [1, 2])))
#guard (wK (lanePart ++ [agUp (.person 1)])).line ==
  laneE Table.v5 (hKept ++ [.lane 5 (agUp (.person 1))])
#guard (wK (lanePart ++ [agUp (.person 1)])).bytes == [(H, [1, 2])]
#guard (wK (lanePart ++ [agUp (.person 1)])).read (.person 1) H == some [1, 2] &&
  (wK (lanePart ++ [agUp (.person 1)])).read (.person 4) H == some [1, 2]
#guard (wK (lanePart ++ [agUp (.person 1), erase1])).line.verdicts.getLast? == some .taken &&
  (wK (lanePart ++ [agUp (.person 1), erase1])).bytes == []

end Machine.LawsPairs.I5
