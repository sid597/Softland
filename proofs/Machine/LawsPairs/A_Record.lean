import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## A. The record -/

-- everyJudgedActIsKept: a refused act is kept with its refusal, the point it
-- was judged at and its root person; a taken act likewise; an act that is only
-- answered adds nothing
#guard (lineOf [dRow]).record == [⟨dRow, R .backed, {}, .person 4⟩]
#guard (lineOf [aRow]).record == [⟨aRow, T, {}, .person 1⟩]
#guard (lineOf [dRow, dRow]).record.length == 1
-- the point that is kept is the point the act was judged at, not its stamp
#guard ((run .v3 b5 lane3 (hSeen₂ ++ [blindRow])).record.getLast?.map
  (fun j => (j.verdict, j.act.stamp, j.point))) == some (R .limit, {}, { base := 1 })

/-- The state that the record alone gives: the fold of its taken acts. -/
def refold (s : State) (l : Line) : State :=
  (l.record.filter (fun j => j.verdict == .taken)).foldl (fun st j => st.take j.act j.point) s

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

/-- A's setting on part 5, through a door that stamped base point 1. -/
def setAt1 : Act := control 373 (me 1) 101 5 .setting (.num 1) { base := 1 }

-- aTakenActWritesOnlyAtItsOnePlace: a taken act moves the clock of its own
-- place to the point it was judged at, and no other clock; what it starts sits
-- at its place and carries that point, also when its own stamp is behind
#guard reachedOf (stateOf [setAt1]) (.part 5) == { base := 1 }
#guard reachedOf (stateOf [setAt1]) (.part 6) == {} && reachedOf (stateOf [setAt1]) .fixed == {}
#guard (find (stateOf [setAt1, aRow]).started 500).map (fun it => (it.place, it.stamp)) ==
  some (.part 5, { base := 1 })
#guard (find (stateOf [setAt1, rowIn 506 (me 1) 6 101 1]).started 506).map (·.stamp) == some {}
#guard reachedOf (stateOf [rowIn 506 (me 1) 6 101 1, setAt1]) (.part 6) == {} &&
  reachedOf (stateOf [here 366 1 101, setAt1]) .fixed == {}
-- a refused act moves no clock
#guard reachedOf (stateOf [{ dRow with stamp := { base := 3 } }]) (.part 5) == {}

-- anActIsJudgedAtTheLaterOfItsStampAndItsPlace: part 5 has reached point 1.
-- A row into part 5 that is stamped 0 is judged at 1, and one stamped 2 at 2.
-- A row into part 6, and an "I am here" on the fixed path, are judged at
-- their own stamp: the clock of part 5 does not reach them.
#guard judgingPoint .v3 (stateOf [setAt1]) aRow == { base := 1 } &&
  judgingPoint .v3 (stateOf [setAt1]) { aRow with stamp := { base := 2 } } == { base := 2 }
#guard judgingPoint .v3 (stateOf [setAt1]) (rowIn 506 (me 1) 6 101 1) == {} &&
  judgingPoint .v3 (stateOf [setAt1]) (here 366 1 101) == {}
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
#guard order₁.filterMap Arrival.baseAct? == order₂.filterMap Arrival.baseAct?
#guard [1, 2].all (fun n =>
  order₁.filterMap (Arrival.laneAct? n) == order₂.filterMap (Arrival.laneAct? n))
#guard w0.pointsExist .v3 order₁ && w0.pointsExist .v3 order₂
#guard w0.run .v3 order₁ == w0.run .v3 order₂
#guard ((w0.run .v3 order₁).lanes.line 1).map (·.verdicts) == some [T, R .backed]
#guard ((w0.run .v3 order₁).lanes.line 2).map (·.verdicts) == some [T, R .backed, T]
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
-- an act under an id that is not its sender's own uses no id, and is judged
-- again each time; and where the line reads no record, a resend is judged again
#guard !dAsA.idOk && (run .v3 b0 lane3 [dAsA, dAsA]).record.length == 2
#guard run .page b0 lane3 [aRow, aRow] != run .page b0 lane3 [aRow]

end Machine.LawsPairs
