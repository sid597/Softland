import Machine.LawsDefs
import Machine.Laws.A_Record
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Edition4Pairs

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## A. The record -/

/-- A gives D see and write on part 5, without the right to give; D lends
agent 9 write on part 5 from it (law 60, as `Edition2Pairs.f014`). -/
def agGive : Act := give 372 (me 1) 101 (.person 4) ⟨5, true, true, false⟩
def agLend : Act := lend 302 (me 4) 372 (.agent 9) ⟨5, false, true, false⟩
/-- The base where agent 9 is D's, and where it is C's. -/
def agentsD : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def agentsC : BaseRecord := [{ pol0 with agents := [(9, 3)] }]

-- everyJudgedActIsKept: a refused act is kept with its refusal, the point it
-- was judged at and its root person; a taken act likewise; an act that is only
-- answered adds nothing
#guard (lineOf [dRow]).record == [⟨dRow, R .live, {}, .person 4⟩]  -- edition 3: law 59, was R .backed
#guard (lineOf [aRow]).record == [⟨aRow, T, {}, .person 1⟩]
#guard (lineOf [dRow, dRow]).record.length == 1
-- the point that is kept is the point the act was judged at, not its stamp
#guard ((run .v3 b5 lane3 (hSeen₂ ++ [blindRow])).record.getLast?.map
  (fun j => (j.verdict, j.act.stamp, j.point))) == some (R .limit, {}, { base := 1 })
-- judged by the state before it: the line's own answer is the gate's verdict
-- on its state, for a new id, its own, whose cause is true; and v3 keeps ids
#guard Table.v3.idsOnce && aRow.idOk && (lineOf [g1]).held aRow.id == none &&
  (lineOf [g1]).causeOk aRow
#guard (lineOf [g1]).answer .v3 b0 aRow == .judged (judge .v3 b0 (lineOf [g1]).state aRow)
-- once: a held id is not judged again, the same act or another thing
#guard (lineOf [g1, aRow]).step .v3 b0 aRow == lineOf [g1, aRow] &&
  (lineOf [g1, aRow]).step .v3 b0 aRow' == lineOf [g1, aRow]
-- one under an id not its sender's own is refused, uses no id, and A's own
-- act under that id is then judged as before (Mallory cannot squat it)
#guard (lineOf [g1]).answer .v3 b0 dAsA == .judged (R .code) &&
  ((lineOf [g1]).step .v3 b0 dAsA).answer .v3 b0 aRow == (lineOf [g1]).answer .v3 b0 aRow &&
  ((lineOf [g1]).step .v3 b0 dAsA).state == (lineOf [g1]).state
-- every act: one under an id not its sender's own is judged and kept
#guard (lineOf [dAsA]).record.length == 1 &&
  (lineOf []).answer .v3 b0 dAsA == .judged (R .code)
-- the twin: where the table keeps no ids, the second is judged and kept
#guard (run .page b0 lane3 [aRow, aRow]).record.length == 2

/-- The state that the record alone gives: the fold of its taken acts. -/
def refold (s : State) (l : Line) : State :=
  (l.record.filter (fun j => j.verdict == .taken)).foldl
    (fun st j => st.take j.act j.point j.root) s

-- theStateIsAFoldOfTheTakenActs: the record gives the state back, with the
-- clocks; the fold of every act, the refused among them, does not
#guard refold lane3 (lineOf [g1, dRow, g2, g3, endG, aRow]) ==
  stateOf [g1, dRow, g2, g3, endG, aRow]
#guard refold lane3 (run .v3 b5 lane3 (hSeen₂ ++ [blindRow])) ==
  (run .v3 b5 lane3 (hSeen₂ ++ [blindRow])).state
#guard (lineOf [g1, dRow]).record.foldl (fun st j => st.take j.act j.point) lane3 !=
  stateOf [g1, dRow]
-- also where a refused act came through a door that stamped a later point
#guard refold lane3 (lineOf [g1, { dRow with stamp := { base := 3 } }]) ==
  stateOf [g1, { dRow with stamp := { base := 3 } }]
-- with an agent counted through the base's agents, the kept root is needed
#guard refold lane3 (run .v3 agentsD lane3 [agGive, agLend]) ==
  (run .v3 agentsD lane3 [agGive, agLend]).state
-- the gate run again over the record's acts gives the same line; a history
-- with repeats and an act under another's id gives its record back
#guard [[g1, dRow, aRow, dRow, aRow'], [dAsA, aRow, dAsA], [g1, dRow, g2, g3, endG, aRow]].all
  (fun h => run .v3 b0 lane3 ((run .v3 b0 lane3 h).record.map (·.act)) == run .v3 b0 lane3 h)
-- the twin: the taken acts alone, run again, do not give the record back
#guard run .v3 b0 lane3 (((run .v3 b0 lane3 [g1, dRow, aRow]).record.filter
  (·.verdict == .taken)).map (·.act)) != run .v3 b0 lane3 [g1, dRow, aRow]

/-- A's setting on part 5, through a door that stamped base point 1. -/
def setAt1 : Act := control 373 (me 1) 101 5 .setting (.num 1) { base := 1 }

-- aTakenActWritesOnlyAtItsOnePlace: a taken act moves the clock of its own
-- place to the point it was judged at, and no other clock; what it starts sits
-- at its place and carries that point, also when its own stamp is behind
#guard reachedOf (stateOf [setAt1]) (.part 5) == { base := 1 }
#guard reachedOf (stateOf [setAt1]) (.part 6) == {} && reachedOf (stateOf [setAt1]) .fixed == {}
#guard (find (stateOf [setAt1, aRow]).started 500).map (fun it => (it.place, it.stamp)) ==
  some (.part 5, { base := 1 })
-- what it started is what the act says, with the gate's own fields beside it
-- (the root person, and for a permission its giver): the act's starts come back
#guard ((stateOf [setAt1, aRow]).started.drop (stateOf [setAt1]).started.length).map
  (·.toStartOf) == aRow.starts &&
  ((stateOf [g1]).started.drop lane3.started.length).map (·.toStartOf) == g1.starts
#guard ((stateOf [setAt1, aRow]).started.getLast?.map (·.root)) == some (.person 1)
#guard (find (stateOf [setAt1, rowIn 506 (me 1) 6 101 1]).started 506).map (·.stamp) == some {}
#guard reachedOf (stateOf [rowIn 506 (me 1) 6 101 1, setAt1]) (.part 6) == {} &&
  reachedOf (stateOf [here 366 1 101, setAt1]) .fixed == {}
-- a refused act moves no clock
#guard reachedOf (stateOf [{ dRow with stamp := { base := 3 } }]) (.part 5) == {}
#guard (step .v3 b0 lane3 { dRow with stamp := { base := 3 } }) == (lane3, R .live)  -- edition 3: law 59, was R .backed
-- what a taken act ends sits at its own place: G's end is taken on part 5
#guard (step .v3 b0 (stateOf [g1, g2, g3]) endG).2 == T &&
  endG.ends.all (fun e => ((find (stateOf [g1, g2, g3]).started e).map (·.place)).all
    (· == endG.place))

-- anActIsJudgedAtTheLaterOfItsStampAndItsPlace: part 5 has reached point 1.
-- A row into part 5 that is stamped 0 is judged at 1, and one stamped 2 at 2.
-- A row into part 6, and an "I am here" on the fixed path, are judged at
-- their own stamp: the clock of part 5 does not reach them.
#guard judgingPoint .v3 (stateOf [setAt1]) aRow == { base := 1 } &&
  judgingPoint .v3 (stateOf [setAt1]) { aRow with stamp := { base := 2 } } == { base := 2 }
#guard judgingPoint .v3 (stateOf [setAt1]) (rowIn 506 (me 1) 6 101 1) == {} &&
  judgingPoint .v3 (stateOf [setAt1]) (here 366 1 101) == {}
-- the verdict reads the stamp only through that point: aRow stamped 0 or 1
-- on part 5 at point 1 gets one verdict; and v3 reads sign-ins at that point
#guard Table.v3.signInAtJudging &&
  judgingPoint .v3 (stateOf [setAt1]) { aRow with stamp := { base := 1 } } ==
    judgingPoint .v3 (stateOf [setAt1]) aRow &&
  judge .v3 b0 (stateOf [setAt1]) { aRow with stamp := { base := 1 } } ==
    judge .v3 b0 (stateOf [setAt1]) aRow
#guard verdicts .v3 [pol0, { pol0 with ways := [7] }] lane3
  [setAt1, rowIn 506 (me 1 8) 6 101 1, rowIn 507 (me 1 8) 5 101 1] == [T, T, R .backed]
-- a table that judges a writer who may not see at her own stamp is another
-- machine: there the point is not the later of the two
#guard judgingPoint { Table.v3 with blindAtOwnStamp := true }
  (stateOf [dWrite, setAt1]) (rowIn 520 (me 4) 5 372 1) == {}
#guard judgingPoint .v3 (stateOf [dWrite, setAt1]) (rowIn 520 (me 4) 5 372 1) == { base := 1 }

/-- The state in which part 5 has reached base point 1. -/
def sAt1 : State := (run .v3 b5 lane3 hSeen₂).state

-- aVerdictReadsTheBaseAtItsJudgingPoint: D's row is stamped 0 and judged at 1.
-- A base that says the same at point 1 gives the same verdict, whatever it
-- says at point 0; one that says another thing at point 1 gives another
#guard judgingPoint .v3 sAt1 blindRow == { base := 1 }
#guard judge .v3 b5 sAt1 blindRow == R .limit
-- the base is read at the judging point: a base that differs only below it
-- gives the same verdict; and another place's clock does not move it
#guard judge .v3 b5 sAt1 blindRow ==
  judge .v3 [{ pol0 with cap := some 0 }, (b5.getD 1 pol0)] sAt1 blindRow
#guard judge .v3 b0 { sAt1 with reached := (.part 6, { base := 9 }) :: sAt1.reached } blindRow ==
  judge .v3 b0 sAt1 blindRow
#guard judge .v3 [{ pol0 with ways := [] }, { pol0 with cap := some 0 }] sAt1 blindRow == R .limit
#guard judge .v3 [{ pol0 with cap := some 0 }, { pol0 with cap := some 5 }] sAt1 blindRow == T

-- aVerdictReadsOnlyThePersonsItNames: an act on a part reads nothing of any
-- person; an act on the fixed path reads its sender's keys, and nobody else's
#guard judge .v3 [pol0] lane3 aRow == T
#guard judge .v3 [{ pol0 with keys := [], signedIn := [], makers := [(0, .agent 9, 4)] }] lane3 aRow
  == T
#guard judge .v3 [pol0] lane3s hereA == T
#guard judge .v3 [{ pol0 with keys := [(1, 11)], signedIn := [] }] lane3s hereA == T
#guard judge .v3 [{ pol0 with keys := [(2, 12), (3, 13)] }] lane3s hereA == R .backed
-- her own key in another person's name is nobody's key of hers
#guard [[], [(2, 11)], [(2, 11), (3, 13)]].map (fun ks =>
  judge .v3 [{ pol0 with keys := ks }] lane3s hereA) == [R .backed, R .backed, R .backed]
-- an owner act reads the person it adds: has she signed in
#guard verdictAfter .v3 [pol0] lane3 ((passTwo (addOwner 4 false)).take 2)
  (addOwner 4 false [811, 812]) == T
#guard verdictAfter .v3 [{ pol0 with signedIn := [1, 2, 3] }] lane3
  ((passTwo (addOwner 4 false)).take 2) (addOwner 4 false [811, 812]) == R .code


-- said of a reached state: D makes a lane from the empty line; a row on its
-- part reads no person's keys, so two bases that differ only in B's keys agree
def madeD : State := (run .v3 b0 {} [make 10 (me 4) 4]).state
#guard openOf madeD == .open &&
  judge .v3 [pol0] madeD aRow == judge .v3 [{ pol0 with keys := [(2, 12)] }] madeD aRow
-- the act on a part reads the base's record of agents: D's lend is taken
-- where agent 9 is hers and refused where it is C's, with all else the same.
-- So the statement asks the agents to agree (edition 2, law 60)
#guard agLend.place.isPart && agentsD.length == agentsC.length &&
  verdicts .v3 agentsD lane3 [agGive, agLend] == [T, T] &&
  verdicts .v3 agentsC lane3 [agGive, agLend] != [T, T]
#guard (agentsD.head?.map (fun p => p.makers.filter (·.2.1 == agLend.sender.who))) ==
  (agentsC.head?.map (fun p => p.makers.filter (·.2.1 == agLend.sender.who)))

/-- The base and two lanes: the lane of three with its timer on, and the lane
of three. -/
def w0 : Whole :=
  ⟨(⟨aBase3, []⟩, [policyOf aBase3]), [(1, ⟨lane3t, []⟩), (2, ⟨lane3, []⟩)]⟩

/-- B's "I am here" through way 8 and a door that stamped base point 3, at
which the base holds way 8 no more. -/
def lateHere : Act := here 365 2 102 { base := 1, time := 1 } 8

/-- A's row into part 6, through way 8 and a door that stamped base point 0,
at which the base holds way 8. -/
def early8 : Act := rowIn 506 (me 1 8) 6 101 1

/-- The base ends way 8 by T; lane 1 takes a challenge and B's late "I am
here"; lane 2 takes three rows, the last through way 8. All of the base
first. -/
def order₁ : List Arrival :=
  (passBase endWay).map Arrival.base ++
    [.lane 1 (challenge 361 1 101 2), .lane 1 lateHere, .lane 2 aRow, .lane 2 dRow,
     .lane 2 early8]

/-- The same acts, each line in its own order, the lines interleaved: here
the row through way 8 arrives before the base has ended that way. -/
def order₂ : List Arrival :=
  [.lane 2 aRow, .lane 1 (challenge 361 1 101 2), .base ((passBase endWay).headD aRow),
   .lane 2 dRow, .lane 2 early8] ++ ((passBase endWay).drop 1).map Arrival.base ++
    [.lane 1 lateHere]

/-- The same again, but B's late act arrives before the base point it was
stamped with exists. -/
def order₃ : List Arrival :=
  [.lane 1 (challenge 361 1 101 2), .lane 1 lateHere] ++
    (passBase endWay).map Arrival.base ++ [.lane 2 aRow, .lane 2 dRow]

-- aSecondRunGivesTheSameTables: two orders that keep each line's own order
-- give every line the same record and state
#guard decide ((w0.lanes.map (·.1)).Nodup)
#guard order₁.filterMap Arrival.baseAct? == order₂.filterMap Arrival.baseAct?
#guard [1, 2].all (fun n =>
  order₁.filterMap (Arrival.laneAct? n) == order₂.filterMap (Arrival.laneAct? n))
#guard w0.pointsExist .v3 order₁ && w0.pointsExist .v3 order₂
#guard w0.run .v3 order₁ == w0.run .v3 order₂
#guard ((w0.run .v3 order₁).lanes.line 1).map (·.verdicts) == some [T, R .backed]
#guard ((w0.run .v3 order₁).lanes.line 2).map (·.verdicts) == some [T, R .live, T]  -- edition 3: law 59, was R .backed
-- (fourth pass, law 7: the voices make no point; `lateHere` is stamped with
-- point 1, where it was 3)
#guard (w0.run .v3 order₁).base.2.map (·.ways) == [[7, 8], [7]]
-- law 5 is what it needs: an act that arrives before its base point exists is
-- judged by the newest point there is, and the two runs differ
#guard !w0.pointsExist .v3 order₃
#guard ((w0.run .v3 order₃).lanes.line 1).map (·.verdicts) == some [T, T]
#guard w0.run .v3 order₃ != w0.run .v3 order₁

-- aResendChangesNothing: sent again later, a refused act and a taken one each
-- change nothing
#guard run .v3 b0 lane3 ([g1, dRow, aRow] ++ [dRow]) == run .v3 b0 lane3 [g1, dRow, aRow]
#guard run .v3 b0 lane3 ([g1, dRow, aRow] ++ [aRow]) == run .v3 b0 lane3 [g1, dRow, aRow]
-- through a door that stamped it anew it is answered with the kept verdict;
-- another thing under the same id gets a word; neither changes the line
#guard (lineOf [g1, dRow, aRow]).answer .v3 b0 { dRow with stamp := { base := 3 } } ==
  .again (R .live)  -- edition 3: law 59, was R .backed
#guard aRow'.id == aRow.id && aRow'.idOk &&
  (lineOf [g1, dRow, aRow]).answer .v3 b0 aRow' == .used &&
  run .v3 b0 lane3 [g1, dRow, aRow, aRow'] == run .v3 b0 lane3 [g1, dRow, aRow] &&
  run .v3 b0 lane3 [g1, dRow, aRow, { dRow with stamp := { base := 3 } }] ==
    run .v3 b0 lane3 [g1, dRow, aRow]
-- the same "I am here" signed again with another key: the same signed digest;
-- edition 3 (C16) leaves the key out of `Act.sent`, so it is answered `.again`
#guard Machine.Laws.Act.signedDigest hereA == Machine.Laws.Act.signedDigest { hereA with sender := { hereA.sender with key := some 99 } } &&
  (run .v3 [pol0] lane3s [hereA]).answer .v3 [pol0]
    { hereA with sender := { hereA.sender with key := some 99 } } == .again T  -- edition 3: laws 32, 54 (C16), was .used
-- an act under an id that is not its sender's own uses no id, and is judged
-- again each time; and where the line reads no record, a resend is judged again
#guard !dAsA.idOk && (run .v3 b0 lane3 [dAsA, dAsA]).record.length == 2
#guard run .page b0 lane3 [aRow, aRow] != run .page b0 lane3 [aRow]

end Machine.LawsPairs

/-! ## Run 4: pairs on reached lines (rule 4, K262)

Every history below starts where a deploy leaves the machine (`dA`, which is
`Deploy.ok`) and runs at the base and at lane 5, each act finding its base
point (`Whole.pointsExist`): so each line it reaches is a `ReachedBase` or a
`ReachedLane`, and `ok t h` is the Bool half of `ReachedWhole`. Ids are
written as `Table.v5` makes them (`⟨act id, index⟩`), so one history serves
both tables; each pair runs under `Table.v3` and `Table.v5`. Person 1 makes
lane 5 and owns it (seat `S`); persons 1 and 4 have signed in. -/

namespace Machine.LawsPairs.A4

open Machine

def pers (n : Nat) (way : Nat := 7) : Sender := { who := .person n, verifier := way }
def dA : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4)] }
def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of a lane, with one ownership for `owner` (law 55). -/
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def S : Id := mid (pers 1) 10 1
/-- A row into cell (1, 1) of `part`, standing on `src`; `wid` is an id the act
writes for it, other than the made one. -/
def row (s : Sender) (v part : Nat) (src : Id) (wid : Option Id := none) (st : Stamp := {}) : Act :=
  { id := aid s v, sender := s, place := .part part, stamp := st,
    starts := [{ id := wid.getD (mid s v), kind := .row, holder := s.who,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some src }],
    standsOn := [src] }
def give (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
/-- A lend through a door that stamped base point 1. -/
def lend (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part, stamp := { base := 1 },
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }
/-- Person `p` adds a key in her own record (law 56). -/
def addKey (p v k : Nat) : Act :=
  let i : ActId := .picked (.person p) 0 v
  { id := i, sender := pers p, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .key, holder := .person p, payload := .body (.num k) }] }
/-- Person `p` says agent `⟨p, n⟩` is hers (law 60). -/
def hers (p v n : Nat) : Act :=
  let i : ActId := .picked (.person p) 0 v
  { id := i, sender := pers p, place := .person p,
    starts := [{ id := ⟨i, 0⟩, kind := .agentOf, holder := .agent ⟨p, n⟩, payload := .body .none }] }
/-- Person 4 adds a key in person 1's record: not her place. -/
def badKey : Act := { addKey 4 652 46 with place := .person 1 }

def wOf (t : Table) (h : List Arrival) : Whole := Whole.run t (Whole.begin dA [5]) h
def ok (t : Table) (h : List Arrival) : Bool :=
  dA.ok && Whole.pointsExist t (Whole.begin dA [5]) h
def laneOf (t : Table) (h : List Arrival) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def baseOf (t : Table) (h : List Arrival) : BaseRecord := (wOf t h).base.2
def tables : List Table := [Table.v3, Table.v5]

def wsee : Right := ⟨5, true, true, false⟩
def wr : Right := ⟨5, false, true, false⟩
def h0 : List Arrival := [.lane 5 (mk (pers 1) 10 1)]
/-- The owner's row is taken; person 4's, standing on the owner's seat, is
refused. -/
def rowA := row (pers 1) 20 5 S
def rowD := row (pers 4) 21 5 S
def hR : List Arrival := h0 ++ [.lane 5 rowA, .lane 5 rowD]
/-- The owner's row that writes id 999 for its item. -/
def row999 := row (pers 1) 22 5 S (some 999)

def refold (s : State) (l : Line) : State :=
  (l.record.filter (fun j => j.verdict == .taken)).foldl (fun st j => st.take j.act j.point j.root) s

instance (s : State) (a : Act) (x y : Policy) : Decidable (Machine.Laws.Policy.sameByLaw3 s a x y) := by
  unfold Machine.Laws.Policy.sameByLaw3; infer_instance

#guard dA.ok
#guard tables.all fun t => ok t hR && (laneOf t hR).verdicts == [.taken, .taken, .refused .live]

-- everyJudgedActIsKept: the taken row and the refused one are both kept, each
-- with its verdict; under Table.v5 the row that writes 999 is kept under the
-- id made from its act, under Table.v3 under 999
#guard tables.all fun t =>
  (laneOf t hR).record.map (fun j => (j.act.id, j.verdict)) ==
    [(aid (pers 1) 10, .taken), (rowA.id, .taken), (rowD.id, .refused .live)]
#guard ok Table.v5 (h0 ++ [.lane 5 row999]) &&
  ((laneOf Table.v5 (h0 ++ [.lane 5 row999])).record.getLast?.map (·.act.starts.map (·.id))) ==
    some [mid (pers 1) 22] &&
  ((laneOf Table.v3 (h0 ++ [.lane 5 row999])).record.getLast?.map (·.act.starts.map (·.id))) ==
    some [999]
-- the hypotheses hold together on a reached line: a new id, her own, its cause
-- true; the line's answer is the gate's verdict on its state
#guard tables.all fun t =>
  let l := laneOf t h0
  t.idsOnce && rowA.idOk && l.held rowA.id == none && l.causeOk rowA &&
    l.answer t (baseOf t h0) rowA == .judged (judge t (baseOf t h0) l.state rowA)
-- once: the refused row, sent again, is not judged again and changes nothing
#guard tables.all fun t =>
  (laneOf t hR).step t (baseOf t hR) rowD == laneOf t hR

-- theStateIsAFoldOfTheTakenActs: the record gives the state back; run again
-- over the record's acts, the gate gives the same line; the fold of every
-- act, the refused one among them, does not
#guard tables.all fun t =>
  [hR, h0 ++ [.lane 5 row999, .lane 5 rowD]].all (fun h =>
    let l := laneOf t h
    refold {} l == l.state && run t (baseOf t h) {} (l.record.map (·.act)) == l)
#guard tables.all fun t =>
  let l := laneOf t hR
  l.record.foldl (fun st j => st.take j.act j.point j.root) {} != l.state

-- aTakenActWritesOnlyAtItsOnePlace: the owner's row is taken at part 5, where
-- its item sits with the point it was judged at, under the ids the table
-- gives; part 6's clock and the fixed path's do not move. Person 4's row is
-- refused and leaves the state as it was.
#guard tables.all fun t =>
  let s := (laneOf t h0).state
  let r := step t (baseOf t h0) s (row (pers 1) 22 5 S (some 999) { base := 1 })
  r.2 == .taken && reachedOf r.1 (.part 5) == { base := 1 } &&
    reachedOf r.1 (.part 6) == reachedOf s (.part 6) && reachedOf r.1 .fixed == reachedOf s .fixed &&
    (r.1.started.drop s.started.length).map (·.toStartOf) ==
      (t.idsOf (row (pers 1) 22 5 S (some 999) { base := 1 })).starts &&
    (r.1.started.drop s.started.length).all (fun it => it.place == .part 5 && it.stamp == { base := 1 })
#guard tables.all fun t =>
  let s := (laneOf t (h0 ++ [.lane 5 rowA])).state
  step t (baseOf t h0) s rowD == (s, .refused .live)

-- anActIsJudgedAtTheLaterOfItsStampAndItsPlace: once part 5 has reached
-- point 1, a row stamped 0 is judged at 1, and gets the verdict it gets when
-- stamped 1
def hAt1 : List Arrival := [.base (addKey 4 650 44)] ++ h0 ++
  [.lane 5 (row (pers 1) 23 5 S (st := { base := 1 }))]
#guard tables.all fun t =>
  let s := (laneOf t hAt1).state
  ok t hAt1 && judgingPoint t s rowA == { base := 1 } &&
    judge t (baseOf t hAt1) s rowA == judge t (baseOf t hAt1) s { rowA with stamp := { base := 1 } } &&
    judge t (baseOf t hAt1) s rowA == .taken && judge t (baseOf t hAt1) s rowD == .refused .live
#guard tables.all fun t => judgingPoint t (laneOf t hAt1).state (row (pers 1) 24 6 S) == {}

-- anActInTheBaseIsJudgedAtItsOwnPosition: person 4's key is taken at the
-- base's position 1, whatever the door stamped; her key in person 1's record
-- is refused at position 2; the base's record has a point per taken key
def hK : List Arrival := [.base (addKey 4 650 44)]
#guard tables.all fun t =>
  ok t (hK ++ [.base badKey]) &&
    (wOf t (hK ++ [.base badKey])).base.1.record.map (fun j => (j.verdict, j.point.base)) ==
      -- edition 4 (D10), law 5: kept at points that exist
      [(.taken, 0), (.refused .code, 1)] &&
    baseStep t (wOf t []).base { addKey 4 650 44 with stamp := { base := 7 } } ==
      baseStep t (wOf t []).base (addKey 4 650 44) &&
    baseStep t (wOf t hK).base { badKey with stamp := { base := 0 } } ==
      baseStep t (wOf t hK).base badKey
#guard tables.all fun t =>
  let x := (wOf t hK).base
  -- edition 4 (D10), law 5: the base's act is stamped at its last point that exists
  (judgingPoint t x.1.state ((addKey 4 653 47).atBasePoint (x.2.length - 1))).base ==
      x.2.length - 1 &&
    (baseStep t x (addKey 4 653 47)).1 ==
      x.1.step t x.2 ((addKey 4 653 47).atBasePoint (x.2.length - 1))

-- aVerdictReadsTheBaseAtItsJudgingPoint: a row through way 8, stamped 1. A
-- base that holds way 8 at point 1 takes it, whatever it says at point 0; one
-- that does not refuses it
def row8 := row (pers 1 8) 25 5 S (st := { base := 1 })
#guard tables.all fun t =>
  let s := (laneOf t h0).state
  let withWay := fun (p : Policy) => { p with ways := [7, 8] }
  let b := baseOf t hK
  let bIn : BaseRecord := [b.getD 0 {}, withWay (b.getD 1 {})]
  let bIn' : BaseRecord := [withWay (b.getD 0 {}), withWay (b.getD 1 {})]
  policyFor bIn s row8 == policyFor bIn' s row8 &&
    judge t bIn s row8 == .taken && judge t bIn' s row8 == .taken &&
    judge t b s row8 == .refused .backed

-- aVerdictReadsOnlyThePersonsItNames: person 4, holding see and write without
-- the right to give, lends write to her agent ⟨4, 9⟩ (taken), and to person
-- 3's agent ⟨3, 9⟩ (refused, law 60). The hypotheses hold together: a base
-- that adds an agent the act does not name and a key of person 2 agrees with
-- it by law 3, though not on the whole record of agents, and the verdict is
-- the same
def gW := give (pers 1) 30 S (.person 4) wsee
def hA (to : Party) : List Arrival :=
  [.base (hers 4 670 9)] ++ h0 ++ [.lane 5 gW, .lane 5 (lend (pers 4) 31 (mid (pers 1) 30) to wr)]
#guard tables.all fun t =>
  ok t (hA (.agent ⟨4, 9⟩)) && ok t (hA (.agent ⟨3, 9⟩)) &&
    (laneOf t (hA (.agent ⟨4, 9⟩))).verdicts == [.taken, .taken, .taken] &&
    (laneOf t (hA (.agent ⟨3, 9⟩))).verdicts == [.taken, .taken, .refused .backed]
#guard tables.all fun t =>
  let b := baseOf t (hA (.agent ⟨4, 9⟩))
  let l := laneOf t (h0 ++ [.lane 5 gW])
  let a := lend (pers 4) 31 (mid (pers 1) 30) (.agent ⟨4, 9⟩) wr
  let b' := b.map (fun p => { p with agents := p.agents ++ [(⟨3, 9⟩, 3)], keys := p.keys ++ [(2, 12)] })
  decide (Machine.Laws.Policy.sameByLaw3 l.state a (policyFor b l.state a) (policyFor b' l.state a)) &&
    (policyFor b l.state a).agents != (policyFor b' l.state a).agents &&
    judge t b l.state a == .taken && judge t b' l.state a == .taken
-- and a base where ⟨4, 9⟩ is not hers is not the same by law 3: there the lend
-- is refused
#guard tables.all fun t =>
  let b := baseOf t (hA (.agent ⟨4, 9⟩))
  let l := laneOf t (h0 ++ [.lane 5 gW])
  let a := lend (pers 4) 31 (mid (pers 1) 30) (.agent ⟨4, 9⟩) wr
  let b' := b.map (fun p => { p with agents := [] })
  !decide (Machine.Laws.Policy.sameByLaw3 l.state a (policyFor b l.state a) (policyFor b' l.state a)) &&
    judge t b' l.state a == .refused .backed

-- aSecondRunGivesTheSameTables: the base's key and the lane's acts, in two
-- orders that keep each line's own, give the same whole; a lane act stamped
-- with a point the base has not yet made breaks law 5, and the orders differ
def hO₁ : List Arrival := hK ++ h0 ++ [.lane 5 rowA, .lane 5 (row (pers 1) 23 5 S (st := { base := 1 }))]
def hO₂ : List Arrival := h0 ++ [.lane 5 rowA] ++ hK ++ [.lane 5 (row (pers 1) 23 5 S (st := { base := 1 }))]
def hO₃ : List Arrival := h0 ++ [.lane 5 rowA, .lane 5 (row (pers 1) 23 5 S (st := { base := 1 }))] ++ hK
#guard tables.all fun t =>
  ok t hO₁ && ok t hO₂ && wOf t hO₁ == wOf t hO₂ && (laneOf t hO₁).verdicts == [.taken, .taken, .taken]
#guard tables.all fun t => !ok t hO₃

-- aResendChangesNothing: the taken row and the refused one, sent again, change
-- nothing and are answered with their kept verdicts; another thing under the
-- taken row's id gets a word. Under Table.v5 the row sent again with another
-- written item id is the same act: its ids are made (law 54)
#guard tables.all fun t =>
  run t (baseOf t hR) {} ((laneOf t hR).record.map (·.act) ++ [rowA, rowD]) == laneOf t hR &&
  (laneOf t hR).answer t (baseOf t hR) { rowD with stamp := { base := 0, time := 3 } } ==
    .again (.refused .live) &&
  (laneOf t hR).answer t (baseOf t hR) { rowA with place := .part 6 } == .used
#guard (laneOf Table.v5 (h0 ++ [.lane 5 row999])).answer Table.v5 (baseOf Table.v5 h0)
    (row (pers 1) 22 5 S (some 998)) == .again .taken &&
  (laneOf Table.v3 (h0 ++ [.lane 5 row999])).answer Table.v3 (baseOf Table.v3 h0)
    (row (pers 1) 22 5 S (some 998)) == .used

end Machine.LawsPairs.A4

/-! ### Stage 3 remend: the breaker's three histories, now caught

The histories of `R4/sections/A_Record-break.md` (Lean:
`proofs/.lake/scratch/A_Record/r4_break_A.lean`), at the same lines. -/

namespace Machine.LawsPairs.ARemend

open Machine Machine.Laws Machine.ReachedExamples

-- 1. everyJudgedActIsKept. A line holding a taken act under a picked id of
-- lane 5; an act of her own under a new picked id of lane 6, no cause.
def lH : Line :=
  ⟨{}, [⟨{ id := .picked (.person 1) 5 1, sender := pers 1, place := .fixed }, .taken, {},
          .person 1⟩]⟩
def aH : Act := { id := .picked (.person 1) 6 2, sender := pers 1, place := .fixed }

-- the line refuses it in the code's name, the gate would refuse it otherwise:
-- the second conjunct now asks the lane, so the act is not among those judged
#guard lH.answer Table.v5 [] aH == .judged (.refused .code)
#guard judge Table.v5 [] lH.state aH == .refused .backed
example : ¬ (∀ x, aH.id.lane? = some x → ∀ y, lH.laneOf = some y → x = y) :=
  fun h => absurd (h 6 rfl 5 (by decide)) (by decide)
-- and it is among the refused (the sixth conjunct's new case)
example : lH.held aH.id = none ∧ ∃ x y, aH.id.lane? = some x ∧ lH.laneOf = some y ∧ x ≠ y :=
  ⟨by decide, 6, 5, rfl, by decide, by decide⟩

-- at a reached lane: lane 5 after `hWrite`, the owner's row under lane 6
def b1 : BaseRecord := (wOf Table.v5 hWrite).base.2
def l1 : Line := laneOf Table.v5 hWrite
def rowAt (lane v : Nat) : Act :=
  let i : ActId := .picked (.person 1) lane v
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (2, 1),
                 src := some (seatOf (pers 1) 10) }],
    standsOn := [seatOf (pers 1) 10] }
#guard ok Table.v5 hWrite
#guard l1.answer Table.v5 b1 (rowAt 6 30) == .judged (.refused .code)
#guard judge Table.v5 b1 l1.state (rowAt 6 30) == .taken
#guard (rowAt 6 30).id.lane? == some 6 && l1.laneOf == some 0

-- 2. aTakenActWritesOnlyAtItsOnePlace. A step that also writes a taken act on
-- a part into `sent`: the new conjunct (off the fixed path, `sent` as it was)
-- is false of it at the reached lane, true of the core's step.
def stepM (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  (if (step t base s a).2 = .taken ∧ a.place ≠ .fixed then
     { (step t base s a).1 with
         sent := (step t base s a).1.sent ++
           [{ who := a.sender.who, ends := a.ends, before := s.started.length,
              acts := [(.other, a.sender.who)] }] }
   else (step t base s a).1, (step t base s a).2)
#guard (step Table.v5 b1 l1.state (rowAt 0 30)).2 == .taken
#guard (rowAt 0 30).place != .fixed
#guard (step Table.v5 b1 l1.state (rowAt 0 30)).1.sent == l1.state.sent
#guard (stepM Table.v5 b1 l1.state (rowAt 0 30)).2 == .taken
#guard (stepM Table.v5 b1 l1.state (rowAt 0 30)).1.sent != l1.state.sent

-- 3. aVerdictReadsOnlyThePersonsItNames. Two bases differing only in a right to
-- make lanes that person 1 holds; her row on part 5. `sameByLaw3` now holds of
-- them (law 3 reads no person's rights for an act on a part), so a judge that
-- refused her for it (`judgeM`) breaks the statement; the core gives the same.
def bM : BaseRecord :=
  b1.map (fun p => { p with makers := ((100 : Id), .person 1, 1) :: p.makers })
def judgeM (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.place.isPart &&
      (match a.sender.who with | .person _ => true | _ => false) &&
      !((policyFor base s a).makers.filter (fun m => m.2.1 == a.sender.who)).isEmpty
  then .refused .policy
  else judge Table.v5 base s a
#guard decide (Policy.sameByLaw3 l1.state (rowAt 0 30) (policyFor b1 l1.state (rowAt 0 30))
  (policyFor bM l1.state (rowAt 0 30)))
#guard (policyFor b1 l1.state (rowAt 0 30)).makers.filter (fun m => m.2.1 == .person 1) !=
  (policyFor bM l1.state (rowAt 0 30)).makers.filter (fun m => m.2.1 == .person 1)
#guard judge Table.v5 b1 l1.state (rowAt 0 30) == .taken &&
  judge Table.v5 bM l1.state (rowAt 0 30) == .taken
#guard judgeM b1 l1.state (rowAt 0 30) == .taken &&
  judgeM bM l1.state (rowAt 0 30) == .refused .policy

end Machine.LawsPairs.ARemend

/-! After neon (break 12, checked in Lean). aVerdictReadsOnlyThePersonsItNames:
a lane person 1 made (not a draft), where she lends part 5 to agent ⟨4, 9⟩;
the agent's row on part 5, under two bases differing only in a right to make
lanes the agent holds. Law 3 reads an agent's lend only in a lane it made
while the lane is a draft, so `sameByLaw3` now holds of the two bases, and a
judge that refuses the agent for that right (neon's `judgeM_A`) breaks the
statement; the core gives the same verdict. -/
namespace Machine.LawsPairs.AAfterNeon

open Machine Machine.Laws Machine.ReachedExamples

instance (s : State) (a : Act) (x y : Policy) : Decidable (Policy.sameByLaw3 s a x y) := by
  unfold Policy.sameByLaw3; infer_instance

def seat1 : Id := seatOf (pers 1) 10
def lendAgA : Act :=
  let i : ActId := .picked (.person 1) 0 30
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def hNonDraft : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 lendAgA]
def lND : Line := laneOf Table.v5 hNonDraft
def bND : BaseRecord := (wOf Table.v5 hNonDraft).base.2
def bND_withMaker : BaseRecord :=
  bND.map (fun p => { p with makers := ((100 : Id), .agent ⟨4, 9⟩, 4) :: p.makers })
def agRowND : Act := wr ag9 40 ⟨.picked (.person 1) 0 30, 0⟩
def judgeM_A (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.place.isPart && !a.sender.who.isPerson &&
      !((policyFor base s a).makers.filter (fun m => m.2.1 == a.sender.who)).isEmpty
  then .refused .policy
  else judge Table.v5 base s a

#guard ok Table.v5 hNonDraft && allTaken lND
-- the lane is not the agent's draft: the mended relation asks nothing of its makers
#guard !Act.readsItsMakers lND.state agRowND
#guard decide (Policy.sameByLaw3 lND.state agRowND (policyFor bND lND.state agRowND)
  (policyFor bND_withMaker lND.state agRowND))
#guard (policyFor bND lND.state agRowND).makers != (policyFor bND_withMaker lND.state agRowND).makers
-- the core: the same verdict; neon's judge: two
#guard judge Table.v5 bND lND.state agRowND == .taken &&
  judge Table.v5 bND_withMaker lND.state agRowND == .taken
#guard judgeM_A bND lND.state agRowND == .taken &&
  judgeM_A bND_withMaker lND.state agRowND == .refused .policy

end Machine.LawsPairs.AAfterNeon

/-! ## Run 5 (edition 4): pairs on edition 4's reached lines

Every history runs from the empty machine, the base's first acts first
(`ReachedExamples.firstActs`, `wE`, `okE`, `laneE`: D1, road (b)), so each
line is a `ReachedBase` or a `ReachedLane` of edition 4. A lane's ids are
picked at lane 5 (D2). Each pair: the guarded thing taken, and refused; the
hypotheses held together on a reached line; and the old words shown false. -/
namespace Machine.LawsPairs.A5

open Machine Machine.Laws Machine.ReachedExamples

instance (s : State) (a : Act) (x y : Policy) : Decidable (Policy.sameByLaw3 s a x y) := by
  unfold Policy.sameByLaw3; infer_instance

/-- Person 1 makes lane 5, its id picked at `lane`, at the base's point 4. -/
def mkL (lane : Nat) : Act :=
  let i : ActId := .picked (.person 1) lane 10
  { id := i, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person 1, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

def l0 : Line := laneE Table.v5 []
def b0 : BaseRecord := (wE Table.v5 []).base.2

-- everyJudgedActIsKept (D2). Taken: her making act, picked at lane 5. Refused
-- in the code's name: the same act picked at lane 6; both kept.
#guard okE Table.v5 [.lane 5 (mkL 5)] &&
  (laneE Table.v5 [.lane 5 (mkL 5)]).record.map (fun j => (j.act.id, j.verdict)) ==
    [((mkL 5).id, .taken)]
#guard okE Table.v5 [.lane 5 (mkL 6)] &&
  (laneE Table.v5 [.lane 5 (mkL 6)]).record.map (fun j => (j.act.id, j.verdict)) ==
    [((mkL 6).id, .refused .code)]
-- the hypotheses of the second conjunct hold together at the reached empty
-- lane 5: a new id, her own, of this lane, no cause; the answer is the gate's
#guard l0.state.line == .lane 5 && (mkL 5).idOk && l0.held (mkL 5).id == none &&
  ownLaneOf Table.v5 l0 == some 5 && (mkL 5).id.lane? == some 5 && l0.causeOk (mkL 5) &&
  l0.answer Table.v5 b0 (mkL 5) == .judged (judge Table.v5 b0 l0.state (mkL 5))
-- the old words (the lane of the first taken id) were false here: the lane has
-- taken nothing, so they asked nothing of lane 6, and claimed the act judged
-- by the gate, which takes it; the line refuses it in the code's name
#guard l0.laneOf == none && (mkL 6).idOk && l0.held (mkL 6).id == none &&
  l0.causeOk (mkL 6) &&
  judge Table.v5 b0 l0.state (mkL 6) == .taken &&
  l0.answer Table.v5 b0 (mkL 6) == .judged (.refused .code)
-- the sixth conjunct's case, said of the line's own lane
#guard (mkL 6).id.lane? == some 6 && ownLaneOf Table.v5 l0 == some 5

-- aTakenActWritesOnlyAtItsOnePlace (D7). At the reached base after her first
-- key, her seat and her voice, the act that adds sign-in way 7 on the policy
-- is taken and ends the voice it stood on, which sits on the fixed path: the
-- voice agrees to this act. The same act under a new pick is then refused and
-- changes nothing.
def xV : Line × BaseRecord := (Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs.take 3)).base
def aW : Act := (way7 [⟨p1 3, 0⟩]).atBasePoint (xV.2.length - 1)
def rW : State × Verdict := step Table.v5 xV.2 xV.1.state aW
#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (firstActs.take 3)
#guard rW.2 == .taken && aW.ends == [] && aW.place == .policy &&
  rW.1.ended == xV.1.state.ended ++ aW.ends ++ [⟨p1 3, 0⟩] &&
  aW.standsOn.contains ⟨p1 3, 0⟩ &&
  (find xV.1.state.started ⟨p1 3, 0⟩).any (fun it =>
    it.kind == .voice && it.place == .fixed &&
      (match it.payload with
       | .names c _ => c == contentOf (Table.v5.idsOf aW)
       | _ => false))
-- the old words ("ended is the old ended and what the act names") were false
#guard rW.1.ended != xV.1.state.ended ++ aW.ends
-- refused: the same content under the pick 9, once the voice is used
def xV4 : Line × BaseRecord := (Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs.take 4)).base
def aW9 : Act := { (way7 [⟨p1 3, 0⟩]) with id := p1 9 }.atBasePoint (xV4.2.length - 1)
#guard (step Table.v5 xV4.2 xV4.1.state aW9).2 != .taken &&
  (step Table.v5 xV4.2 xV4.1.state aW9).1 == xV4.1.state
-- second mend (the breaker's `mutant2_passes`: a step that ends nothing passed).
-- The voice is used up by the test (`usesUp`), so the positive half asks it to
-- be in `ended`: a step that leaves `ended` as it was is caught here
#guard usesUp xV.1.state (Table.v5.idsOf aW) ⟨p1 3, 0⟩ &&
  rW.1.ended.contains ⟨p1 3, 0⟩ &&
  !(xV.1.state.ended ++ aW.ends).contains ⟨p1 3, 0⟩

end Machine.LawsPairs.A5

/-! The second mend of `aTakenActWritesOnlyAtItsOnePlace`, on the frozen
fixtures of neon's D7 read (`Edition4Pairs`, `AfterRead.Neon`: lane 3 on
`[pol0]`, written by hand; the statement is said of every state). -/
namespace Machine.LawsPairs.A5D7

open Machine Machine.Laws
open AfterRead.Neon

-- second mend (the breaker's `mutant1_passes`, laws 24, 26, 29). Owner 1 gives
-- person 4 a cover of one exact act (her agent's row); person 4 lends it to her
-- agent. The lend stands on the cover, but a lend is not its use: the test says
-- no, so a step that ended the cover here (and so refused the one exact act it
-- was for) is caught by the first half; the core does not end it
open AfterRead.Neon in
def sC : State := (run .v5 b0 lane3 [d7GiveForAg]).state
open AfterRead.Neon in
#guard (run .v5 b0 lane3 [d7GiveForAg]).verdicts == [.taken] &&
  (step .v5 b0 sC d7LendAg).2 == .taken && d7LendAg.standsOn.contains d7ExId &&
  !usesUp sC (Table.v5.idsOf d7LendAg) d7ExId &&
  !(step .v5 b0 sC d7LendAg).1.ended.contains d7ExId &&
  judge .v5 b0 (step .v5 b0 sC d7LendAg).1 (d7Row (ag 4 9) 572 d7LendId) == .taken
-- the first mend's test let it: the cover stands on, its right now covers one
-- exact act (the old disjunct held of d7ExId)
open AfterRead.Neon in
#guard (find sC.started d7ExId).any (fun it =>
  (rightNow sC.started it (Table.v5.idsOf d7LendAg).place).any (fun r =>
    match r.covers with | .exact _ _ => true | .part _ => false))
-- and the write it is for uses it: person 4's own row made from her exact cover
-- is taken and ends the cover, which the test names
open AfterRead.Neon in
def sS : State := (run .v5 b0 lane3 [d7GiveSelf]).state
open AfterRead.Neon in
#guard (run .v5 b0 lane3 [d7GiveSelf]).verdicts == [.taken] &&
  (step .v5 b0 sS (d7Row (me 4) 574 d7ExId)).2 == .taken &&
  usesUp sS (Table.v5.idsOf (d7Row (me 4) 574 d7ExId)) d7ExId &&
  (step .v5 b0 sS (d7Row (me 4) 574 d7ExId)).1.ended.contains d7ExId

end Machine.LawsPairs.A5D7

namespace Machine.LawsPairs.A5

open Machine Machine.Laws Machine.ReachedExamples

instance (s : State) (a : Act) (x y : Policy) : Decidable (Policy.sameByLaw3 s a x y) := by
  unfold Policy.sameByLaw3; infer_instance

-- anActInTheBaseIsJudgedAtItsOwnPosition (D10). At the reached base after the
-- first acts, person 4's key is taken and kept at the newest point, 4, that
-- exists, whatever the door stamped; her key in person 1's record is refused
-- at the same point
def xB : Line × BaseRecord := (wE Table.v5 []).base
def badKey4 : Act := { addKey 4 652 46 with place := .person 1 }
#guard okE Table.v5 [.base (addKey 4 650 44)] && okE Table.v5 [.base badKey4]
#guard xB.2.length - 1 == 4 && xB.2.length - 1 < xB.2.length &&
  (baseStep Table.v5 xB (addKey 4 650 44)).1.record.getLast?.map (fun j => (j.verdict, j.point.base)) ==
    some (.taken, 4) &&
  (baseStep Table.v5 xB badKey4).1.record.getLast?.map (fun j => (j.verdict, j.point.base)) ==
    some (.refused .code, 4)
#guard baseStep Table.v5 xB { addKey 4 650 44 with stamp := { base := 99 } } ==
    baseStep Table.v5 xB (addKey 4 650 44) &&
  (baseStep Table.v5 xB (addKey 4 650 44)).1 ==
    xB.1.step Table.v5 xB.2 ((addKey 4 650 44).atBasePoint (xB.2.length - 1)) &&
  ((addKey 4 650 44).atBasePoint (xB.2.length - 1)).stamp.base == xB.2.length - 1 &&
  (judgingPoint Table.v5 xB.1.state ((addKey 4 650 44).atBasePoint (xB.2.length - 1))).base ==
    xB.2.length - 1
-- the old words (stamped at `b.length`, a point not yet made) were false
#guard (baseStep Table.v5 xB (addKey 4 650 44)).1 !=
  xB.1.step Table.v5 xB.2 ((addKey 4 650 44).atBasePoint xB.2.length)

-- aVerdictReadsOnlyThePersonsItNames, on an edition 4 reached lane: her row on
-- part 5 reads no person's record, so a base that adds a key of person 4
-- agrees with it by law 3 and the verdict is the same (taken); a base without
-- way 7 does not agree, and refuses it
def hL : List Arrival := [.lane 5 (mkL 5)]
def rowL : Act := { wr5 (pers 1) 20 ⟨(mkL 5).id, 1⟩ with stamp := { base := 4 } }
def lL : Line := laneE Table.v5 hL
def bL : BaseRecord := (wE Table.v5 hL).base.2
#guard okE Table.v5 (hL ++ [.lane 5 rowL]) && allTaken (laneE Table.v5 (hL ++ [.lane 5 rowL]))
#guard
  let bK := bL.map (fun p => { p with keys := p.keys ++ [(4, 44)] })
  decide (Policy.sameByLaw3 lL.state rowL (policyFor bL lL.state rowL) (policyFor bK lL.state rowL)) &&
    (policyFor bL lL.state rowL).keys != (policyFor bK lL.state rowL).keys &&
    judge Table.v5 bL lL.state rowL == .taken && judge Table.v5 bK lL.state rowL == .taken
#guard
  let bN := bL.map (fun p => { p with ways := [] })
  !decide (Policy.sameByLaw3 lL.state rowL (policyFor bL lL.state rowL) (policyFor bN lL.state rowL)) &&
    judge Table.v5 bN lL.state rowL != .taken

end Machine.LawsPairs.A5

/-! ## A, after neon (run 5, stage 4)

Neon's histories (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`), at lane 5
after the base's first acts and person 1's making of the lane. -/

namespace Machine.LawsPairs.A5N

open Machine Machine.Laws Machine.ReachedExamples

def nMk5 : Act := mk5 (pers 1) 10 1 4
def nW : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 nMk5])
def nB : BaseRecord := nW.base.2
def nL : Line := (nW.lanes.line 5).getD ⟨{}, []⟩

#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 nMk5])
#guard nL.verdicts == [.taken]

-- everyJudgedActIsKept (W1): a stranger's row with a cause the record does
-- not hold sat where the old words asked nothing (new id, her own, a person's,
-- cause not true); the mended second clause asks the line's answer to be the
-- judge's, a refusal, where neon's line took it unjudged
def strangerFakeCause : Act :=
  let fake : ActId := .picked (.person 9) 5 777
  let i : ActId := .caused (.person 9) fake
  { id := i, sender := { who := .person 9, verifier := 0 }, place := .part 5,
    stamp := { base := 4 }, cause := some ⟨fake, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 9,
                 payload := .body (.row (.value 999)), slot := some (1, 1) }] }
#guard Table.v5.idsOnce && strangerFakeCause.idOk && (nL.held strangerFakeCause.id).isNone &&
  !strangerFakeCause.sender.who.isReaction && !nL.causeOk strangerFakeCause
#guard nL.answer Table.v5 nB strangerFakeCause ==
    .judged (judge Table.v5 nB nL.state strangerFakeCause) &&
  judge Table.v5 nB nL.state strangerFakeCause == .refused .backed

-- aVerdictReadsOnlyThePersonsItNames (W2): agent ⟨4, 9⟩'s act on the fixed
-- path of a lane person 1 made; two bases that differ only in a right to make
-- lanes the agent holds now agree by law 3 (the old relation, the frozen
-- `Policy.sameFor`, did not), and the core's verdict is the same; neon's
-- judge refusing it for that right differs, so it now fails the statement
def agFixedAct : Act :=
  { id := .picked (.agent ⟨4, 9⟩) 5 88, sender := ag9, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 5 88, 0⟩, kind := .here,
                 holder := .agent ⟨4, 9⟩, payload := .body .none }] }
def bWithMaker : BaseRecord :=
  nB.map (fun p => { p with makers := (⟨.picked (.person 4) 0 99, 0⟩, .agent ⟨4, 9⟩, 4) :: p.makers })
#guard decide (Policy.sameByLaw3 nL.state agFixedAct
    (policyFor nB nL.state agFixedAct) (policyFor bWithMaker nL.state agFixedAct)) &&
  !decide (Policy.sameFor nL.state agFixedAct
    (policyFor nB nL.state agFixedAct) (policyFor bWithMaker nL.state agFixedAct))
#guard judge Table.v5 nB nL.state agFixedAct == judge Table.v5 bWithMaker nL.state agFixedAct
-- an agent in a lane not yet made, its making act, still reads its rights
#guard Act.readsItsMakersByLaw3 {} agFixedAct &&
  !Act.readsItsMakersByLaw3 nL.state agFixedAct

end Machine.LawsPairs.A5N
