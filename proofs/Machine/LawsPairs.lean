import Machine.Laws
import Machine.Pairs

/-!
# Test pairs for the statements of the laws

For each statement of `Machine/Laws.lean`, short histories in which the
guarded act is taken and in which it is refused, both run by the machine and
checked by evaluation (`#guard`). For a statement with hypotheses, one check
shows a history that meets them. Nothing here is a proof.

The fixtures are those of `Machine/Pairs.lean`: persons 1 (A), 2 (B), 3 (C),
4 (D); the lane `lane3` of A, B and C with T = 2; sign-in ways 7 and 8.

A comment `-- name` opens the checks of the statement `Laws.name`. Three
statements are false of the core as it stands; their checks run the history
that breaks them and are marked **the break**. A check marked "not a
statement" records a finding of the report.
-/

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
  ⟨threeOwners ++ [⟨104, p, 1⟩], 2, none, signatures⟩

/-- The owner act that adds person `p` as a fourth owner. -/
def addOwner (p : Nat) (signatures : Bool) (v : List Id) : Act :=
  ownerAct 900 (me 1) 100 (osPlus p signatures) v [⟨104, p, 1⟩]

/-- `removesBySilence`, by evaluation. -/
def silent (started : List Item) (now : Stamp) (a : Act) (os : OwnerState) : Bool :=
  !a.ends.isEmpty && a.starts.length == 1 &&
  a.ends.all (fun o => os.seats.any (fun seat =>
    seat.id == o && timedOut .v3 started os.timer now seat.person)) &&
  startsState a == some { os with
    seats := os.seats.filter (fun seat => !a.ends.contains seat.id),
    T := min os.T (((os.seats.filter (fun seat => !a.ends.contains seat.id)).map
      (·.weight)).foldl (· + ·) 0) } &&
  (os.family.silence a.ends).wins (votersOf a started)

/-- `isRemovalBySilence`, by evaluation. -/
def silentIn (s : State) (now : Stamp) (a : Act) : Bool :=
  (ownerState s.started).any (fun x => silent s.started now a x.2)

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

/-- A's "I am here", signed with her key 11. -/
def hereA : Act := here 712 1 101 {} 7 (some 11)

-- aVerdictReadsOnlyThePersonsItNames: an act on a part reads nothing of any
-- person; an act on the fixed path reads its sender's keys, and nobody else's
#guard judge .v3 [pol0] lane3 aRow == T
#guard judge .v3 [{ pol0 with keys := [], signedIn := [], makers := [(.agent 9, 4)] }] lane3 aRow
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
def lateHere : Act := here 365 2 102 { base := 3, time := 1 } 8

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
#guard (w0.run .v3 order₁).base.2.map (·.ways) == [[7, 8], [7, 8], [7, 8], [7]]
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

/-! ## B. Judging -/

-- theBaseJudgesAnActByItsNewestPolicy: way 8 is ended at the base's fourth
-- point. B's act through way 8, stamped with point 0, is judged by the policy
-- the base holds when it arrives: refused. Before the end it is taken.
#guard (runBase .v3 aBase3 (passBase endWay)).2.length == 4
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1 ==
  (runBase .v3 aBase3 (passBase endWay)).1.step .v3
    [policyOf (runBase .v3 aBase3 (passBase endWay)).1.state] (late.atBasePoint 4)
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1.verdicts.getLast? == some (R .backed)
#guard base3 [late] == [T]

-- anActComesThroughALiveSignInWay: way 9 is no way; way 8 is ended at point 1
#guard verdicts .v3 b0 lane3 [aRow, rowIn 502 (me 1 9) 5 101 2] == [T, R .backed]
#guard verdicts .v3 [pol0, { pol0 with ways := [7] }] lane3
  [rowIn 502 (me 1 8) 5 101 2, rowIn 503 (me 1 8) 5 101 3 1 { base := 1 }] == [T, R .backed]

/-- A rule on part 5: no value over 5. -/
def ruleAt5 : Act := control 341 (me 1) 101 5 .rule (.rule (.valueAtMost 5))

-- aTakenRowMeetsEveryRule: a rule of the part, and a global rule of the base
#guard verdicts .v3 b0 lane3 [ruleAt5, rowIn 520 (me 1) 5 101 1 9, rowIn 521 (me 1) 5 101 2 3] ==
  [T, R .rule, T]
#guard verdicts .v3 (bGlobal (.valueAtMost 5)) lane3
  [rowIn 522 (me 1) 6 101 1 9, rowIn 523 (me 1) 6 101 2 3] == [R .rule, T]

-- aTakenWriteIsWithinTheLimitInForce: the base's cap of 1 holds under a lane
-- limit of 9; a lane limit of 1 holds with no cap; with neither, both pass
#guard verdicts .v3 bCap lane3 [bigLimit, g1, g4] == [T, T, R .limit]
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 5 .limit (.num 1), g1, g4] == [T, T, R .limit]
#guard verdicts .v3 b0 lane3 [g1, g4] == [T, T]
-- the limit is the part's own: a later limit of 9 on part 6 lifts nothing in
-- part 5
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 5 .limit (.num 1),
  control 342 (me 1) 101 6 .limit (.num 9), g1, g4] == [T, T, T, R .limit]

-- aGlobalRuleLooksOnlyAtTheAct: the base takes a global rule that looks only
-- at the act, and none that reads a part
#guard base3 (passBase (fun v => setRule 602 (me 1) v (.valueAtMost 9))) == [T, T, T]
#guard base3 (passBase (fun v => setRule 602 (me 1) v (.rowsAtMost 9))) == [T, T, R .backed]

-- anIdComesFromItsSenderAndItsCause: a reaction's act under an id that comes
-- from another act than its cause, and a person's act under another's id, are
-- refused in the code's name
#guard replies .v3 b0 lane3 (hReact ++ [fired]) == [.judged T, .judged T, .judged T]
#guard replies .v3 b0 lane3
  (hReact ++ [{ fired with id := .caused (.reaction 7) (own (me 1) 999) }]) ==
  [.judged T, .judged T, .judged (R .code)]
#guard replies .v3 b0 lane3 [dAsA] == [.judged (R .code)]

/-! ## C. Stored code -/

/-- Two operations on a counter. `dec` takes one off and comes back to itself,
and ends with 0 when the counter is at 0. `halt` ends with the counter. -/
inductive Op2 where
  | dec | halt

def ops2 : Interp.Ops Nat Nat :=
  { Op := Op2,
    run := fun op n =>
      match op with
      | .dec => if n == 0 then (n, .done 0) else (n - 1, .goto 0)
      | .halt => (n, .done n),
    cost := fun op =>
      match op with
      | .dec => ⟨1, 2⟩
      | .halt => ⟨1, 0⟩ }

def countDown : List ops2.Op := [Op2.dec]

/-- The same operations, with `dec` free. -/
def opsFree : Interp.Ops Nat Nat := { ops2 with cost := fun _ => ⟨0, 0⟩ }

/-- A later edition: the two operations as they were, and a third. -/
def ops3 : Interp.Ops Nat Nat :=
  { Op := Option Op2,
    run := fun op n =>
      match op with
      | some o => ops2.run o n
      | none => (n + 1, .goto 0),
    cost := fun op =>
      match op with
      | some o => ops2.cost o
      | none => ⟨5, 5⟩ }

/-- An edition that changes what `dec` costs. -/
def opsDear : Interp.Ops Nat Nat := { ops2 with cost := fun _ => ⟨3, 3⟩ }

-- aRunWithinItsBudgetEnds: a run of budget 2 has ended after 3 operations,
-- whatever its input; where an operation is free, a run need not end
#guard (Interp.runFor ops2 countDown ⟨2, 100⟩ 3 (Interp.start 5)).ended
#guard (Interp.runFor ops2 countDown ⟨2, 100⟩ 3 (Interp.start 5)) == .over ⟨2, 4⟩
#guard (Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)) == .done 0 ⟨4, 8⟩
#guard !(Interp.runFor opsFree countDown ⟨2, 100⟩ 3 (Interp.start 5)).ended
#guard !(Interp.runFor opsFree countDown ⟨2, 100⟩ 1000 (Interp.start 2000)).ended

-- aRunCostsNoMoreThanItsBudget: in steps and in bytes; the operation that does
-- not fit is not run
#guard (Interp.runFor ops2 countDown ⟨10, 3⟩ 11 (Interp.start 3)) == .over ⟨1, 2⟩
#guard (List.range 12).all (fun n =>
  (Interp.runFor ops2 countDown ⟨10, 3⟩ n (Interp.start 3)).spent.within ⟨10, 3⟩)
#guard (Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)).spent.within ⟨10, 100⟩
#guard !(Interp.Cost.within ⟨11, 0⟩ ⟨10, 100⟩) && !(Interp.Cost.within ⟨0, 101⟩ ⟨10, 100⟩)

-- aRunGivesTheSameValueEveryTime: once ended, a longer run is the same run; a
-- run that has not ended yet is not
#guard Interp.runFor ops2 countDown ⟨10, 100⟩ 4 (Interp.start 3) ==
  Interp.runFor ops2 countDown ⟨10, 100⟩ 50 (Interp.start 3)
#guard Interp.runFor ops2 countDown ⟨10, 100⟩ 3 (Interp.start 3) !=
  Interp.runFor ops2 countDown ⟨10, 100⟩ 4 (Interp.start 3)
#guard Interp.runFor ops2 ([] : List Op2) ⟨10, 100⟩ 5 (Interp.start 3) == .stuck ⟨0, 0⟩

-- aLaterEditionRunsOldCodeTheSame: old code runs the same under an edition
-- that kept its operations, and not under one that changed a cost
#guard (List.range 12).all (fun n =>
  Interp.runFor ops3 (countDown.map some) ⟨10, 100⟩ n (Interp.start 3) ==
    Interp.runFor ops2 countDown ⟨10, 100⟩ n (Interp.start 3))
#guard Interp.runFor opsDear countDown ⟨10, 100⟩ 11 (Interp.start 3) !=
  Interp.runFor ops2 countDown ⟨10, 100⟩ 11 (Interp.start 3)

/-- What the refusers are given of part 5 for A's row, with the rules `rs`. -/
def viewWith (rs : List Rule) : View := { viewOf .v3 lane3 aRow with rules := rs }

-- aStoredRuleCanOnlyRefuse: A's row of 3 is allowed; one more rule refuses
-- it; no further rule lets it through again
#guard Allowed aRow (viewWith []) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith [.valueAtMost 9, .valueAtMost 1]) .open pol0 3 Table.v3.code
#guard !Allowed aRow (viewWith []) .open { pol0 with globalRules := [.valueAtMost 1] } 3
  Table.v3.code

-- aRuleRefusesOnlyARowOfItsOwnPart: a rule of part 6 refuses a row of part 6,
-- no row of part 5, and no give
#guard verdicts .v3 b0 lane3
  [control 341 (me 1) 101 6 .rule (.rule (.rowsAtMost 0)), aRow, rowIn 506 (me 1) 6 101 1,
   give 307 (me 1) 101 (.person 4) ⟨6, true, false, false⟩] == [T, T, R .rule, T]

/-- A row of value `v` as an act starts it. -/
def rowOf (v : Nat) : Start := firstStart (rowIn 520 (me 4) 5 372 1 v)

-- aRuleReadsItsPartThroughWhatTheSenderMaySee: a rule that reads the part only
-- for a value over 5. A sender who may not see is refused on a row of 9, on
-- which it reads, and not on a row of 3. A sender who sees gets what the rule
-- says. A rule that looks only at the act says the same to both.
#guard (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) none
#guard !(Rule.bigRowsAtMost 5 0).objects true (rowOf 3) none
#guard !(Rule.bigRowsAtMost 5 1).objects true (rowOf 9) (some [])
#guard (Rule.bigRowsAtMost 5 0).objects true (rowOf 9) (some [])
#guard (Rule.valueAtMost 5).objects true (rowOf 9) none &&
  (Rule.valueAtMost 5).objects true (rowOf 9) (some [])
#guard !(Rule.valueAtMost 5).objects true (rowOf 3) none
-- call 4, before the third pass: she is refused on every row
#guard (Rule.bigRowsAtMost 5 0).objects false (rowOf 3) none
-- on the machine: D may write on part 5 and may not see it
#guard verdicts .v3 b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, T, R .rule]

/-! ## D. Owners -/

-- aWellMadeStateStaysWellMade: the first states are well made, and stay so
#guard lane3.wellMade && lane3t.wellMade && lane3s.wellMade && aBase3.wellMade &&
  ({} : State).wellMade
#guard (stateOf [g1, g2, g3, g4, endG, regive]).wellMade && (stateOf h27).wellMade
#guard (runBase .v3 aBase3 (passBase endWay)).1.state.wellMade
#guard (run .v3 b0 {} [make 10 (me 4) 4, row 20 (me 4) 5 11 1]).state.wellMade
-- an owner act that leaves C out and does not end her ownership, and a lend
-- that does not hang, are refused, so the state stays well made
#guard (stateOf (passTwo (fun v => ownerAct 800 (me 1) 100 os2 v))).wellMade
#guard (stateOf [g1, { g2 with starts := g2.starts.map (fun st =>
  { st with hangs := false }) }]).wellMade
-- a state with two slots of owner states is not; nor one that ends what it
-- never started; and the core as it was before the mend left the first kind
#guard !twoSlots.wellMade && !({ lane3 with ended := [7] } : State).wellMade
#guard !(run old b0 lane3 (passTwo freshSlot)).state.wellMade

-- onlyAPersonIsAnOwner: D has signed in and is added; person 5 has not; an
-- agent is no owner; and where the new state has signatures on, D, who has no
-- key, is not added
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 4 false)) == [T, T, T]
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 5 false)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  { addOwner 4 false v with starts := (addOwner 4 false v).starts.map (fun st =>
      if st.kind == .ownership then { st with holder := .agent 9 } else st) })) ==
  [T, T, R .backed]
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 4 true)) == [T, T, R .code]
#guard verdicts .v3 [{ pol0 with keys := pol0.keys ++ [(4, 14)] }] lane3
  (passTwo (addOwner 4 true)) == [T, T, T]

/-- The owner act that turns signatures on and keeps the four owners. -/
def optIn (v : List Id) : Act := ownerAct 910 (me 1) 900 (osPlus 4 true) v

-- Not a statement: law 16 and a lane that opts in. D has no key and is an
-- owner of a lane without signatures. The lane then turns signatures on and
-- keeps her: taken. She can send no voice and no "I am here" there. The law's
-- sentence can be read to ask a key of every owner the lane keeps.
#guard verdicts .v3 b0 lane3
  (passTwo (addOwner 4 false) ++
    [voice 911 1 101 (optIn []) (some 900), voice 912 2 102 (optIn []) (some 900),
     optIn [911, 912], here 913 4 104]) == [T, T, T, T, T, T, R .backed]

-- everyWeightIsAtLeastOne: an owner state with a weight of 0 is refused
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  ownerAct 800 (me 1) 100 ⟨[⟨101, 1, 0⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], 2, none, false⟩ v)) ==
  [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  ownerAct 800 (me 1) 100 ⟨[⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], 3, none, false⟩ v)) ==
  [T, T, T]

-- theOwnerStateSaysWhoOwns: an owner act whose state leaves C out and does
-- not end her ownership is refused; one that ends it is taken, and the state
-- then says who owns
#guard verdicts .v3 b0 lane3 (passTwo (fun v => ownerAct 800 (me 1) 100 os2 v)) ==
  [T, T, R .backed]
#guard (lineOf h27).verdicts.getLast? == some T && (stateOf h27).ownersAsSaid
#guard !({ lane3 with ended := [103] } : State).ownersAsSaid

-- onlyAnOwnerActChangesTheOwnerState: a challenge, an "I am here" and a give
-- leave it; an owner act replaces it
#guard ownerState (stateOf [challenge 361 1 101 2, here 365 2 102, g1]).started ==
  ownerState lane3.started
#guard ownerState (stateOf [v201, v202, raiseT 110 [201, 202]]).started !=
  ownerState lane3.started

-- anActThatTakesTPassesInOneWay: which acts take T
#guard takesT lane3 (cl []) && takesT lane3 (raiseT 110 []) && !takesT lane3 aRow &&
  !takesT lane3 (here 2 1 101) && !takesT {} (make 10 (me 4) 4)
#guard takesT (stateOf [g1, up]) (erase []) && !takesT (stateOf [g1, up])
  (endOf 402 (me 4) (.part 5) [401])
#guard takesT aBase3 (endWay []) && takesT aBase3 (handTo 660 (.person 4) .globalRule []) &&
  takesT aBase3 (revokeB []) && !takesT aBase3 dropKey
-- a close on two voices is taken; on one voice, on voices for another act, on
-- a voice that was taken back, and on a voice given under an owner state that
-- has been replaced, it is refused
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100),
  voice 352 2 102 (cl []) (some 100), cl [351, 352]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), cl [351]] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [v201, v202, cl [201, 202]] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100),
  voice 352 2 102 (cl []) (some 100), takeBack, cl [351, 352]] == [T, T, T, R .live]
#guard verdicts .v3 b0 lane3 (hSurvives true) == [T, T, T, T, T, R .backed]
-- the other acts that take T: another's bytes, a piece of the policy, a hand
#guard verdicts .v3 b0 lane3 (hErase true) == [T, T, T, T, T, T, T, T]
#guard verdicts .v3 b0 lane3 [g1, up, erase [101]] == [T, T, R .backed]
#guard base3 [handTo 660 (.person 4) .globalRule [101]] == [R .backed]
#guard base3 (passBase (handTo 660 (.person 4) .globalRule)) == [T, T, T]

-- aVoiceIsItsOwnersOwnAct: A's voice is taken. A voice that A sends in B's
-- name, a voice of A's from B's ownership, an agent's voice on a borrow from
-- A, and a voice under an owner state that is not the current one are refused
#guard verdicts .v3 b0 lane3 [voice 354 1 101 (cl []) (some 100)] == [T]
#guard verdicts .v3 b0 lane3
  [{ voice 354 1 101 (cl []) (some 100) with
     starts := (voice 354 2 101 (cl []) (some 100)).starts }] == [R .backed]
#guard verdicts .v3 b0 lane3 [voice 354 1 102 (cl []) (some 100)] == [R .backed]
#guard verdicts .v3 b0 lane3
  [{ voice 354 1 101 (cl []) (some 100) with
     starts := (voice 354 1 102 (cl []) (some 100)).starts }] == [R .backed]
#guard verdicts .v3 b0 lane3
  [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, lentVoice] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [voice 354 1 101 (cl []) (some 612)] == [R .backed]

-- onlyItsOwnerTakesAVoiceBack: A takes her voice back; B does not take it for
-- her
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), takeBack] == [T, T]
#guard verdicts .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100), endOf 353 (me 2) .fixed [351] [102]] == [T, R .backed]

/-- An owner act that gives A a weight of 3 and sets T to `t`. -/
def heavyA (t : Nat) (v : List Id) : Act :=
  ownerAct 800 (me 1) 100 ⟨[⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], t, none, false⟩ v

-- anOwnerActIsJudgedByTheStateItLeaves: with T at 4 no change passes without
-- A, and the act is taken: the code holds no rule on it. With T at 3 A reaches
-- it alone, and with T at 6 nobody reaches it: refused in the code's name. In
-- a closed lane it is refused by close.
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 4)) == [T, T, T]
#guard (Family.weighted [(101, 3), (102, 1), (103, 1)] 4).blockers.wins [101]
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 3)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 6)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3t (hBefore offTimer ++ [offTimer [811, 812]]) ==
  [T, T, T, T, T, R .close]
-- laws 17 and 18, as the statement says them: the state with T at 4 meets
-- them, and those with T at 3 and at 6 do not
#guard [4, 3, 6].map (fun t =>
  (⟨[⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], t, none, false⟩ : OwnerState).meetsLaws17And18) ==
  [true, false, false]
-- its hypotheses hold of that act: it is live and backed where it is sent
#guard liveWith Table.v3.staleInLive (heavyA 4 [811, 812])
    (stateOf ((passTwo (heavyA 4)).take 2)).started
    (stateOf ((passTwo (heavyA 4)).take 2)).ended &&
  Backed (heavyA 4 [811, 812]) (stateOf ((passTwo (heavyA 4)).take 2)).started
    (stateOf ((passTwo (heavyA 4)).take 2)).ended {} pol0.toSignIns .v3

-- aLimitAppliesOnlyToWritesAndGives: with a limit of 0 on part 5 a rule, a
-- setting of the limit and an "I am here" are taken; a row and a give are not
#guard verdicts .v3 b0 lane3
  [control 340 (me 1) 101 5 .limit (.num 0), ruleAt5, here 2 1 101, aRow, g1] ==
  [T, T, T, R .limit, R .limit]
-- **the break**: with the base's cap at 0, a voice that names a give is
-- refused in a limit's name, on the fixed path. A voice for a close is not.
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3
  [voice 811 1 101 g1 (some 100), voice 812 1 101 (cl []) (some 100)] == [R .limit, T]

-- onlyTheMakingOfALaneIsJudgedByThePolicy: the base's owners narrowed who may
-- make a lane to person 3. D makes none. An owner act of a lane that is made
-- is not judged by that.
#guard verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy]
#guard verdicts .v3 bNarrow lane3 [v201, v202, raiseT 110 [201, 202]] == [T, T, T]

-- whatOnlyTakesAwayIsAtLevelZero: the ending of a permission, the erasing of
-- bytes, the taking back of a voice, the revoking of a key, the erasing of a
-- vault entry, the ending of a hand; an "I am here", a challenge, a voice for
-- an erase
#guard [endOf 382 (me 4) (.part 5) [301], endOf 402 (me 4) (.part 5) [401],
    here 2 1 101, challenge 361 1 101 2, voice 421 1 101 (erase []) (some 100)].all
  (fun a => levelAt .v3 (stateOf [g1, up]) {} a == 0)
#guard levelAt .v3 (stateOf [voice 351 1 101 (cl []) (some 100)]) {} takeBack == 0
#guard [dropKey, endOf 654 (me 4) (.person 4) [97]].all (fun a => levelAt .v3 aBase3 {} a == 0)
#guard levelAt .v3 (runBase .v3 aBase3 (passBase (handTo 660 (.person 4) .globalRule))).1.state {}
  (endOf 662 (me 4) .policy [660]) == 0
-- the close, an owner act, a voice for a close and the end of a sign-in way
-- are not
#guard [cl [], raiseT 110 [], voice 351 1 101 (cl []) (some 100)].all
  (fun a => levelAt .v3 lane3 {} a == 1)
#guard levelAt .v3 aBase3 {} (endWay []) == 1

/-- An act that would start an "open" in the base, signed by A. -/
def startOpen (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .fixed,
    starts := [{ id := 670, kind := .lane, holder := .person 1, payload := .body .none }],
    standsOn := v }

-- theBaseNeverCloses: not even by T does the base get an "open", so there is
-- nothing to close; a lane that is not made yet gets one
#guard base3 (passBase startOpen) == [T, T, R .backed]
#guard isBase (runBase .v3 aBase3 (passBase startOpen)).1.state.started
#guard base3 [close 671 (me 1 7 (some 11)) (some 100)] == [R .live]
#guard !isBase (run .v3 b0 {} [make 10 (me 4) 4]).state.started

-- aClosedLaneStaysClosed: after the close, and after everything a closed lane
-- still takes
#guard openOf (stateOf (hClosed.take 5)) == .open && openOf (stateOf hClosed) == .closed
#guard openOf (run .v3 b0 lane3t (hShut ++ hStill)).state == .closed
#guard openOf (stateOf (hClosed ++ [endOf 382 (me 4) (.part 5) [301]])) == .closed

-- whatAClosedLaneTakes: no row, no give, no limit; an "I am here", a
-- challenge, and the end of a permission
#guard verdicts .v3 b0 lane3t
  (hShut ++ [rowIn 380 (me 4) 5 301 2, g4, control 340 (me 1) 101 5 .limit (.num 9),
             here 2 1 101, challenge 361 1 101 2, endOf 382 (me 4) (.part 5) [301]]) ==
  [T, T, T, T, T, R .close, R .close, R .close, T, T, T]
-- an owner act by T is refused; a removal by silence is taken
#guard verdicts .v3 b0 lane3t (hBefore removeCByT ++ [removeCByT [811, 812]]) ==
  [T, T, T, T, T, R .close]
#guard (verdicts .v3 b0 lane3t (hShut ++ hStill)).getLast? == some T

/-- A gives D see on part 5, A writes a row there, and A and B close the
lane. -/
def hRead : List Act :=
  [g1, aRow, voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100),
   cl [351, 352]]

-- aClosedLaneStaysReadable: D reads the same row before the close and after
#guard (lineOf hRead).verdicts.getLast? == some T
#guard (((lineOf (hRead.take 4)).seenBy 4).rows.map (·.id)) == [500]
#guard ((lineOf hRead).seenBy 4).rows == ((lineOf (hRead.take 4)).seenBy 4).rows

/-- The state in which A has challenged B and C at time 0 and given her voice
to their removal. -/
def sSilent : State := (run .v3 b0 lane3t (hCapture 10 |>.take 3)).state

-- aRemovalBySilenceIsTaken: at time 10 the removal rests on silence, is live
-- and backed, and is taken; in a closed lane too. At time 9 their time has not
-- run out, and it is refused.
#guard silentIn sSilent { time := 10 } (removeBC [363] 10) &&
  (ownerState sSilent.started).any (fun x => x.2.meetsLaws17And18)
#guard liveWith Table.v3.staleInLive (removeBC [363] 10) sSilent.started sSilent.ended &&
  Backed (removeBC [363] 10) sSilent.started sSilent.ended { time := 10 } pol0.toSignIns .v3
#guard judge .v3 b0 sSilent (removeBC [363] 10) == T
#guard verdicts .v3 b0 lane3t (hShut ++ hStill.drop 3) == [T, T, T, T, T, T, T, T, T]
#guard !silentIn sSilent { time := 9 } (removeBC [363] 9)
#guard judge .v3 b0 sSilent (removeBC [363] 9) == R .backed
-- what a removal by silence is, as the statements say it and as the core
-- checks it, agree on these acts
#guard [(9, removeBC [363] 9), (10, removeBC [363] 10), (10, cl [363]), (10, removeC [363])].all
  (fun x => silentIn sSilent { time := x.1 } x.2 ==
    restsOnSilence .v3 x.2 sSilent.started { time := x.1 })

/-- A's removal of B and C, with another new state than law 21's. -/
def removeInto (os : OwnerState) (ends : List Id := [102, 103]) (v : List Id := [363]) : Act :=
  ownerAct 370 (me 1) 100 os v [] ends { time := 10 }

/-- The same history, with A's voice given to `act`. -/
def hSilentFor (act : Act) : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, voice 363 1 101 act (some 100), act]

-- aRemovalWithoutTheVoicesRestsOnSilence: a removal that also turns the timer
-- off, one that also raises A's weight, one that keeps T at 2, and one that
-- removes B alone while C's time has run out too, are refused
#guard verdicts .v3 b0 lane3t (hSilentFor (removeBC [363] 10)) == [T, T, T, T]
-- one that comes before their time has run out is refused
#guard verdicts .v3 b0 lane3t (hCapture 9) == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto ⟨[⟨101, 1, 1⟩], 1, none, false⟩)) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto ⟨[⟨101, 1, 2⟩], 1, some 10, false⟩)) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto ⟨[⟨101, 1, 1⟩], 2, some 10, false⟩)) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t
  (hSilentFor (removeInto ⟨[⟨101, 1, 1⟩, ⟨103, 3, 1⟩], 2, some 10, false⟩ [102])) ==
  [T, T, T, R .backed]

-- onlyAnOwnerChallengesAnother: A challenges B. D, who owns nothing,
-- challenges nobody; A does not challenge herself, nor D, who is no owner.
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 2] == [T]
#guard verdicts .v3 b0 lane3 [g1, challenge 361 4 301 2] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 1] == [R .backed]
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 4] == [R .backed]

/-- Whether B's time has run out at time `now`, with the timer at 10. -/
def bIsOut (h : List Act) (now : Nat) : Bool :=
  timedOut .v3 (run .v3 b0 lane3t h).state.started (some 10) { time := now } 2

-- aSecondChallengeChangesNothing: A challenges B at time 0. C's challenge of
-- B at time 5 changes nothing: B's time runs out at 10, as before.
#guard [9, 10, 14, 15].map (bIsOut [challenge 361 1 101 2]) == [false, true, true, true]
#guard [9, 10, 14, 15].map
  (bIsOut [challenge 361 1 101 2, challenge 369 3 103 2 { time := 5 }]) ==
  [false, true, true, true]
#guard openChallenges .v3 2 (run .v3 b0 lane3t [challenge 361 1 101 2]).state.started != []
-- with no challenge open, C's is the first, and her time runs from it
#guard [9, 10, 14, 15].map (bIsOut [challenge 369 3 103 2 { time := 5 }]) ==
  [false, false, false, true]

-- herAnswerStopsHerClock: B's "I am here", and B's voice, stop it. Where
-- signatures are on, her "I am here" with no signature is refused, and does
-- not.
#guard bIsOut [challenge 361 1 101 2, here 365 2 102] 100 == false
#guard bIsOut [challenge 361 1 101 2, voice 367 2 102 (cl []) (some 100)] 100 == false
#guard verdicts .v3 b0 lane3s [challenge 361 1 101 2 {} (some 11), here 365 2 102] ==
  [T, R .backed]
#guard timedOut .v3
  (run .v3 b0 lane3s [challenge 361 1 101 2 {} (some 11), here 365 2 102]).state.started
  (some 10) { time := 100 } 2

-- anIAmHereIsTakenWhileSheOwns: in a closed lane whose part has a limit of 0
-- and a rule; with the timer on or off; signed where signatures are on
#guard (verdicts .v3 b0 lane3 (hClosed ++ [here 2 2 102])).getLast? == some T
#guard verdicts .v3 b0 lane3t [here 2 2 102] == [T] && verdicts .v3 b0 lane3 [here 2 2 102] == [T]
#guard verdicts .v3 b0 lane3s [here 2 2 102 {} 7 (some 12)] == [T]
-- not without a signature there, not through a way that is not live, not once
-- her ownership is ended, and not for someone who owns nothing
#guard verdicts .v3 b0 lane3s [here 2 2 102] == [R .backed]
#guard verdicts .v3 b0 lane3 [here 2 2 102 {} 9] == [R .backed]
#guard (verdicts .v3 b0 lane3 (h27 ++ [here 2 3 103])).getLast? == some (R .live)
#guard verdicts .v3 b0 lane3 [g1, here 2 4 301] == [T, R .backed]

/-- An owner act that only sets the timer to `n`. -/
def setTimer (n : Nat) (v : List Id) : Act :=
  ownerAct 372 (me 1) 100 ⟨threeOwners, 2, some n, false⟩ v

-- noSetOfOwnersGainsByAShorterTimer: A alone does not shorten the timer; A and
-- B do. Nor does A shorten it inside a removal by silence.
#guard verdicts .v3 b0 lane3t [voice 811 1 101 (setTimer 1 []) (some 100), setTimer 1 [811]] ==
  [T, R .backed]
#guard verdicts .v3 b0 lane3t (passTwo (setTimer 1)) == [T, T, T]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto ⟨[⟨101, 1, 1⟩], 1, some 1, false⟩)) ==
  [T, T, T, R .backed]

/-- A lends write on part 5 to `:system`. -/
def lendSys : Act := lend 320 (me 1) 101 .system ⟨5, false, true, false⟩

/-- A row sent under `:system`, standing on that lend. -/
def sysRow : Act :=
  { id := .picked .system 1, sender := { who := .system }, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .system, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some 320 }],
    standsOn := [320] }

-- systemOwnsNothingAndWritesNoFact: nobody gives `:system` a right, and no
-- owner act makes it an owner
#guard verdicts .v3 b0 lane3 [give 320 (me 1) 101 .system ⟨5, false, true, false⟩] == [R .backed]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  { addOwner 4 false v with starts := (addOwner 4 false v).starts.map (fun st =>
      if st.kind == .ownership then { st with holder := .system } else st) })) ==
  [T, T, R .backed]
-- **the break**: a holder lends to `:system`, and `:system` then writes a row
#guard verdicts .v3 b0 lane3 [lendSys, sysRow] == [T, T]
#guard (find (stateOf [lendSys]).started 320).map (·.holder) == some .system

-- whoMayMakeALaneIsThePolicys: a person who has signed in makes a lane; where
-- the base's owners narrowed it, only one who holds the right
#guard verdicts .v3 b0 {} [make 10 (me 4) 4] == [T]
#guard verdicts .v3 bNarrow {} [make 10 (me 3) 3] == [T]
#guard verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy]
#guard verdicts .v3 b0 {} [make 10 (me 5) 5] == [R .code]

/-- The act that makes a lane with its timer set. -/
def makeTimed (id : Id) (s : Sender) (owner : Nat) (timer : Option Nat) : Act :=
  { id := own s id, sender := s, place := .fixed,
    starts := [{ id := id, kind := .lane, holder := .person owner, payload := .body .none },
               { id := id + 1, kind := .ownership, holder := .person owner,
                 payload := .body .none },
               { id := id + 2, kind := .ownerState, holder := .person owner,
                 payload := .body (.owners ⟨[⟨id + 1, owner, 1⟩], 1, timer, false⟩),
                 slot := some (0, 0) }] }

-- aPersonWhoHasSignedInMakesALane: with the timer off or on; not through a
-- way that is not live
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4) 4 none] == [T]
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4) 4 (some 5)] == [T]
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4 9) 4 none] == [R .backed]
#guard (ownerState (run .v3 b0 {} [makeTimed 10 (me 4) 4 (some 5)]).state.started).map
  (fun x => x.2.timer) == some (some 5)

-- aLaneIsMadeOnce: the second making act is refused, and the lane is open
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, make 20 (me 3) 3] == [T, R .backed]
-- nor does a second making act take the lane over by ending the first owner's
-- ownership
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, { make 20 (me 3) 3 with ends := [11] }] ==
  [T, R .backed]
#guard openOf (run .v3 b0 {} [make 10 (me 4) 4]).state == .open
#guard unmade ({} : State).started && !unmade (run .v3 b0 {} [make 10 (me 4) 4]).state.started

/-! ## E. Permissions -/

-- passingARightToAPersonNeedsTheRightToGive: 304 carries see and no right to
-- give: D neither gives nor lends it to a person. From 301, which carries the
-- right to give, she does both.
#guard verdicts .v3 b0 lane3
  [g4, give 306 (me 4) 304 (.person 3) ⟨5, true, false, false⟩,
   lend 307 (me 4) 304 (.person 3) ⟨5, true, false, false⟩] == [T, R .backed, R .backed]
#guard verdicts .v3 b0 lane3
  [g1, give 306 (me 4) 301 (.person 3) ⟨5, true, false, false⟩,
   lend 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩] == [T, T, T]

-- agentsRunsAndReactionsOnlyBorrow: nobody gives to an agent or to a stored
-- reaction; a lend to one is taken, and it hangs
#guard verdicts .v3 b0 lane3
  [g1, give 306 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩,
   give 307 (me 4) 301 (.reaction 7) ⟨5, true, false, false⟩, g2] == [T, R .backed, R .backed, T]
#guard verdicts .v3 b0 lane3
  [g1, { g2 with starts := g2.starts.map (fun st => { st with hangs := false }) }] ==
  [T, R .backed]

-- anOwnerHoldsEveryPartOfHerLane: A may see every part, and writes on a part
-- that nobody named before; D may not. Once C's ownership is ended she sees
-- part 6 on the right A gave her, and part 5 no more.
#guard maySee lane3 (.person 1) (.part 77) && !maySee lane3 (.person 4) (.part 77)
#guard rightOn (Item.ownership ⟨101, 1, 1⟩) (.part 77) == some ⟨77, true, true, true⟩
#guard verdicts .v3 b0 lane3 [rowIn 507 (me 1) 77 101 1] == [T]
#guard maySee (stateOf h27) (.person 3) (.part 6) && !maySee (stateOf h27) (.person 3) (.part 5)
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.person 2)).map (·.id) == [301, 302, 303, 306]

/-- D gives person 5 see on part 5 from the right 301 that A gave her. -/
def hGiven : List Act := [g1, g5]

-- aPermissionIsEndedByOneOfFour: person 5 holds 306, D gave it from 301, and C
-- is an owner: each ends it. B, standing on nothing, does not; agent 9, which
-- only borrows from 301, does not; and D does not once 301 is ended.
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 5) (.part 5) [306]]) == [T, T, T]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 4) (.part 5) [306]]) == [T, T, T]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 3) (.part 5) [306] [103]]) == [T, T, T]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 2) (.part 5) [306]]) == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 (hGiven ++ [g2, endOf 313 (agent 9) (.part 5) [306] [302]]) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endG, endOf 313 (me 4) (.part 5) [306]]) ==
  [T, T, T, R .backed]
-- a lender above ends what was lent below her
#guard verdicts .v3 b0 lane3 [g1, g2, g3, endOf 311 (me 4) (.part 5) [303]] == [T, T, T, T]

-- whoMayEndAPermissionMaySeeIt: the same parties see 306, and no other
#guard [Party.person 5, .person 4, .person 3].all (fun who =>
  ((lineOf hGiven).rightsSeenBy who).any (fun it => it.id == 306))
#guard !((lineOf (hGiven ++ [g2])).rightsSeenBy (.agent 9)).any (fun it => it.id == 306)
#guard !((lineOf (hGiven ++ [endG])).rightsSeenBy (.person 4)).any (fun it => it.id == 306)

-- aPermissionIsSeenByTheSameFour: person 5 holds 306, D gave it from 301, and
-- A, B and C own: these see it. Person 6 and agent 9, which borrows from 301,
-- do not. An agent sees what is lent below it, and its lender sees that too.
#guard [Party.person 1, .person 2, .person 3, .person 4, .person 5, .person 6, .agent 9].map
  (fun who => ((lineOf (hGiven ++ [g2])).rightsSeenBy who).any (fun it => it.id == 306)) ==
  [true, true, true, true, true, false, false]
#guard ((lineOf [g1, g2, g3]).rightsSeenBy (.agent 9)).map (·.id) == [302, 303] &&
  ((lineOf [g1, g2, g3]).rightsSeenBy (.agent 10)).map (·.id) == [303] &&
  ((lineOf [g1, g2, g3]).rightsSeenBy (.person 4)).map (·.id) == [301, 302, 303]
-- once C's ownership is ended she sees what she holds and what she lent, and
-- no more what others hold, the give she made from that ownership among it
#guard ((lineOf (h27 ++ hGiven)).rightsSeenBy (.person 3)).map (·.id) == [320, 322]

-- anOwnershipIsEndedOnlyByAnOwnerAct: C does not end her own ownership by
-- naming it; an owner act that leaves her out does
#guard verdicts .v3 b0 lane3 [endOf 390 (me 3) .fixed [103] [103]] == [R .backed]
#guard (lineOf h27).verdicts.getLast? == some T && !live h27 103

/-- A permission as the line holds it: of kind `k`, on part 5, with see and no
write. -/
def seeOn5 (k : Kind) : Item :=
  { id := 304, kind := k, holder := .person 4, payload := .body (.right ⟨5, true, false, false⟩),
    place := .part 5 }

-- aPermissionIsOnOnePartAndGivesWhatItSays: a give and a lend of see on part
-- 5 give see there and no write, and nothing on part 6, on the fixed path or
-- on the policy; a release gives no right, and neither does a row
#guard [Kind.given, .lent].all (fun k =>
  rightOn (seeOn5 k) (.part 5) == some ⟨5, true, false, false⟩ &&
  [Place.part 6, .fixed, .policy, .person 4].all (fun pl => rightOn (seeOn5 k) pl == none))
#guard [Kind.release, .row, .hold, .voice].all (fun k => rightOn (seeOn5 k) (.part 5) == none)

-- whoMaySee: D may see part 5 on a give of see, and not part 6; not on a give
-- of write alone; not once her give is ended; and agent 9, which borrows
-- write from her, may not see, while one that borrows see may
#guard maySee (stateOf [g4]) (.person 4) (.part 5) && !maySee (stateOf [g4]) (.person 4) (.part 6)
#guard !maySee (stateOf [dWrite]) (.person 4) (.part 5)
-- a close ends no right: in the closed lane she still may see
#guard openOf (stateOf hClosed) == .closed && maySee (stateOf hClosed) (.person 4) (.part 5)
#guard !maySee (stateOf [g4, endOf 390 (me 4) (.part 5) [304]]) (.person 4) (.part 5)
#guard !maySee (stateOf [g1, g2]) (.agent 9) (.part 5)
#guard maySee (stateOf [g1, lend 308 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩]) (.agent 9)
  (.part 5)
-- and it falls with what it hangs on: once D's give is ended, the agent sees
-- no more
#guard !maySee (stateOf [g1, lend 308 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩,
  endOf 391 (me 4) (.part 5) [301]]) (.agent 9) (.part 5)

-- aWriteNeedsTheRightToWrite: 304 carries see alone, and backs no row; 372
-- carries write alone, and does; a right on part 5 backs no row on part 6
#guard verdicts .v3 b0 lane3 [g4, rowIn 520 (me 4) 5 304 1] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [dWrite, rowIn 520 (me 4) 5 372 1] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, rowIn 520 (me 4) 6 301 1] == [T, R .backed]

-- onlyAnOwnerSetsARuleALimitOrASetting: D holds every right on part 5 and sets
-- no limit, rule or setting there; A does
#guard verdicts .v3 b0 lane3
  [g1, control 340 (me 4) 301 5 .limit (.num 1),
   control 341 (me 4) 301 5 .rule (.rule (.valueAtMost 5)),
   control 342 (me 4) 301 5 .setting (.num 1)] == [T, R .backed, R .backed, R .backed]
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 5 .limit (.num 1), ruleAt5] == [T, T]

/-! ## F. Identity -/

-- everyActOnTheFixedPathIsSigned: where signatures are on, an "I am here", a
-- challenge and an owner act with no key are refused, and with their sender's
-- key they are taken; a key of another person does not sign for her
#guard verdicts .v3 b0 lane3s [here 712 1 101, challenge 713 1 101 2] == [R .backed, R .backed]
#guard verdicts .v3 b0 lane3s [hereA, challenge 713 1 101 2 {} (some 11)] == [T, T]
#guard verdicts .v3 b0 lane3s [here 712 1 101 {} 7 (some 12)] == [R .backed]
#guard verdicts .v3 b0 lane3s (passSigned (fun v => ownerAct 110 (me 1) 100 (os3 3) v)) ==
  [T, T, R .backed]
#guard verdicts .v3 b0 lane3s
  (passSigned (fun v => ownerAct 110 (me 1 7 (some 11)) 100 (os3 3) v)) == [T, T, T]
-- where they are off, nothing on the fixed path is signed
#guard verdicts .v3 b0 lane3 [here 712 1 101, challenge 713 1 101 2] == [T, T]
-- the act that makes a lane with signatures on is signed
#guard verdicts .v3 b0 {} [make 10 (me 1) 1 true] == [R .backed]
#guard verdicts .v3 b0 {} [make 10 (me 1 7 (some 11)) 1 true] == [T]

-- anActOnAPartOrThePolicyIsUnsigned: in a lane with signatures on, a row with
-- no key, with her key and with a key that is not hers gets one verdict; so
-- does the act that changes the base's policy by T
#guard [none, some 11, some 99].map (fun k =>
  judge .v3 b0 lane3s { aRow with sender := { aRow.sender with key := k } }) == [T, T, T]
#guard base3 (passBase (setRule 602 (me 1))) == [T, T, T]
#guard base3 (passBase (setRule 602 (me 1 7 (some 99)))) == [T, T, T]

/-- A base in which A holds two keys, 11 and 19. -/
def bTwoKeys : BaseRecord := [{ pol0 with keys := pol0.keys ++ [(1, 19)] }]

-- severalKeysAreOneVoice: either of her keys signs; a key that the base does
-- not hold for her does not
#guard verdicts .v3 bTwoKeys lane3s [here 712 1 101 {} 7 (some 11)] == [T]
#guard verdicts .v3 bTwoKeys lane3s [here 712 1 101 {} 7 (some 19)] == [T]
#guard verdicts .v3 b0 lane3s [here 712 1 101 {} 7 (some 19)] == [R .backed]

-- anOwnerCountsOnce: owner 1 twice is owner 1; and two voices of A do not
-- pass a close
#guard !(Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [1, 1]
#guard (Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [2, 1, 1]
#guard verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 1 101 (cl []) (some 100), cl [811, 812]] ==
  [T, T, R .backed]

-- aRevokedKeyStopsWorkingWithinTheDoorsLag: in the base B revokes her key at
-- point 1. Her "I am here" through a door that stamped point 1 is refused; a
-- door one point behind still lets it through.
#guard rec1.length == 2 && !(rec1.at 1).keys.contains (2, 12)
#guard verdicts .v3 rec1 lane2 [here 365 2 102 { base := 1 } 7 (some 12)] == [R .backed]
#guard verdicts .v3 rec1 lane2 [here 365 2 102 {} 7 (some 12)] == [T]

-- theBasesRecordIsItsLinesPolicy: the base's record has a point for each act,
-- and its newest point is the policy of its line. B's key is held at point 0
-- and no more from the point of the act that revokes it; a refused revoking
-- leaves it. The same for a sign-in way that is ended by T.
#guard (runBase .v3 aBase3 [dropKey, dropKey]).2.length == 3 &&
  (runBase .v3 aBase3 [dropKey]).2.at 1 == policyOf (runBase .v3 aBase3 [dropKey]).1.state
#guard (rec1.at 0).keys.contains (2, 12) && !(rec1.at 1).keys.contains (2, 12) &&
  (rec1.at 1).keys.contains (1, 11)
#guard base3 [revokeB [101]] == [R .backed] &&
  ((runBase .v3 aBase3 [revokeB [101]]).2.at 1).keys.contains (2, 12)
#guard ((runBase .v3 aBase3 (passBase endWay)).2.map (fun pol => pol.ways.contains 8)) ==
  [true, true, true, false]

-- everyKindSitsWhereTheTableSays: a limit on the fixed path, a give in the
-- policy, a hand on a part, a key on a part and a right to make lanes in
-- another's record are refused in the code's name; and a row with no cell
#guard verdicts .v3 b0 lane3
  [{ control 340 (me 1) 101 5 .limit (.num 1) with place := .fixed }] == [R .code]
#guard base3 [{ g1 with place := .policy }] == [R .code]
#guard base3 (passBase (fun v => { handTo 660 (.person 4) .globalRule v with place := .part 2 })) ==
  [T, T, R .code]
#guard base3 [{ addKey 650 4 44 with place := .part 1 }] == [R .code]
#guard base3 [{ giveMaker with place := .person 3 }] == [R .code]
#guard verdicts .v3 b0 lane3
  [{ aRow with starts := aRow.starts.map (fun st => { st with slot := none }) }] == [R .backed]
-- each where it sits
#guard base3 [addKey 650 4 44, giveMaker] == [T, T]

-- noRightReachesThePolicyOrAPersonsRecord: an ownership gives every right on
-- every part, and none on the policy, on a person's record or on the fixed
-- path; so an owner of the base alone sets no global rule and adds no key for
-- another
#guard rightOn (Item.ownership ⟨101, 1, 1⟩) .policy == none &&
  rightOn (Item.ownership ⟨101, 1, 1⟩) (.person 2) == none &&
  rightOn (Item.ownership ⟨101, 1, 1⟩) .fixed == none
#guard rightOn (Item.ownership ⟨101, 1, 1⟩) (.part 3) == some ⟨3, true, true, true⟩
#guard base3 [setRule 602 (me 1) [101]] == [R .backed]
#guard !maySee aBase3 (.person 1) .policy && maySee aBase3 (.person 1) (.part 3)

/-! ## G. Parts and reading -/

/-- Two rows in a cell of part 5, a third that replaces the second, and then A
gives D see on the part. -/
def hWhole : List Act := [r1, r2, r3 502, g4]

-- aPartIsServedWholeToThoseWhoMaySeeIt: D reads all that part 5 ever said, the
-- rows written before she could see and the row that was replaced among them.
-- With write and no see she reads none; once her see is ended, none.
#guard ((lineOf hWhole).seenBy 4).rows.map (·.id) == [501, 502, 503]
#guard ((lineOf [r1, r2, dWrite]).seenBy 4).rows == []
#guard ((lineOf (hWhole ++ [endOf 320 (me 4) (.part 5) [304]])).seenBy 4).rows == []

-- readersWithTheSameClearanceSeeTheSame: A and B own, and read the same; D
-- and person 5 both hold see on part 5, and read the same, whenever each was
-- given it; D and A do not
#guard ((lineOf [g1, aRow, g5]).seenBy 4).rows == ((lineOf [g1, aRow, g5]).seenBy 5).rows &&
  ((lineOf [g1, aRow, g5]).seenBy 5).rows.length == 1
#guard ((lineOf (hWhole ++ [aRow])).seenBy 1).rows == ((lineOf (hWhole ++ [aRow])).seenBy 2).rows
#guard ((lineOf (hWhole ++ [give 308 (me 1) 101 (.person 5) ⟨5, true, false, false⟩,
    rowIn 506 (me 1) 6 101 1])).seenBy 4).rows ==
  ((lineOf (hWhole ++ [give 308 (me 1) 101 (.person 5) ⟨5, true, false, false⟩,
    rowIn 506 (me 1) 6 101 1])).seenBy 5).rows
#guard ((lineOf (hWhole ++ [rowIn 506 (me 1) 6 101 1])).seenBy 4).rows !=
  ((lineOf (hWhole ++ [rowIn 506 (me 1) 6 101 1])).seenBy 1).rows

-- aReadOfAPastPointNeedsSeeNow: the lane had started 5 things and then two
-- rows. D, who was given see after them, reads that past point; once her see
-- is ended she reads nothing of it.
#guard lane3.started.length == 5
#guard ((lineOf hWhole).rowsAt 4 7).map (·.id) == [501, 502]
#guard ((lineOf (hWhole ++ [endOf 320 (me 4) (.part 5) [304]])).rowsAt 4 7) == []
#guard ((lineOf hWhole).rowsAt 4 (stateOf hWhole).started.length) == ((lineOf hWhole).seenBy 4).rows

-- aReadThroughLayersServesOnlyWhatSheMaySee: the row of a layer she may not
-- see changes nothing, whether the read stops at that layer or skips it
#guard [RowVal.hide, .inherit].all (fun u =>
  readThrough u [(true, .inherit), (false, .value 1), (true, .value 2)] ==
    readThrough u [(true, .inherit), (false, .hide), (true, .value 2)])
#guard readThrough .hide [(true, .inherit), (false, .value 1), (true, .value 2)] == .hide
#guard readThrough .inherit [(true, .inherit), (false, .value 1), (true, .value 2)] == .value 2
-- the row of a layer she may see does
#guard readThrough .hide [(true, .value 1), (true, .value 2)] !=
  readThrough .hide [(true, .hide), (true, .value 2)]

-- theLayersOfARead: the topmost row that is not `inherit` shows
#guard readLayers [.inherit, .value 3, .hide] == .value 3
#guard readLayers [.hide, .value 3] == .hide
#guard readLayers [] == .inherit && readLayers [.inherit, .inherit] == .inherit
#guard readLayers ([.inherit] ++ [.value 3, .hide]) ==
  (readLayers [.inherit]).over (readLayers [.value 3, .hide])
#guard ((RowVal.value 1).over .hide).over (.value 2) ==
  (RowVal.value 1).over (RowVal.hide.over (.value 2))

-- aRowHasThreeStates: over a value below, a value shows itself, `hide` shows
-- nothing, and `inherit` shows the value below
#guard (RowVal.over (.value 7) (.value 3)).shown == some 7
#guard (RowVal.over .hide (.value 3)).shown == none
#guard (RowVal.over .inherit (.value 3)).shown == some 3

-- replacesNamesARowOfItsCellAndNeedsSee: A names the latest row of the cell;
-- D, who may write and may not see, is refused whatever she names; a row of
-- another cell is not one to name
#guard verdicts .v3 b0 lane3 [r1, r3 501] == [T, T]
#guard verdicts .v3 b0 lane3 [dWrite, r1, row 505 (me 4) 5 372 3 (some 501)] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 [dWrite, row 505 (me 4) 5 372 3 (some 501)] == [T, R .live]
#guard verdicts .v3 b0 lane3 [r1, otherCell, r3 507] == [T, T, R .live]

-- aStaleWriteIsRefusedByDefault: with no rule of the part's own, a row that
-- names a row which is no longer the latest is refused; the part's own rule
-- takes the default's place
#guard verdicts .v3 b0 lane3 [r1, r2, r3 501] == [T, T, R .rule]
#guard verdicts .v3 b0 lane3 [r1, r2, r3 502] == [T, T, T]
#guard partVerdicts .never [r1, r2, r3 501] == [T, T, T]

-- aWriteThatNamesNoRowIsTaken: D writes on the right A gave her. Her second
-- and third rows into the same cell, naming none, are taken.
#guard verdicts .v3 b0 lane3 [g1, rowIn 520 (me 4) 5 301 1, rowIn 521 (me 4) 5 301 1,
  rowIn 522 (me 4) 5 301 1 7] == [T, T, T, T]
-- each thing it asks is needed: a right to write (304 carries see alone); a
-- lane that is not closed; room under the limit; no rule that objects; a live
-- sign-in way; and a sender that is no stored reaction
#guard verdicts .v3 b0 lane3 [g4, rowIn 520 (me 4) 5 304 1] == [T, R .backed]
#guard (verdicts .v3 b0 lane3 (hClosed ++ [rowIn 520 (me 4) 5 301 1])).getLast? ==
  some (R .close)
#guard verdicts .v3 b0 lane3 [g1, control 340 (me 1) 101 5 .limit (.num 0),
  rowIn 520 (me 4) 5 301 1] == [T, T, R .limit]
#guard verdicts .v3 b0 lane3 [g1, ruleAt5, rowIn 520 (me 4) 5 301 1 9] == [T, T, R .rule]
#guard verdicts .v3 b0 lane3 [g1, rowIn 520 (me 4 9) 5 301 1] == [T, R .backed]
#guard verdicts .v3 b0 lane3
  [lend 308 (me 1) 101 (.reaction 1) ⟨5, false, true, false⟩,
   rowIn 520 (reaction 1) 5 308 1] == [T, R .backed]

-- withoutReplacesBothWritesAreKept: two rows into one cell, neither naming a
-- row, are both taken and both live; a row that names one is then the only
-- live row. No meaning of "stale" objects to a row that names none.
#guard verdicts .v3 b0 lane3 [r1, r2] == [T, T]
#guard (liveRows ((stateOf [r1, r2]).started.filter (fun it => it.kind == .row))).map (·.id) ==
  [501, 502]
#guard (liveRows ((stateOf [r1, r2, r3 502]).started.filter (fun it => it.kind == .row))).map
  (·.id) == [503]
#guard [Stale.latest, .notReplaced, .allLive, .never].all (fun m =>
  !(Rule.stale m).objects true (firstStart r2)
    (some ((stateOf [r1]).started.filter (fun it => it.kind == .row))))

/-- A's row, with a `:based-on` that names nothing. -/
def basedOnNothing : Act := aRow.withBasedOn (fun _ => some 999)

/-- An erase of D's bytes by T that also writes a row. -/
def eraseAndWrite (basedOn : Option Id) (v : List Id) : Act :=
  { id := own (me 1) 420, sender := me 1, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 3) none basedOn), slot := some (1, 1),
                 src := some 101 }],
    ends := [401], standsOn := 101 :: v }

-- theCodeDoesNotCheckBasedOn: a row whose `:based-on` names nothing is taken
-- as the row without it, and the row keeps it
#guard firstStart basedOnNothing != firstStart aRow
#guard judge .v3 b0 lane3 basedOnNothing == T && judge .v3 b0 lane3 aRow == T
#guard (find (stateOf [basedOnNothing]).started 500).map (·.payload) ==
  some (.body (.row (.value 3) none (some 999)))
-- the act it leaves out: a voice agrees to an act's whole content, so an act
-- that takes T is not the act its voices were given for once its `:based-on`
-- differs
#guard verdicts .v3 b0 lane3
  [g1, up, voice 421 1 101 (eraseAndWrite none []) (some 100),
   voice 422 2 102 (eraseAndWrite none []) (some 100), eraseAndWrite none [421, 422]] ==
  [T, T, T, T, T]
#guard verdicts .v3 b0 lane3
  [g1, up, voice 421 1 101 (eraseAndWrite none []) (some 100),
   voice 422 2 102 (eraseAndWrite none []) (some 100), eraseAndWrite (some 9) [421, 422]] ==
  [T, T, T, T, R .backed]

-- aReceiptIsReadByItsSenderAndTheOwners: D reads the receipt of her refused
-- row; an owner reads it; person 5 does not
#guard ((lineOf [dRow]).seenBy 4).receipts.map (·.verdict) == [R .backed]
#guard ((lineOf [dRow]).seenBy 1).receipts.length == 1
#guard ((lineOf [dRow]).seenBy 5).receipts == []

-- herReceiptCarriesThePointSheWasJudgedAt: D's row is stamped 0 and judged at
-- point 1; her receipt says 1
#guard ((run .v3 b5 lane3 (hSeen₂ ++ [blindRow])).seenBy 4).receipts.map
  (fun j => (j.verdict, j.point.base)) == [(R .limit, 1)]
#guard ((run .v3 b5 lane3 (hSeen₁ ++ [blindRow])).seenBy 4).receipts.map
  (fun j => (j.verdict, j.point.base)) == [(T, 0)]

-- whatJudgesAWriterIsHersToLearn: of part 5 D learns the limit and the rule
-- that looks only at the act, which are what the refusers are given for her;
-- not the rule that reads the part
#guard (run .v3 b5 lane3 hLearn).hersToLearn .v3 (.part 5) == (some 9, [.valueAtMost 5])
#guard (run .v3 b5 lane3 hLearn).hersToLearn .v3 blindRow.place ==
  ((viewOf .v3 (run .v3 b5 lane3 hLearn).state blindRow).limit,
   (viewOf .v3 (run .v3 b5 lane3 hLearn).state blindRow).rules.filter Rule.actOnly)
#guard (viewOf .v3 (run .v3 b5 lane3 hLearn).state blindRow).rules.length == 3

/-! ## H. Reactions -/

/-- The table of the third pass with no check of a cause. -/
def noCauses : Table := { Table.v3 with causes := false }

-- aPersonIsNeverHeldBack: A's row sat in part 5; her next row goes into part
-- 6, and agent 9's row into part 5: each gets the answer it would get with no
-- check of a cause. A stored reaction's act with no cause does not.
#guard (lineOf [aRow]).answer .v3 b0 (rowIn 506 (me 1) 6 101 1) == .judged T
#guard (lineOf [aRow]).answer noCauses b0 (rowIn 506 (me 1) 6 101 1) == .judged T
#guard (lineOf [g1, g2]).answer .v3 b0 (rowIn 502 (agent 9) 5 302 2) == .judged T
#guard (lineOf [g1, g2]).answer noCauses b0 (rowIn 502 (agent 9) 5 302 2) == .judged T
#guard (lineOf hReact).answer .v3 b0 { fired with id := own (reaction 7) 9, cause := none } ==
  .judged (R .backed)

/-- A limit of 2 on part 5. -/
def limit2 : Act := control 340 (me 1) 101 5 .limit (.num 2)

/-- A gives D write on part 5. -/
def giveW : Act := give 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩

/-- A lends D write on part 5. -/
def lendW : Act := lend 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩

/-- D's rows into four cells of part 5, standing on 320. -/
def dFour : List Act := [1, 2, 3, 4].map (fun c => rowIn (500 + c) (me 4) 5 320 c)

-- oneCountAppliesToEveryParty: D writes on a right that A gave her. Her third
-- row is refused, and the count held against her is what her acts started.
#guard verdicts .v3 b0 lane3 ([limit2, giveW] ++ dFour) == [T, T, T, T, R .limit, R .limit]
#guard (run .v3 b0 lane3 ([limit2, giveW] ++ dFour)).countedTo (.person 4) (.part 5) == 2
-- an agent that borrows from D is held against D's count: D's lend and the
-- agent's first row fill it
#guard verdicts .v3 b0 lane3
  [limit2, g1, g2, rowIn 502 (agent 9) 5 302 2, rowIn 503 (agent 9) 5 302 3] ==
  [T, T, T, T, R .limit]
-- **the break**: D writes on a right that A lent her. All four rows are taken:
-- the record counts them to D, the judge counts them to A, and holds D against
-- her own count, which stays at 0. A's own row is then refused.
#guard verdicts .v3 b0 lane3 ([limit2, lendW] ++ dFour ++ [rowIn 600 (me 1) 5 101 9]) ==
  [T, T, T, T, T, T, R .limit]
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).countedTo (.person 4) (.part 5) == 4
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).record.map (·.root) ==
  [.person 1, .person 1, .person 4, .person 4, .person 4, .person 4]
-- **the break**, again: an agent that stands on rights from two lenders is
-- held against the first and counted to the second
#guard verdicts .v3 b0 lane3
  ([limit2, lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩,
    lend 321 (me 2) 102 (.agent 9) ⟨5, false, true, false⟩] ++
   [1, 2, 3, 4].map (fun c =>
     { rowIn (500 + c) (agent 9) 5 321 c with standsOn := [320, 321] })) ==
  [T, T, T, T, T, T, T]

-- aChainOfLendsHasAMaximum: with the ceiling at 1, and with the number in the
-- base's policy at 1, the second lend in a chain is refused
#guard verdicts .v3 b0 lane3 [g1, g2, g3] == [T, T, T]
#guard verdicts (v3WithMaxChain 1) b0 lane3 [g1, g2, g3] == [T, T, R .backed]
#guard verdicts .v3 [{ pol0 with maxLends := some 1 }] lane3 [g1, g2, g3] == [T, T, R .backed]
#guard chainLength (stateOf [g1, g2]).started 302 == 1 &&
  chainLength (stateOf [g1, g2]).started 301 == 0
-- a release is a lend
#guard verdicts (v3WithMaxChain 1) b0 lane3 [g1, g2, release 332 (me 4) 301 7 5] == [T, T, T]
#guard verdicts (v3WithMaxChain 0) b0 lane3 [g1, release 332 (me 4) 301 7 5] == [T, R .backed]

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

-- aHoldIsMadeOnlyByUploading: a hold with no row, and a hold on a row that
-- carries no digest, are refused; the writer of bytes that an agent uploads is
-- the person at the root of its lend
#guard verdicts .v3 b0 lane3 [g1, up] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, { up with starts := up.starts.drop 1 }] == [T, R .backed]
#guard verdicts .v3 b0 lane3
  [g1, { up with starts := (rowIn 400 (me 4) 5 301 1).starts ++ up.starts.drop 1 }] ==
  [T, R .backed]
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.person 4)] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.agent 9)] == [T, T, R .backed]

-- bytesAreKeptOnlyForATakenUpload: a taken upload keeps its bytes; a refused
-- one keeps none; a row that only names a digest keeps none
#guard (world [1, 2, 3] [g1, up]).bytes == [(401, [1, 2, 3])]
#guard (world [1, 2, 3] [up]).bytes == []
#guard (world [1, 2, 3] [g1, { up with starts := up.starts.take 1 }]).line.verdicts == [T, T]
#guard (world [1, 2, 3] [g1, { up with starts := up.starts.take 1 }]).bytes == []

-- erasingOneHoldRemovesNoOther: D erases the first of her two holds
#guard (world [7] [g1, up, up2]).bytes == [(401, [7]), (404, [7])]
#guard (world [7] [g1, up, up2, endOf 402 (me 4) (.part 5) [401]]).bytes == [(404, [7])]

-- bytesAndAVaultEntryAreErasedByTheirPersonOrByT: D erases her own bytes; one
-- owner alone does not; A and B by T do. D erases her own vault entry; one
-- owner of the base alone does not; A and B by T do.
#guard verdicts .v3 b0 lane3 [g1, up, endOf 402 (me 4) (.part 5) [401]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, up, endOf 420 (me 1) (.part 5) [401] [101]] == [T, T, R .backed]
#guard (verdicts .v3 b0 lane3 (hErase true)).getLast? == some T
#guard base3 [endOf 654 (me 4) (.person 4) [97]] == [T]
#guard base3 [endOf 654 (me 1) (.person 4) [97] [101]] == [R .backed]
#guard base3 (passBase (fun v => endOf 654 (me 1) (.person 4) [97] v)) == [T, T, T]

/-! ## J. Limits -/

-- anActOverTheCeilingIsRefused: one start and 15 ids stood on are 16, the
-- ceiling; with 16 stood on the act is refused in the code's name
#guard verdicts .v3 b0 lane3 [{ aRow with standsOn := List.replicate 15 101 }] == [T]
#guard verdicts .v3 b0 lane3 [{ aRow with standsOn := List.replicate 16 101 }] == [R .code]

-- aSettingAboveTheCapIsKept: a limit of 9 under a cap of 1, and under a cap
-- of 0, is taken and kept; the cap is what holds
#guard verdicts .v3 bCap lane3 [bigLimit] == [T]
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3 [bigLimit] == [T]
#guard (viewOf .v3 (run .v3 bCap lane3 [bigLimit]).state g1).limit == some 9
#guard verdicts .v3 bCap lane3 [bigLimit, g1, g4] == [T, T, R .limit]

-- theCodeHoldsNoLifetimeTotal: with no limit and no cap, twenty rows of one
-- person into one part are all taken; with a limit of 2 the third is refused
#guard (verdicts .v3 b0 lane3 ((List.range 20).map (fun c => rowIn (500 + c) (me 1) 5 101 c))).all
  (· == T)
#guard verdicts .v3 b0 lane3 (limit2 :: (List.range 3).map (fun c =>
  rowIn (500 + c) (me 1) 5 101 c)) == [T, T, T, R .limit]
-- the limit is the one that was set last in the act's own place: a limit of 0
-- on part 6 refuses nothing in part 5, and a second limit on part 5 takes the
-- place of the first
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 6 .limit (.num 0), aRow] == [T, T]
#guard (stateOf [limit2]).limitOf (.part 5) == some 2 &&
  (stateOf [limit2]).limitOf (.part 6) == none

/-! ## The dual game and silence -/

/-- Weights 3, 1, 1 with T = 4: owner 1 is in every winning set. -/
def F311 : Family := Family.weighted [(1, 3), (2, 1), (3, 1)] 4

-- whoCanBlock: a set blocks exactly when it meets every winning set, for the
-- lane of three and for weights 3, 1, 1
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun B =>
  F.blockers.wins B ==
    (subsets F.owners).all (fun S => !F.wins S || S.any B.contains)))
#guard F311.blockers.wins [1] && F311.blockers.wins [2, 3] && !F311.blockers.wins [2]
#guard !F3.blockers.wins [1] && F3.blockers.wins [1, 2]

-- theBlockersOfWeightsAreANumber: T* = w(O) − T + 1
#guard blockersT [(1, 3), (2, 1), (3, 1)] 4 == 2 && blockersT [(1, 1), (2, 1), (3, 1)] 2 == 2
#guard (subsets [1, 2, 3]).all (fun B =>
  F311.blockers.wins B == decide (blockersT [(1, 3), (2, 1), (3, 1)] 4 ≤
    weightOf [(1, 3), (2, 1), (3, 1)] B))
-- where the owners cannot reach T, the number says less than the family: the
-- empty set blocks
#guard (Family.weighted [(1, 1), (2, 1)] 5).blockers.wins [] &&
  !decide (blockersT [(1, 1), (2, 1)] 5 ≤ weightOf [(1, 1), (2, 1)] [])

-- theBlockersOfTheBlockersAreTheWinners
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun S =>
  F.blockers.blockers.wins S == F.wins S))
#guard (subsets [1, 2, 3]).any (fun S => F3.blockers.wins S != F3.wins S) == false
#guard (subsets [1, 2, 3]).any (fun S => F311.blockers.wins S != F311.wins S)

-- vetoesAreKeptByARemoval: owner 1 blocks alone, and still does after owner 3
-- is removed; once owner 1 herself is removed, she blocks nothing
#guard (F311.silence [3]).blockers.wins [1]
#guard (subsets [1, 2, 3]).all (fun B =>
  !(F311.blockers.wins B && B.any (fun o => o != 3)) || (F311.silence [3]).blockers.wins B)
#guard !(F311.silence [1]).blockers.wins [1]

/-- Weights 2, 2, 2, 1 with T = 6. -/
def F2221 : Family := Family.weighted [(1, 2), (2, 2), (3, 2), (4, 1)] 6

-- removingTwoSetsIsRemovingTheirUnion: in either order, and at once
#guard (subsets [1, 2, 3, 4]).all (fun S =>
  ((F2221.silence [3]).silence [4]).wins S == (F2221.silence [3, 4]).wins S &&
  ((F2221.silence [4]).silence [3]).wins S == (F2221.silence [3, 4]).wins S)
#guard ((F2221.silence [3]).silence [4]).owners == (F2221.silence [3, 4]).owners
-- removing owner 3 alone is not removing 3 and 4
#guard (subsets [1, 2, 3, 4]).any (fun S =>
  (F2221.silence [3]).wins S != (F2221.silence [3, 4]).wins S)

/-! ## Non-escalation -/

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
    (os.family.wins (votersOf a l.state.started) || silent l.state.started now a os)

-- nonEscalation, the first part: the first states begin well
#guard lane3.wellBegun && lane3t.wellBegun && aBase3.wellBegun && ({} : State).wellBegun
#guard !(stateOf [v201]).wellBegun
-- a close, a removal by silence and a change to the base's policy are taken,
-- each on voices that their owners sent
#guard (lineOf (hClosed.take 5)).answer .v3 b0 (cl [351, 352]) == .judged T &&
  backed (lineOf (hClosed.take 5)) {} (cl [351, 352])
#guard backed (run .v3 b0 lane3t ((hCapture 10).take 3)) { time := 10 } (removeBC [363] 10)
#guard backed (runBase .v3 aBase3 ((passBase (setRule 602 (me 1))).take 2)).1 {}
  (setRule 602 (me 1) [681, 682])
-- A alone gets none of them taken: not with her own voice twice, not with a
-- voice in B's name, not through an agent she lends to
#guard !backed (lineOf [voice 351 1 101 (cl []) (some 100)]) {} (cl [351])
#guard verdicts .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100),
   { voice 352 1 101 (cl []) (some 100) with
     starts := (voice 352 2 101 (cl []) (some 100)).starts },
   lend 320 (me 1) 101 (.agent 9) ⟨5, true, true, true⟩,
   { voice 353 1 101 (cl []) (some 100) with
     id := own (agent 9) 353, sender := agent 9, standsOn := [320] },
   { cl [351] with id := own (agent 9) 355, sender := agent 9 }] ==
  [T, R .backed, T, R .backed, R .backed]
-- nor with B's voice for another act, nor by a removal before B's and C's
-- time has run out
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), v202, cl [351, 202]] ==
  [T, T, R .backed]
#guard !backed (lineOf [voice 351 1 101 (cl []) (some 100), v202]) {} (cl [351, 202])
#guard verdicts .v3 b0 lane3t (hCapture 9) == [T, T, T, R .backed]
#guard !backed (run .v3 b0 lane3t ((hCapture 9).take 3)) { time := 9 } (removeBC [363] 9)
-- the second part: nobody adds a key for another person
#guard base3 [addKey 650 4 44] == [T]
#guard base3 [{ addKey 650 4 44 with sender := me 1, id := own (me 1) 650 }] == [R .backed]
#guard base3 [revokeB [101]] == [R .backed]
-- the third part: A challenges B at time 0. Whatever A, C and D do after it,
-- an owner act of A and C among it, B's time has still run out at time 10;
-- only B's own "I am here" stops it.
#guard bIsOut [challenge 361 1 101 2] 10
#guard bIsOut
  ([challenge 361 1 101 2, here 366 3 103, challenge 369 3 103 2 { time := 5 }, g1,
    rowIn 520 (me 4) 5 301 1,
    voice 811 1 101 (ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [])
      (some 100),
    voice 812 3 103 (ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [])
      (some 100),
    ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [811, 812]]) 10
#guard !bIsOut [challenge 361 1 101 2, here 365 2 102] 10

/-! ## Non-interference -/

/-- A gives D write on part 5 and no see, and sets a limit of 3 there. -/
def hDark : List Act := [dWrite, control 340 (me 1) 101 5 .limit (.num 3)]

/-- The same, and then A and B write into part 5, and C uploads bytes there:
writes that D may not see. -/
def hDark₂ : List Act :=
  hDark ++ [aRow, rowIn 502 (me 2) 5 102 2, upload 400 401 (me 3) 5 103]

/-- D's row into part 5, on her write. -/
def dBlind (c : Nat) : Act := rowIn (520 + c) (me 4) 5 372 c

-- nonInterference: the two histories differ only in what others wrote into a
-- part that D may not see
#guard lane3.wellMade
#guard (lineOf hDark₂).verdicts == [T, T, T, T, T]
#guard Line.alikeFor 4 (lineOf hDark) (lineOf hDark₂)
#guard (stateOf hDark₂).started.length == (stateOf hDark).started.length + 4
-- she reads the same
#guard (lineOf hDark).seenBy 4 == (lineOf hDark₂).seenBy 4
#guard (lineOf hDark).rightsSeenBy (.person 4) == (lineOf hDark₂).rightsSeenBy (.person 4)
#guard (lineOf hDark).hersToLearn .v3 (.part 5) == (lineOf hDark₂).hersToLearn .v3 (.part 5)
-- and her own acts get the same answers: three rows are taken and the fourth
-- is refused by the limit, which counts her rows and not theirs
#guard (stateOf hDark).namesNothingHidden 4 (dBlind 1) &&
  (stateOf hDark₂).namesNothingHidden 4 (dBlind 1)
#guard [hDark, hDark₂].map (fun h =>
  (verdicts .v3 b0 lane3 (h ++ [dBlind 1, dBlind 2, dBlind 3, dBlind 4])).drop h.length) ==
  [[T, T, T, R .limit], [T, T, T, R .limit]]
-- a rule that reads the part refuses her in both, whatever the part holds
#guard [hDark, hDark₂].map (fun h =>
  (verdicts .v3 b0 lane3
    ([control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))] ++ h ++ [dBlind 1])).getLast?) ==
  [some (R .rule), some (R .rule)]
-- after her own rows the two lines are still alike
#guard Line.alikeFor 4 (lineOf (hDark ++ [dBlind 1, dBlind 2]))
  (lineOf (hDark₂ ++ [dBlind 1, dBlind 2]))

/-- The same as `hDark`, and then a row of A's that came through a door which
stamped base point 1. -/
def hDark₃ : List Act := hDark ++ [rowIn 500 (me 1) 5 101 1 3 { base := 1 }]

/-- A base that holds sign-in way 8 at point 0 and no more from point 1. -/
def bWay : BaseRecord := [pol0, { pol0 with ways := [7] }]

/-- D's row into part 5, through way 8 and a door that stamped point 0. -/
def dBlind8 : Act := rowIn 521 (me 4 8) 5 372 1

/-- A gives D write on part 6 as well. -/
def dWrite6 : Act := give 373 (me 1) 101 (.person 4) ⟨6, false, true, false⟩

-- the one thing let through: the part's clock. The two histories are alike for
-- D. A's row, which she may not see, moved the part to point 1. Her own row is
-- then judged at two points, and gets two answers.
#guard Line.alikeFor 4 (run .v3 bWay lane3 hDark) (run .v3 bWay lane3 hDark₃)
#guard judgingPoint .v3 (run .v3 bWay lane3 hDark).state dBlind8 == {} &&
  judgingPoint .v3 (run .v3 bWay lane3 hDark₃).state dBlind8 == { base := 1 }
#guard answerAfter .v3 bWay lane3 hDark dBlind8 == .judged T
#guard answerAfter .v3 bWay lane3 hDark₃ dBlind8 == .judged (R .backed)
-- stamped with point 1 she is judged at one point, and gets one answer
#guard [hDark, hDark₃].map (fun h =>
  answerAfter .v3 bWay lane3 h { dBlind8 with stamp := { base := 1 } }) ==
  [.judged (R .backed), .judged (R .backed)]
-- the clock of one part is not let through to another: after A's row moved
-- part 5 to point 1, D's row into part 6 is judged at point 0 in both
-- histories, and gets one answer
#guard Line.alikeFor 4 (run .v3 bWay lane3 (hDark ++ [dWrite6]))
  (run .v3 bWay lane3 (hDark₃ ++ [dWrite6]))
#guard [hDark ++ [dWrite6], hDark₃ ++ [dWrite6]].map (fun h =>
  answerAfter .v3 bWay lane3 h (rowIn 532 (me 4 8) 6 373 1)) == [.judged T, .judged T]

-- two histories that differ in what she may see, or in what judges her, are
-- not alike: a row in a part she sees; a limit; a row of her own
#guard !Line.alikeFor 4 (lineOf [g1]) (lineOf [g1, aRow])
#guard !Line.alikeFor 4 (lineOf [dWrite]) (lineOf hDark)
#guard !Line.alikeFor 4 (lineOf hDark) (lineOf (hDark ++ [dBlind 1]))
-- an owner sees every part: nothing is hidden from A
#guard !Line.alikeFor 1 (lineOf hDark) (lineOf hDark₂)

-- Not a statement: what the hypotheses on her act leave out. The ids of items
-- are plain numbers. D names the id of A's row, in a part she may not see, as
-- something she stands on, while she writes on part 6: taken where the row is
-- there, refused where it is not.
/-- D's row into part 6, which also stands on the id 500. -/
def probe : Act := { rowIn 530 (me 4) 6 373 1 with standsOn := [373, 500] }
#guard !(stateOf (hDark ++ [aRow, dWrite6])).namesNothingHidden 4 probe
#guard Line.alikeFor 4 (lineOf (hDark ++ [dWrite6])) (lineOf (hDark ++ [aRow, dWrite6]))
#guard verdicts .v3 b0 lane3 (hDark ++ [dWrite6, probe]) == [T, T, T, R .live]
#guard verdicts .v3 b0 lane3 (hDark ++ [aRow, dWrite6, probe]) == [T, T, T, T, T]
-- Not a statement: a person's act that carries a cause is refused in two
-- names: Backed's where the cause is true to the record, the code's where it
-- is not. So it tells her whether the act she names was taken, and where.
/-- D's row into part 6, carrying a cause that names A's row. -/
def probeCause : Act :=
  { rowIn 531 (me 4) 6 373 1 with
    id := .caused (.person 4) aRow.id, cause := some ⟨aRow.id, some (.part 5), 1⟩ }
#guard verdicts .v3 b0 lane3 (hDark ++ [dWrite6, probeCause]) == [T, T, T, R .code]
#guard (verdicts .v3 b0 lane3 (hDark₂ ++ [dWrite6, probeCause])).getLast? == some (R .backed)

end Machine.LawsPairs
