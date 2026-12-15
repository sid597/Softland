import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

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
#guard verdicts .v3 b0 lane3 [dWrite, r1, row 505 (me 4) 5 372 3 (some 501)] == [T, T, R .live]  -- edition 3: laws 39, 59, was R .backed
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
  [T, T, T, T, R .live]  -- run 4, last round: law 59, a voice it does not count is answered as not there; was R .backed

-- aReceiptIsReadByItsSenderAndTheOwners: D reads the receipt of her refused
-- row; an owner reads it; person 5 does not
#guard ((lineOf [dRow]).seenBy 4).receipts.map (·.verdict) == [R .live]  -- edition 3: law 59, was R .backed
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

/-! ### Run 3, stage 2: the guards of the mended statements -/

-- aPartIsServedWholeToThoseWhoMaySeeIt, second half: a later act, taken or
-- refused, takes no row from D while she may see part 5
#guard [501, 502, 503].all (fun i =>
  (((lineOf (hWhole ++ [aRow])).seenBy 4).rows.map (·.id)).contains i)
#guard ((lineOf (hWhole ++ [dRow])).seenBy 4).rows.map (·.id) == [501, 502, 503]

-- aReadOfAPastPointNeedsSeeNow: the point after the first two acts of
-- `hWhole` is a beginning of the line now; D, given see after it, reads its two
-- rows; once her see is ended she reads none of it
#guard (stateOf (hWhole.take 2)).started.isPrefixOf (stateOf hWhole).started
#guard ((lineOf hWhole).rowsAt 4 (stateOf (hWhole.take 2)).started.length).map (·.id) ==
  [501, 502]
#guard (lineOf hWhole).rowsAt 4 (stateOf (hWhole.take 2)).started.length ==
  (stateOf (hWhole.take 2)).started.filter (fun it =>
    it.kind == .row && maySee (stateOf hWhole) (.person 4) it.place)
#guard (lineOf (hWhole ++ [endOf 320 (me 4) (.part 5) [304]])).rowsAt 4
  (stateOf (hWhole.take 2)).started.length == []

-- aReadThroughLayersServesOnlyWhatSheMaySee, second half: skipping, the read
-- is that of the layers she may see; stopping, it is not (the open choice)
#guard readThrough .inherit [(true, .inherit), (false, .value 1), (true, .value 2)] ==
  readLayers [.inherit, .value 2]
#guard readThrough .hide [(true, .inherit), (false, .value 1), (true, .value 2)] !=
  readLayers [.inherit, .value 2]

-- aVerdictNeverReadsThroughLayers: a row at part 6 is given no row of part 5;
-- a row at part 5 is given part 5's rows
#guard (viewOf .v3 (stateOf [r1]) (row 530 (me 1) 6 101 1) []).rows == some []
#guard ((viewOf .v3 (stateOf [r1]) aRow []).rows.map (·.map (·.id))) == some [501]

/-- A's row with no value slot. -/
def noValueRow : Act := { aRow with starts := [{ firstStart aRow with payload := .body .none }] }
/-- A's row that says `hide`. -/
def hideRow : Act := { aRow with starts := [{ firstStart aRow with payload := .body (.row .hide) }] }

-- aRowHasThreeStates, first half: a row that says `hide` is taken and kept
-- with it; a row with no value slot is not taken
#guard judge .v3 b0 lane3 hideRow == T
#guard (find (stateOf [hideRow]).started 500).map (·.payload) == some (.body (.row .hide))
#guard judge .v3 b0 lane3 noValueRow != T

-- aStaleWriteIsRefusedByDefault, second half: the part's own rule takes the
-- default's place, so A's row naming a row that is not the latest is taken;
-- D, who may write and not see, is still refused
#guard partVerdicts .never [r1, r2, r3 501] == [T, T, T]
#guard partVerdicts .notReplaced [r1, r2, r3 501] == [T, T, T]
#guard verdicts .v3 b0 lane3 [r1, r2, r3 501] == [T, T, R .rule]
#guard partVerdicts .never [dWrite, r1, row 505 (me 4) 5 372 3 (some 501)] == [T, T, R .live]  -- edition 3: laws 39, 59, was R .backed

-- withoutReplacesBothWritesAreKept, last part: the conflict of r1 and r2 is
-- raised to D when she may see part 5, and not when she may not
#guard (liveRows (((lineOf [g4, r1, r2]).seenBy 4).rows.filter (fun it =>
  it.place == .part 5 && it.slot == some (1, 1)))).map (·.id) == [501, 502]
#guard liveRows (((lineOf [r1, r2]).seenBy 4).rows.filter (fun it =>
  it.place == .part 5 && it.slot == some (1, 1))) == []

/-- A base that says agent 9 is person 4's (law 60). -/
def bAg : BaseRecord := [{ pol0 with agents := [(9, 4)] }]

-- aReceiptIsReadByItsSenderAndTheOwners and herReceiptCarriesThePointSheWasJudgedAt,
-- for an agent: the refusal of agent 9's row goes to person 4, whose agent it
-- is, with its point, and to the owners; not to person 5
#guard ((run .v3 bAg lane3 [agentRefused]).seenBy 4).receipts.map (·.point) ==
  [judgingPoint .v3 lane3 agentRefused]
#guard ((run .v3 bAg lane3 [agentRefused]).seenBy 1).receipts.length == 1
#guard ((run .v3 bAg lane3 [agentRefused]).seenBy 5).receipts == []

-- whatJudgesAWriterIsHersToLearn, second half: a row more changes nothing she
-- learns; a limit more does
#guard (stateOf [aRow]).started.filter (fun it => it.kind != .row) ==
  lane3.started.filter (fun it => it.kind != .row)
#guard (run .v3 b5 lane3 (hLearn ++ [aRow])).hersToLearn .v3 (.part 5) ==
  (run .v3 b5 lane3 hLearn).hersToLearn .v3 (.part 5)
#guard (run .v3 b5 lane3 hSeen₁).hersToLearn .v3 (.part 5) !=
  (run .v3 b5 lane3 hLearn).hersToLearn .v3 (.part 5)

-- anActHasOnePlace: a row taken at part 5 moves part 5's clock and not part 6's
#guard reachedOf (lane3.take aRow { base := 3 } .system) (.part 6) == reachedOf lane3 (.part 6)
#guard reachedOf (lane3.take aRow { base := 3 } .system) (.part 5) != reachedOf lane3 (.part 5)

-- the hypotheses together: the state before r3 holds them (see, a latest
-- stale rule of the part's own, a named row of the same cell, a new id); and
-- the base says whose agent 9 is at the point its act is judged at
#guard (let s := stateOf [staleRule .never, r1, r2]
  maySee s (.person 1) (.part 5) &&
  s.started.any (fun ru => ru.kind == .rule && ru.place == .part 5 && isLatest s.started ru &&
    ru.payload == .body (.rule (.stale .never))) &&
  (find s.started 501).any (fun y => y.kind == .row && y.place == .part 5 &&
    y.slot == some (1, 1)) &&
  s.started.all (fun x => x.id != 503))
#guard (bAg.at (judgingPoint .v3 lane3 agentRefused).base).agents.find? (·.1 == 9) ==
  some (9, 4)

/-! ### After the break -/

/-- D's row 520 on 301, and her row 521, which an exact-act right covers. -/
def brkD : Act := rowIn 520 (me 4) 5 301 1
def brkD0 : Act := rowIn 521 (me 4) 5 301 1
/-- A gives D a right that covers the one act `brkD0`. -/
def brkExact : Act :=
  give 301 (me 1) 101 (.person 4) ⟨.exact 5 (contentOf brkD0).digest, true, true, false⟩
/-- A narrowing of 301 to see alone, put into the state after `g1`. -/
def brkNarrowing : Item :=
  { id := 900, kind := .narrowing, holder := .person 1,
    payload := .body (.right ⟨5, true, false, false⟩), src := some 301, place := .part 5 }
def brkN : State := { stateOf [g1] with started := (stateOf [g1]).started ++ [brkNarrowing] }
def brk301 : Item := ((stateOf [g1]).started.find? (·.id == 301)).getD brkNarrowing

-- aWriteThatNamesNoRowIsTaken and aStaleWriteIsRefusedByDefault: the right as it
-- stands now is asked. Narrowed to see alone, 301 gives no write now, and D's
-- row is refused; unnarrowed it is taken. An exact-act right does not reach
-- her other row, and that row is refused.
#guard (rightNow (stateOf [g1]).started brk301 (.part 5)).map (·.write) == some true
#guard judge .v3 b0 (stateOf [g1]) brkD == T
#guard (rightNow brkN.started brk301 (.part 5)).map (·.write) == some false
#guard judge .v3 b0 brkN brkD == R .backed
#guard verdicts .v3 b0 lane3 [brkExact, brkD0] == [T, T]
#guard verdicts .v3 b0 lane3 [brkExact, brkD] == [T, R .backed]

/-- `Laws.givesExactRight`, said again here (this file does not import the laws). -/
def givesExactRight (it : Item) : Bool :=
  match it.payload with
  | .body (.right ⟨.exact _ _, _, _, _⟩) => true
  | _ => false

-- theCodeDoesNotCheckBasedOn: an act on an exact-act right is left out, as one
-- on a voice is; on a part-wide right the verdict ignores `:based-on`
#guard (find (stateOf [brkExact]).started 301).any givesExactRight
#guard !(find (stateOf [g1]).started 301).any givesExactRight
#guard judge .v3 b0 (stateOf [g1]) (brkD.withBasedOn (fun _ => some 999)) ==
  judge .v3 b0 (stateOf [g1]) brkD

-- aVerdictNeverReadsThroughLayers: a row of A's in part 6, which D may not see,
-- changes nothing of the verdict on D's row; under the id D's row starts, it
-- does (the proviso)
#guard judge .v3 b0 (stateOf [g1, row 530 (me 1) 6 101 3]) brkD == judge .v3 b0 (stateOf [g1]) brkD
#guard judge .v3 b0 (stateOf [g1, row 520 (me 1) 6 101 3]) brkD == R .live

/-! ### After the prover -/

/-- A base that says agent 9 is D's (law 60). -/
def prvBase : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
/-- D gives C a right, C lends it to agent 9; part 5's limit is 3; D and the
agent each write a row. -/
def prvH : List Act := [g1, control 340 (me 1) 101 5 .limit (.num 3),
  give 317 (me 4) 301 (.person 3) ⟨5, true, true, true⟩,
  lend 318 (me 3) 317 (.agent 9) ⟨5, true, true, false⟩,
  rowIn 520 (me 4) 5 301 1, rowIn 521 (agent 9) 5 318 2]
def prvNext : Act := rowIn 522 (agent 9) 5 318 3

-- aWriteThatNamesNoRowIsTaken, aStaleWriteIsRefusedByDefault: the limit is held
-- against the count with the base's agents. Where the base says agent 9 is
-- D's, its next row is counted to D (3) and refused; the count with no agents
-- (1) would leave room. Where the base says nothing, it is taken.
#guard verdicts .v3 prvBase lane3 (prvH ++ [prvNext]) == [T, T, T, T, T, T, R .limit]
#guard (let s := (run .v3 prvBase lane3 prvH).state
  countFor .v3 s prvNext (policyFor prvBase s prvNext).agents == 3 &&
  countFor .v3 s prvNext == 0)  -- edition 3: laws 43, 60 (C12): with no record, agent 9's own count, was 1
#guard (verdicts .v3 b0 lane3 (prvH ++ [prvNext])).getLast? == some T

-- aVerdictNeverReadsThroughLayers, its proviso: a reached state holds it; a
-- lend that hangs on itself does not
def prvCycle : Item :=
  { id := 77, kind := .lent, holder := .person 4, payload := .body (.right ⟨5, true, false, false⟩),
    src := some 77, hangs := true, place := .part 5 }
#guard hangsOnEarlier (stateOf [g1, r1]).started [] && decide ((stateOf [g1, r1]).started.map (·.id)).Nodup
#guard !hangsOnEarlier (lane3.started ++ [prvCycle]) []

/-! ### After neon -/

-- aStaleWriteIsRefusedByDefault, second half: the right she stands on carries
-- the see. Write on 301 and see on 302 apart: her replacing row on 301 is
-- refused although she may see the part; on a right with both it is taken.
#guard partVerdicts .never [give 301 (me 1) 101 (.person 4) ⟨5, false, true, false⟩,
  give 302 (me 1) 101 (.person 4) ⟨5, true, false, false⟩, r1,
  row 505 (me 4) 5 301 3 (some 501)] == [T, T, T, R .live]  -- edition 3: laws 39, 59 (C5), was R .backed
#guard maySee (stateOf [staleRule .never, give 301 (me 1) 101 (.person 4) ⟨5, false, true, false⟩,
  give 302 (me 1) 101 (.person 4) ⟨5, true, false, false⟩, r1]) (.person 4) (.part 5)
#guard partVerdicts .never [g1, r1, row 505 (me 4) 5 301 3 (some 501)] == [T, T, T]

end Machine.LawsPairs
