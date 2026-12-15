import Machine.LawsDefs
import Machine.Laws.A_Record
import Machine.Pairs
import Machine.LawsPairs.Fixtures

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
-- the frozen core keeps the key in `Act.sent` and gives it `.used`
-- (the statement is false on the frozen core: next-edition.md)
#guard Machine.Laws.Act.signedDigest hereA == Machine.Laws.Act.signedDigest { hereA with sender := { hereA.sender with key := some 99 } } &&
  (run .v3 [pol0] lane3s [hereA]).answer .v3 [pol0]
    { hereA with sender := { hereA.sender with key := some 99 } } == .again T  -- edition 3: laws 32, 54 (C16), was .used
-- an act under an id that is not its sender's own uses no id, and is judged
-- again each time; and where the line reads no record, a resend is judged again
#guard !dAsA.idOk && (run .v3 b0 lane3 [dAsA, dAsA]).record.length == 2
#guard run .page b0 lane3 [aRow, aRow] != run .page b0 lane3 [aRow]

end Machine.LawsPairs
