import Machine.LawsDefs
import Machine.Laws.G_PartsReading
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
def basedOnNothing : Act := aRow.withBasedOn [(999, 0)]

/-- An erase of D's bytes by T that also writes a row. -/
def eraseAndWrite (basedOn : Option Id) (v : List Id) : Act :=
  -- edition 4 (D5), law 39: `:based-on` is the act's, outside its content
  { id := own (me 1) 420, sender := me 1, place := .part 5,
    basedOn := basedOn.toList.map (fun i => (i, 0)),
    starts := [{ id := 500, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 3) none), slot := some (1, 1),
                 src := some 101 }],
    ends := [401], standsOn := 101 :: v }

-- theCodeDoesNotCheckBasedOn: a row whose `:based-on` names nothing is taken
-- as the row without it, and the row keeps it
-- edition 4 (D5), law 39: `:based-on` is outside what the act starts
#guard firstStart basedOnNothing == firstStart aRow
#guard judge .v3 b0 lane3 basedOnNothing == T && judge .v3 b0 lane3 aRow == T
#guard (find (stateOf [basedOnNothing]).started 500).map (·.payload) ==
  some (.body (.row (.value 3) none))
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
  -- edition 4 (D5), law 39: `:based-on` is outside the content, so the voices
  -- agree to the act whatever its `:based-on` (was `R .live`, then `R .backed`)
  [T, T, T, T, T]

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
#guard judge .v3 b0 (stateOf [g1]) (brkD.withBasedOn [(999, 0)]) ==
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

/-! ## Run 4: histories the machine runs (rule 4)

Every history begins where a deploy leaves the machine (`Deploy.ok`) and runs
by `Whole.run`, at the base and at lane 5; `ok t h hb` is the Bool half of
`ReachedWhole` (the deploy is ok, and every lane act's base point exists when
it arrives). Each is run under `Table.v3` and `Table.v5`. Ids are written as
the gate makes them under `Table.v5` (`⟨act id, index⟩`), so one history
serves both tables. The guards above, on `lane3` and `Table.v3`, are the
older ones and stay. The pure read of layers (`aReadThroughLayersServesOnlyWhatSheMaySee`,
`theLayersOfARead`, the last two parts of `aRowHasThreeStates`, the first
three of `withoutReplacesBothWritesAreKept`) reads no state: its guards are
the ones above. -/

namespace Machine.LawsPairs.G4

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def ag9 : Sender := { who := .agent ⟨4, 9⟩, verifier := 7 }

/-- Owner person 1; persons 4 and 5 have signed in. -/
def gD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }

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

/-- Person 1's ownership of lane 5. -/
def S : Id := mid (pers 1) 10 1

def gGive (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def gEnd (s : Sender) (v : Nat) (pl : Place) (ends standsOn : List Id) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := standsOn }
/-- A row into cell `(1, c)` of `part`, standing on `src`, saying `val` and
naming `rep`; stamped at base point `pt`. -/
def gRow (s : Sender) (v part : Nat) (src : Id) (val : RowVal := .value 1) (c : Nat := 1)
    (rep : Option Id := none) (pt : Nat := 0) : Act :=
  { id := aid s v, sender := s, place := .part part, stamp := { base := pt },
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row val),
                 slot := some (1, c), src := some src, replaces := rep }], standsOn := [src] }
def gControl (s : Sender) (v : Nat) (seat : Id) (part : Nat) (k : Kind) (bd : Body) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := k, holder := s.who, payload := .body bd, slot := some (0, 0) }],
    standsOn := [seat] }

/-- Person 4 says agent 9 is hers, in the base (law 60). -/
def hers : Act :=
  { id := aid (pers 4) 670, sender := pers 4, place := .person 4,
    starts := [{ id := mid (pers 4) 670, kind := .agentOf, holder := .agent ⟨4, 9⟩,
                 payload := .body .none }] }

def arrivals (h hb : List Act) : List Arrival := hb.map .base ++ h.map (.lane 5)
def wOf (t : Table) (h : List Act) (hb : List Act := []) : Whole :=
  Whole.run t (Whole.begin gD [5]) (arrivals h hb)
def ok (t : Table) (h : List Act) (hb : List Act := []) : Bool :=
  gD.ok && Whole.pointsExist t (Whole.begin gD [5]) (arrivals h hb)
def lineOf (t : Table) (h : List Act) (hb : List Act := []) : Line :=
  ((wOf t h hb).lanes.line 5).getD ⟨{}, []⟩
/-- The base's record that the next act at lane 5 reads. -/
def bOf (t : Table) (h : List Act) (hb : List Act := []) : BaseRecord := (wOf t h hb).base.2
def vs (t : Table) (h : List Act) (hb : List Act := []) : List Verdict := (lineOf t h hb).verdicts
def tables : List Table := [Table.v3, Table.v5]
def T : Verdict := .taken

def full : Right := ⟨5, true, true, true⟩
def see : Right := ⟨5, true, false, false⟩
def wr : Right := ⟨5, false, true, false⟩
def h0 : List Act := [mk (pers 1) 10 1]
/-- Person 1 gives person 4 every right on part 5 (`G`), see alone (`G2`),
write alone (`G3`); and person 5 see alone. -/
def gFull := gGive (pers 1) 20 S (.person 4) full
def gSee := gGive (pers 1) 21 S (.person 4) see
def gWr := gGive (pers 1) 22 S (.person 4) wr
def g5See := gGive (pers 1) 23 S (.person 5) see
def G := mid (pers 1) 20
def G2 := mid (pers 1) 21
def G3 := mid (pers 1) 22
/-- The owner's two rows into cell (1, 1) of part 5. -/
def a1 := gRow (pers 1) 40 5 S
def a2 := gRow (pers 1) 41 5 S
def A1 := mid (pers 1) 40
def A2 := mid (pers 1) 41
/-- Part 5 stores its own rule on a stale write: never stale. -/
def stR := gControl (pers 1) 30 S 5 .rule (.rule (.stale .never))

#guard gD.ok

-- aPartIsServedWholeToThoseWhoMaySeeIt: given see after the owner's row,
-- person 4 reads it; with no right, or write alone, she reads none; the next
-- act, her refused row, takes nothing from her, nor does the owner's taken row
def hW : List Act := h0 ++ [a1, gSee]
#guard tables.all fun t =>
  ok t hW && vs t hW == [T, T, T] && ((lineOf t hW).seenBy 4).rows.map (·.id) == [A1] &&
  ((lineOf t (h0 ++ [a1])).seenBy 4).rows == [] &&
  ((lineOf t (h0 ++ [a1, gWr])).seenBy 4).rows == []
#guard tables.all fun t =>
  let h := hW ++ [gRow (pers 4) 50 5 G2]
  ok t h && vs t h == [T, T, T, .refused .backed] &&
    ((lineOf t h).seenBy 4).rows.map (·.id) == [A1] &&
    ((lineOf t (hW ++ [a2])).seenBy 4).rows.map (·.id) == [A1, A2]

-- readersWithTheSameClearanceSeeTheSame: persons 4 and 5, each with see on
-- part 5, read the same; the owner, who sees part 6 too, reads more
#guard tables.all fun t =>
  let h := h0 ++ [a1, gSee, g5See, gRow (pers 1) 42 6 S]
  ok t h && vs t h == [T, T, T, T, T] &&
    ((lineOf t h).seenBy 4).rows == ((lineOf t h).seenBy 5).rows &&
    ((lineOf t h).seenBy 4).rows.length == 1 &&
    ((lineOf t h).seenBy 1).rows != ((lineOf t h).seenBy 4).rows

-- aReadOfAPastPointNeedsSeeNow: the reached lane is the run from the empty
-- line under the base's record; the point after two acts is a beginning of
-- it; person 4, given see later, reads its row; once her see is ended, none
def hP : List Act := h0 ++ [a1, a2, gSee]
#guard tables.all fun t =>
  ok t hP && lineOf t hP == run t (bOf t hP) {} hP &&
  (run t (bOf t hP) {} (hP.take 2)).state.started.isPrefixOf (run t (bOf t hP) {} hP).state.started &&
  ((lineOf t hP).rowsAt 4 (run t (bOf t hP) {} (hP.take 2)).state.started.length).map (·.id) ==
    [A1] &&
  (let h := hP ++ [gEnd (pers 1) 60 (.part 5) [G2] [S]]
   vs t h == [T, T, T, T, T] &&
   (lineOf t h).rowsAt 4 (run t (bOf t hP) {} (hP.take 2)).state.started.length == [])

-- aVerdictNeverReadsThroughLayers: a row of part 6 added to the state changes
-- neither person 4's taken row on G nor her refused row on G2; one under the
-- id her row is given (the proviso) does
def rG := gRow (pers 4) 50 5 G
def rG2 := gRow (pers 4) 51 5 G2
def extraRow (i : Id) : Item :=
  { id := i, kind := .row, holder := .person 1, payload := .body (.row (.value 3)),
    slot := some (1, 1), src := some S, place := .part 6 }
#guard tables.all fun t =>
  let h := h0 ++ [gFull, gSee]
  let s := (lineOf t h).state
  let s' (i : Id) : State := { s with started := s.started ++ [extraRow i] }
  ok t (h ++ [rG]) && judge t (bOf t h) s rG == T && judge t (bOf t h) s rG2 == .refused .backed &&
  judge t (bOf t h) (s' 777) rG == T && judge t (bOf t h) (s' 777) rG2 == .refused .backed &&
  !(Table.v5.idsOf rG).named.contains 777 && s.started.all (fun it => it.src != some 777) &&
  judge t (bOf t h) (s' (mid (pers 4) 50)) rG != T &&
  (Table.v5.idsOf rG).named.contains (mid (pers 4) 50)

-- aRowHasThreeStates: a row saying `hide` is taken and keeps it; a row with
-- no value slot is refused
def hideRow := gRow (pers 1) 43 5 S .hide
def noVal : Act := gControl (pers 1) 44 S 5 .row .none
#guard tables.all fun t =>
  ok t (h0 ++ [hideRow, noVal]) && vs t (h0 ++ [hideRow, noVal]) == [T, T, .refused .backed]
#guard tables.all fun t =>
  (find (lineOf t (h0 ++ [hideRow])).state.started (mid (pers 1) 43)).map (·.payload) ==
    some (.body (.row .hide))

-- replacesNamesARowOfItsCellAndNeedsSee: the owner names A1 and is taken;
-- person 4 with every right names it and is taken; with write alone, or naming
-- a row of another cell, refused
#guard tables.all fun t =>
  let h := h0 ++ [a1, gRow (pers 1) 45 5 S (rep := some A1)]
  ok t h && vs t h == [T, T, T]
#guard tables.all fun t =>
  let h := h0 ++ [a1, gFull, gRow (pers 4) 52 5 G (rep := some A1)]
  ok t h && vs t h == [T, T, T, T]
#guard tables.all fun t =>
  (vs t (h0 ++ [a1, gWr, gRow (pers 4) 52 5 G3 (rep := some A1)])).getLast? != some T &&
  (vs t (h0 ++ [a1, gRow (pers 1) 45 5 S (c := 2) (rep := some A1)])).getLast? != some T

-- aStaleWriteIsRefusedByDefault: by default naming A1 once A2 is the latest
-- is refused, naming A2 taken; with the part's own rule naming A1 is taken,
-- by the owner and by person 4 on G (write and see); on write alone, with see
-- on another right, she is refused
#guard tables.all fun t =>
  vs t (h0 ++ [a1, a2, gRow (pers 1) 46 5 S (rep := some A1)]) == [T, T, T, .refused .rule] &&
  vs t (h0 ++ [a1, a2, gRow (pers 1) 46 5 S (rep := some A2)]) == [T, T, T, T] &&
  vs t (h0 ++ [stR, a1, a2, gRow (pers 1) 46 5 S (rep := some A1)]) == [T, T, T, T, T]
def rStale := gRow (pers 4) 53 5 G (rep := some A1)
def hS : List Act := h0 ++ [stR, gFull, a1, a2]
#guard tables.all fun t =>
  ok t (hS ++ [rStale]) && vs t (hS ++ [rStale]) == [T, T, T, T, T, T] &&
  (vs t (h0 ++ [stR, gWr, gSee, a1, a2, gRow (pers 4) 53 5 G3 (rep := some A1)])).getLast? !=
    some T
-- its second half's hypotheses hold together on the reached state of hS
#guard tables.all fun t =>
  let s := (lineOf t hS).state
  let b := bOf t hS
  ((find s.started G).any fun it =>
    it.holder == rStale.sender.who && stands s.started s.ended G &&
    (rightNow s.started it (.part 5)).any (fun q =>
      q.write && q.see && q.reaches (Table.v5.idsOf rStale))) &&
  maySee s rStale.sender.who (.part 5) && openOf s != .closed &&
  (policyFor b s rStale).ways.contains rStale.sender.verifier &&
  (find s.started A1).any (fun y => y.kind == .row && y.place == .part 5 && y.slot == some (1, 1)) &&
  s.started.all (fun y => y.id != itemId rStale.id 0) &&
  s.started.any (fun ru => ru.kind == .rule && ru.place == .part 5 && isLatest s.started ru &&
    ru.payload == .body (.rule (.stale .never))) &&
  s.limitOf (.part 5) == none && (policyFor b s rStale).cap.all
    (fun c => countFor Table.v5 s rStale (policyFor b s rStale).agents + 1 ≤ c)

-- aWriteThatNamesNoRowIsTaken: person 4 on G writes two rows into one cell,
-- naming none: taken; on G2 (see alone): refused; its hypotheses hold together
#guard tables.all fun t =>
  let h := h0 ++ [gFull, gSee, rG, gRow (pers 4) 54 5 G]
  ok t h && vs t h == [T, T, T, T, T] &&
  vs t (h0 ++ [gFull, gSee, rG2]) == [T, T, T, .refused .backed]
#guard tables.all fun t =>
  let s := (lineOf t (h0 ++ [gFull])).state
  let b := bOf t (h0 ++ [gFull])
  ((find s.started G).any fun it =>
    it.holder == rG.sender.who && stands s.started s.ended G &&
    (rightNow s.started it (.part 5)).any (fun q => q.write && q.reaches (Table.v5.idsOf rG))) &&
  openOf s != .closed && (policyFor b s rG).ways.contains rG.sender.verifier &&
  s.started.all (fun y => y.id != itemId rG.id 0)

-- withoutReplacesBothWritesAreKept: two rows into one cell are both live; a
-- row that names one is then the only live one; the conflict is raised to
-- person 4 when she may see part 5, and not when she may not
#guard tables.all fun t =>
  let cell (l : Line) := liveRows (l.state.started.filter (fun it => it.kind == .row))
  (cell (lineOf t (h0 ++ [a1, a2]))).map (·.id) == [A1, A2] &&
  (cell (lineOf t (h0 ++ [a1, a2, gRow (pers 1) 45 5 S (rep := some A2)]))).map (·.id) ==
    [mid (pers 1) 45] &&
  (liveRows (((lineOf t (h0 ++ [a1, a2, gSee])).seenBy 4).rows.filter (fun it =>
    it.place == .part 5 && it.slot == some (1, 1)))).map (·.id) == [A1, A2] &&
  liveRows (((lineOf t (h0 ++ [a1, a2])).seenBy 4).rows.filter (fun it =>
    it.place == .part 5 && it.slot == some (1, 1))) == []

-- theCodeDoesNotCheckBasedOn: on G, a `:based-on` naming nothing leaves the
-- verdict (taken; and refused on G2); on a right that covers one exact act,
-- the act with another `:based-on` is another act and is refused (K288).
-- Edition 4 (D5), law 39: `:based-on` is the act's, outside its content: the
-- ids it makes are the same, and the exact cover lets it through
#guard tables.all fun t =>
  let h := h0 ++ [gFull, gSee]
  let s := (lineOf t h).state
  judge t (bOf t h) s (rG.withBasedOn [(999, 0)]) == T &&
  judge t (bOf t h) s (rG2.withBasedOn [(999, 0)]) == judge t (bOf t h) s rG2 &&
  (Table.v5.idsOf (rG.withBasedOn [(999, 0)])).starts == (Table.v5.idsOf rG).starts
def aX := gRow (pers 4) 57 5 (mid (pers 1) 24)
def gEx (t : Table) : Act :=
  gGive (pers 1) 24 S (.person 4) ⟨.exact 5 (contentOf (t.idsOf aX)).digest, true, true, false⟩
#guard tables.all fun t =>
  ok t (h0 ++ [gEx t, aX]) && vs t (h0 ++ [gEx t, aX]) == [T, T, T] &&
  (vs t (h0 ++ [gEx t, aX.withBasedOn [(999, 0)]])).getLast? == some T &&
  (find (lineOf t (h0 ++ [gEx t])).state.started (mid (pers 1) 24)).any Laws.givesExactRight

-- aReceiptIsReadByItsSenderAndTheOwners, herReceiptCarriesThePointSheWasJudgedAt:
-- person 4's refused row and her taken row: she and the owner read the
-- receipt, with the act as the line kept it and its point; person 5 does not
def kept (t : Table) (l : Line) (p : Nat) (a : Act) : List Stamp :=
  ((l.seenBy p).receipts.filter (fun (j : Judged) => j.act == t.idsOf a)).map (fun (j : Judged) => j.point)
#guard tables.all fun t =>
  [(h0 ++ [gSee], rG2), (h0 ++ [gFull], rG)].all fun (h, a) =>
    let l := lineOf t (h ++ [a])
    ok t (h ++ [a]) &&
    kept t l 4 a == [judgingPoint t (lineOf t h).state a] &&
    kept t l 1 a == [judgingPoint t (lineOf t h).state a] && (l.seenBy 5).receipts == []
#guard tables.all fun t =>
  (vs t (h0 ++ [gSee, rG2])).getLast? == some (.refused .backed) &&
  (vs t (h0 ++ [gFull, rG])).getLast? == some T
-- for an agent: the base says agent 9 is person 4's at the point its act is
-- judged at; its refused row goes to her and the owner, not to person 5
def agRow := gRow ag9 59 5 G (pt := 1)
#guard tables.all fun t =>
  let h := h0 ++ [gFull]
  let l := lineOf t (h ++ [agRow]) [hers]
  ok t (h ++ [agRow]) [hers] && vs t (h ++ [agRow]) [hers] == [T, T, .refused .live] &&
  ((bOf t h [hers]).at (judgingPoint t (lineOf t h [hers]).state agRow).base).agents.find?
    (·.1 == ⟨4, 9⟩) == some (⟨4, 9⟩, 4) &&
  kept t l 4 agRow == [judgingPoint t (lineOf t h [hers]).state agRow] &&
  kept t l 1 agRow == [judgingPoint t (lineOf t h [hers]).state agRow] &&
  (l.seenBy 5).receipts == []

-- whatJudgesAWriterIsHersToLearn: person 4 (write alone) learns part 5's
-- limit and its rule on the act, which refuses her row of 7 and takes her row
-- of 1; a row more changes nothing she learns; another limit does
def hL : List Act := h0 ++ [gWr, gControl (pers 1) 31 S 5 .limit (.num 9),
  gControl (pers 1) 32 S 6 .rule (.rule (.valueAtMost 5)),
  gControl (pers 1) 33 S 5 .rule (.rule (.valueAtMost 5))]
#guard tables.all fun t =>
  ok t hL && (lineOf t hL).hersToLearn t (.part 5) == (some 9, [.valueAtMost 5]) &&
  (lineOf t (hL ++ [a1])).hersToLearn t (.part 5) == (lineOf t hL).hersToLearn t (.part 5) &&
  (lineOf t (hL ++ [gControl (pers 1) 34 S 5 .limit (.num 3)])).hersToLearn t (.part 5) !=
    (lineOf t hL).hersToLearn t (.part 5) &&
  (vs t (hL ++ [gRow (pers 4) 61 5 G3 (.value 7), gRow (pers 4) 62 5 G3 (.value 1)])).drop 5 ==
    [.refused .rule, T]

-- anActHasOnePlace: the owner's taken row at part 5 moves part 5's clock and
-- not part 6's; person 5's refused row moves none
def a1t : Act := { a1 with stamp := { time := 5 } }
#guard tables.all fun t =>
  let l := lineOf t h0
  let b := bOf t h0
  (l.step t b a1t).verdicts == [T, T] &&
  reachedOf (l.step t b a1t).state (.part 6) == reachedOf l.state (.part 6) &&
  reachedOf (l.step t b a1t).state (.part 5) != reachedOf l.state (.part 5) &&
  reachedOf (l.step t b (gRow (pers 5) 63 5 S)).state (.part 5) == reachedOf l.state (.part 5) &&
  vs t (h0 ++ [gRow (pers 5) 63 5 S]) == [T, .refused .live]

end Machine.LawsPairs.G4

/-! ## Run 4, stage 3, step 3: the breaker's histories, caught

Each break of `R4/sections/G_PartsReading-break.md` (its Lean:
`proofs/.lake/scratch/G_PartsReading/R4Break.lean`), on its own history: the
hypothesis the statement had held there, and the mended one does not; and a
history where the mended hypothesis holds and the act is taken. -/

namespace Machine.LawsPairs.G4R

open Machine Machine.LawsPairs.G4

def nar (s : Sender) (v : Nat) (src : Id) (holder : Party) (r : Right) (on : List Id) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }], standsOn := on }

def lend (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }

def jv (h : List Act) (a : Act) : Verdict :=
  judge Table.v5 (bOf Table.v5 h) (lineOf Table.v5 h).state a

def stOf (h : List Act) : State := (lineOf Table.v5 h).state

/-- The right `src` gives on the act's place now sees the part. -/
def seesNow (h : List Act) (a : Act) (src : Id) : Bool :=
  ((find (stOf h).started src).bind (fun it => rightNow (stOf h).started it a.place)).any seesPart

/-- The rules' hypothesis of `aWriteThatNamesNoRowIsTaken`, on the rows given:
no rule that the part stores objects. -/
def rulesQuiet (h : List Act) (a : Act) (rows : Option (List Item)) : Bool :=
  let s := stOf h
  a.starts.all (fun st =>
    (s.started.filter (fun y => y.kind == .rule && y.place == a.place && isLatest s.started y)).all
      (fun y => match y.payload with
        | .body (.rule r) => !r.objects true { st with id := itemId a.id 0 } rows
        | _ => true))

def partRows (h : List Act) (a : Act) : List Item :=
  (stOf h).started.filter (fun z => z.kind == .row && z.place == a.place)

/-- The proviso of `theCodeDoesNotCheckBasedOn`, as it was and as mended. -/
def provisoOld (h : List Act) (a : Act) : Bool :=
  a.standsOn.all (fun i => (find (stOf h).started i).all (fun it =>
    it.kind != .voice && !Laws.givesExactRight it))
def provisoNew (h : List Act) (a : Act) : Bool :=
  a.standsOn.all (fun i => (find (stOf h).started i).all (fun it =>
    it.kind != .voice && !Laws.givesExactRight it &&
      !Laws.coversExactNow (stOf h).started it a.place))

-- B1: G narrowed to the one act aN; the old proviso held, the act with another
-- `:based-on` is refused; the mended proviso does not hold. Edition 4 (D5),
-- law 39: `:based-on` is outside the content, so the act with another
-- `:based-on` is the act the cover names, and is taken
def aN : Act := gRow (pers 4) 60 5 G
def nEx : Act :=
  nar (pers 1) 26 G (.person 4) ⟨.exact 5 (contentOf (Table.v5.idsOf aN)).digest, true, true, true⟩ [S]
def h1 : List Act := h0 ++ [gFull, nEx]
def other : List (Id × Nat) := [(999, 0)]
#guard ok Table.v5 h1 && vs Table.v5 h1 == [T, T, T] &&
  provisoOld h1 aN && !provisoNew h1 aN &&
  jv h1 aN == T && jv h1 (aN.withBasedOn other) == T
-- B1b: the same through a lend under G, narrowed above it
def L : Id := mid (pers 4) 32
def aA : Act := gRow ag9 63 5 L
def nExA : Act :=
  nar (pers 1) 27 G (.person 4) ⟨.exact 5 (contentOf (Table.v5.idsOf aA)).digest, true, true, true⟩ [S]
def h1b : List Act := h0 ++ [gFull, lend (pers 4) 32 G (.agent ⟨4, 9⟩) full, nExA]
#guard ok Table.v5 h1b && vs Table.v5 h1b == [T, T, T, T] &&
  provisoOld h1b aA && !provisoNew h1b aA &&
  jv h1b aA == T && jv h1b (aA.withBasedOn other) == T
-- and on G unnarrowed the mended proviso holds and the verdict stays
#guard provisoNew (h0 ++ [gFull]) aN &&
  jv (h0 ++ [gFull]) aN == T && jv (h0 ++ [gFull]) (aN.withBasedOn other) == T

-- B2: her row on G3 (write alone), see by G2, part 5 stores rowsAtMost 5. The
-- old hypothesis (rows by `State.rowsFor`) held; the mended one gives the rule
-- no rows, since G3 sees nothing, and the rule objects, as the judge says.
-- Edition 4 (D15, K333), turned by law 59: `State.rowsFor` now takes the act
-- and gives what she names, so it too gives the rule nothing here.
def ruleRows : Act := gControl (pers 1) 30 S 5 .rule (.rule (.rowsAtMost 5))
def h2 : List Act := h0 ++ [gWr, gSee, ruleRows]
def w2 : Act := gRow (pers 4) 61 5 G3
#guard vs Table.v5 h2 == [T, T, T, T] &&
  !rulesQuiet h2 w2 ((stOf h2).rowsFor w2) &&
  !seesNow h2 w2 G3 &&
  !rulesQuiet h2 w2 (if seesNow h2 w2 G3 then some (partRows h2 w2) else none) &&
  jv h2 w2 == .refused .rule
-- on G (write and see) the mended hypothesis holds and the row is taken
def h2g : List Act := h0 ++ [gFull, ruleRows]
def w2g : Act := gRow (pers 4) 61 5 G
#guard vs Table.v5 h2g == [T, T, T] && seesNow h2g w2g G &&
  rulesQuiet h2g w2g (if seesNow h2g w2g G then some (partRows h2g w2g) else none) &&
  jv h2g w2g == T

-- B3: X covers the one act aS with write and see; she may see part 5 by G2.
-- The old hypotheses (q.see, maySee) held; X sees no part, so the mended one
-- does not; on G (hS, rStale of G4) it holds and the act is taken
def X : Id := mid (pers 1) 25
def aS : Act := gRow (pers 4) 62 5 X (rep := some A2)
def gX : Act :=
  gGive (pers 1) 25 S (.person 4) ⟨.exact 5 (contentOf (Table.v5.idsOf aS)).digest, true, true, false⟩
def h3 : List Act := h0 ++ [stR, a1, a2, gSee, gX]
#guard vs Table.v5 h3 == [T, T, T, T, T, T] &&
  ((find (stOf h3).started X).bind (fun it => rightNow (stOf h3).started it (.part 5))).any
    (fun q => q.see && q.write) &&
  maySee (stOf h3) (.person 4) (.part 5) &&
  !seesNow h3 aS X && jv h3 aS == .refused .live
#guard seesNow hS rStale G && jv hS rStale == T

-- B4: the read of any party. A mutant read that serves an agent every row of
-- the line is caught by the mended first statement (it was not read before);
-- the core's read serves agent 9 the rows of the parts it may see, as person
-- 4 is served them by both reads; and the receipt of agent 9's act is read by
-- the agent, person 4 and the owner, and by no other party
def mutRows (l : Line) (_ : Party) : List Item := l.state.started.filter (fun it => it.kind == .row)
def servedAsSaid (rows : Line → Party → List Item) (l : Line) (w : Party) : Bool :=
  l.state.started.all (fun it =>
    (rows l w).contains it == (it.kind == .row && maySee l.state w it.place)) &&
  (rows l w).all (fun it => l.state.started.contains it)
def hA : List Act := h0 ++ [gFull, a1]
def hA2 : List Act := hA ++ [lend (pers 4) 32 G (.agent ⟨4, 9⟩) full]
#guard ok Table.v5 hA && vs Table.v5 hA == [T, T, T] &&
  servedAsSaid (fun l w => (l.seenByParty w).rows) (lineOf Table.v5 hA) (.agent ⟨4, 9⟩) &&
  !servedAsSaid mutRows (lineOf Table.v5 hA) (.agent ⟨4, 9⟩) &&
  ((lineOf Table.v5 hA).seenByParty (.agent ⟨4, 9⟩)).rows == []
#guard ok Table.v5 hA2 && vs Table.v5 hA2 == [T, T, T, T] &&
  [Party.agent ⟨4, 9⟩, .person 4, .person 5, .person 1].all
    (servedAsSaid (fun l w => (l.seenByParty w).rows) (lineOf Table.v5 hA2)) &&
  ((lineOf Table.v5 hA2).seenByParty (.agent ⟨4, 9⟩)).rows.map (·.id) == [A1] &&
  ((lineOf Table.v5 hA2).seenByParty (.agent ⟨4, 9⟩)).rows ==
    ((lineOf Table.v5 hA2).seenBy 4).rows &&
  ((lineOf Table.v5 hA2).seenByParty (.person 4)).rows == ((lineOf Table.v5 hA2).seenBy 4).rows
#guard
  let t := Table.v5
  let h := h0 ++ [gFull]
  let l := lineOf t (h ++ [agRow]) [hers]
  let got (w : Party) := (l.seenByParty w).receipts.any (fun (j : Judged) => j.act == t.idsOf agRow)
  vs t (h ++ [agRow]) [hers] == [T, T, .refused .live] &&
  got (.agent ⟨4, 9⟩) && got (.person 4) && got (.person 1) &&
  !got (.person 5) && !got (.agent ⟨5, 9⟩) && !got (.agent ⟨4, 8⟩)

end Machine.LawsPairs.G4R

/-! ## Run 4, stage 4: neon's histories, caught

Each of neon's three breaks of G (`R4/check-neon-3.md`, breaks 10, 11, 18;
its Lean: `proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`), on neon's own
reached history: what the statement had let through, and what the mended one
says there. -/

namespace Machine.LawsPairs.G4N

open Machine Machine.ReachedExamples

def nS1 : Id := seatOf (pers 1) 10

-- Break 10: owner 1 gives person 4 a write-only give and a see-only give on
-- part 5 and writes row r0; person 4's row replacing r0 stands only on the
-- write-only give. She may see the part (the old conjunct held), but no right
-- she names sees it, so the mended conjunct does not hold, and the core
-- refuses the act (`.live`); a mutant judge that took it passed the old words.
def nWr : Id := ⟨.picked (.person 1) 0 11, 0⟩
def nSee : Id := ⟨.picked (.person 1) 0 12, 0⟩
def nR0 : Id := ⟨.picked (.person 1) 0 13, 0⟩
def nGive (v : Nat) (r : Right) : Act :=
  { id := .picked (.person 1) 0 v, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨.picked (.person 1) 0 v, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right r), src := some nS1 }],
    standsOn := [nS1] }
def nWriteR0 : Act :=
  { id := .picked (.person 1) 0 13, sender := pers 1, place := .part 5,
    starts := [{ id := nR0, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1) none), slot := some (1, 1),
                 src := some nS1 }],
    standsOn := [nS1] }
def nRuleNever : Act :=
  { id := .picked (.person 1) 0 15, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨.picked (.person 1) 0 15, 0⟩, kind := .rule, holder := .person 1,
                 payload := .body (.rule (.stale .never)), slot := some (0, 0) }],
    standsOn := [nS1] }
def nRep (on : List Id) : Act :=
  { id := .picked (.person 4) 0 14, sender := pers 4, place := .part 5,
    starts := [{ id := ⟨.picked (.person 4) 0 14, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 2) none), slot := some (1, 1),
                 src := some nWr, replaces := some nR0 }],
    standsOn := on }
def hRep : List Arrival :=
  [.lane 5 (mk (pers 1) 10 1), .lane 5 nRuleNever, .lane 5 (nGive 11 ⟨.part 5, false, true, false⟩),
   .lane 5 (nGive 12 ⟨.part 5, true, false, false⟩), .lane 5 nWriteR0]
def lRep : Line := laneOf Table.v5 hRep
def bRep : BaseRecord := (wOf Table.v5 hRep).base.2

/-- The mended conjunct: a right the act names, hers, sees the part now. -/
def namedSee (s : State) (a : Act) : Bool :=
  a.standsOn.any (fun i => (find s.started i).any (fun it =>
    it.holder == a.sender.who && (rightNow s.started it a.place).any seesPart))

#guard ok Table.v5 hRep && allTaken lRep &&
  (judgingPoint Table.v5 lRep.state (nRep [nWr])).base < bRep.length &&
  maySee lRep.state (.person 4) (.part 5) &&
  !namedSee lRep.state (nRep [nWr]) &&
  judge Table.v5 bRep lRep.state (nRep [nWr]) == .refused .live
-- naming the see-only give beside it, the conjunct holds
#guard namedSee lRep.state (nRep [nWr, nSee])

-- Break 11: person 4, not an owner, lends part 5 to agent ⟨4, 9⟩, which the
-- base keeps for nobody; the agent's row is refused. The old words held
-- nothing of it (no person is the agent's); the mended conjunct says the
-- receipt is read by the agent and the owners only. The core gives it to the
-- agent and to owner 1, and not to person 4; a pre-C12 step that gave it to
-- person 4 passed the old words.
def nG4 : Id := ⟨.picked (.person 1) 0 20, 0⟩
def nL9 : Id := ⟨.picked (.person 4) 0 21, 0⟩
def nLend : Act :=
  { id := .picked (.person 4) 0 21, sender := pers 4, place := .part 5,
    starts := [{ id := nL9, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨.part 5, true, false, false⟩),
                 src := some nG4, hangs := true }],
    standsOn := [nG4] }
def nAgRow : Act :=
  { id := .picked (.agent ⟨4, 9⟩) 0 22, sender := ag9, place := .part 5,
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 0 22, 0⟩, kind := .row,
                 holder := .agent ⟨4, 9⟩, payload := .body (.row (.value 9) none),
                 slot := some (1, 1), src := some nL9 }],
    standsOn := [nL9] }
def hUnrec : List Arrival :=
  [.lane 5 (mk (pers 1) 10 1), .lane 5 (nGive 20 ⟨.part 5, true, true, true⟩), .lane 5 nLend]
def lUn : Line := laneOf Table.v5 hUnrec
def bUn : BaseRecord := (wOf Table.v5 hUnrec).base.2
def jUn : Judged :=
  ⟨Table.v5.idsOf nAgRow, .refused .backed, judgingPoint Table.v5 lUn.state nAgRow, .agent ⟨4, 9⟩⟩

#guard ok Table.v5 hUnrec && allTaken lUn &&
  (judgingPoint Table.v5 lUn.state nAgRow).base < bUn.length &&
  (bUn.at (judgingPoint Table.v5 lUn.state nAgRow).base).agents.find? (·.1 == ⟨4, 9⟩) == none &&
  lUn.answer Table.v5 bUn nAgRow == .judged (.refused .backed) &&
  !((lUn.step Table.v5 bUn nAgRow).seenBy 4).receipts.contains jUn &&
  ((lUn.step Table.v5 bUn nAgRow).seenBy 1).receipts.contains jUn &&
  ((lUn.step Table.v5 bUn nAgRow).seenByParty (.agent ⟨4, 9⟩)).receipts.contains jUn &&
  !((lUn.step Table.v5 bUn nAgRow).seenByParty (.person 4)).receipts.contains jUn

-- Break 18: the base sets cap 3 and the global rule valueAtMost 10, then
-- lane 5 is made. The old words read `Line.hersToLearn` only, which gives
-- neither; the mended conjunct holds the read `Line.hersToLearnAt` to the cap
-- and global rules of the policy that judges an act at the newest base
-- point, so a read that gave no cap and no global rules is caught.
def nS1B : Id := 101
def nOsB : Id := 100
def nSetCap : Act :=
  { id := .picked (.person 1) 0 30, sender := { pers 1 with key := some 11 }, place := .policy,
    stamp := { base := 1 },
    starts := [{ id := ⟨.picked (.person 1) 0 30, 0⟩, kind := .cap, holder := .person 1,
                 payload := .body (.num 3), slot := some (0, 0) },
               { id := ⟨.picked (.person 1) 0 30, 1⟩, kind := .globalRule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 10)), slot := some (1, 0) }] }
def nVote : Act :=
  { id := .picked (.person 1) 0 29, sender := { pers 1 with key := some 11 }, place := .fixed,
    stamp := { base := 1 },
    starts := [{ id := ⟨.picked (.person 1) 0 29, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf nSetCap)) (some nOsB),
                 src := some nS1B, hangs := true }],
    standsOn := [nS1B] }
def hCap : List Arrival :=
  [.base nVote, .base { nSetCap with standsOn := [⟨.picked (.person 1) 0 29, 0⟩] },
   .lane 5 (mk (pers 1) 10 1 (base := 1))]
def lCap : Line := laneOf Table.v5 hCap
def bCap : BaseRecord := (wOf Table.v5 hCap).base.2
def nRow : Act := { nWriteR0 with stamp := { base := bCap.length - 1 } }

#guard ok Table.v5 hCap && allTaken lCap &&
  (judgingPoint Table.v5 lCap.state nRow).base < bCap.length &&
  bCap.length ≤ (judgingPoint Table.v5 lCap.state nRow).base + 1 &&
  lCap.hersToLearn Table.v5 (.part 5) == (none, []) &&
  lCap.hersToLearnAt Table.v5 bCap nRow.place ==
    { limit := none, rules := [], cap := some 3, globalRules := [.valueAtMost 10] } &&
  (bCap.at (judgingPoint Table.v5 lCap.state nRow).base).cap == some 3 &&
  (bCap.at (judgingPoint Table.v5 lCap.state nRow).base).globalRules == [.valueAtMost 10]

end Machine.LawsPairs.G4N

/-! ## Run 5, stage 3: the statements said again on edition 4

Histories run by the machine from a deploy (`G4.ok`, `Whole.run`), under
`Table.v5`, the table the statements are claimed for. -/

namespace Machine.LawsPairs.G5

open Machine Machine.LawsPairs.G4

def R (w : Why) : Verdict := .refused w

/-- The owner gives everyone every right on part 5 (law 24, D6). -/
def gAll := gGive (pers 1) 26 S .everyone full
def GA := mid (pers 1) 26

-- replacesNamesARowOfItsCellAndNeedsSee (D6): person 4, standing on the give
-- to everyone, names A1 and is taken; the right she stands on is held by
-- everyone, not by her (run 4's `it.holder = a.sender.who` was false here);
-- agent 9, which only borrows (law 25), names it on the same give: refused
def rep4 := gRow (pers 4) 70 5 GA (rep := some A1)
def repAg := gRow ag9 71 5 GA (rep := some A1) (pt := 1)
#guard ok Table.v5 (h0 ++ [a1, gAll, rep4]) && vs Table.v5 (h0 ++ [a1, gAll, rep4]) == [T, T, T, T]
#guard (find (lineOf Table.v5 (h0 ++ [a1, gAll])).state.started GA).any (fun it =>
  it.holder == .everyone && it.heldBy rep4.sender.who && it.holder != rep4.sender.who)
#guard ok Table.v5 (h0 ++ [a1, gAll, repAg]) [hers] &&
  vs Table.v5 (h0 ++ [a1, gAll, repAg]) [hers] == [T, T, T, R .live]

-- aWriteThatNamesNoRowIsTaken, aStaleWriteIsRefusedByDefault (D6): a row sent
-- as everyone, on the give to everyone, meets every other hypothesis and is
-- refused (`.backed`): hence `a.sender.who ≠ .everyone`; person 4 on G is taken
def evSender : Sender := { who := .everyone, verifier := 7 }
def rEv := gRow evSender 72 5 GA
#guard ok Table.v5 (h0 ++ [gAll, rEv]) && vs Table.v5 (h0 ++ [gAll, rEv]) == [T, T, R .backed]
#guard vs Table.v5 (h0 ++ [gFull, rG]) == [T, T, T]
#guard
  let s := (lineOf Table.v5 (h0 ++ [gAll])).state
  let b := bOf Table.v5 (h0 ++ [gAll])
  ((find s.started GA).any fun it =>
    it.holder == rEv.sender.who && stands s.started s.ended GA &&
    (rightNow s.started it (.part 5)).any (fun q =>
      q.write && seesPart q && q.reaches (Table.v5.idsOf rEv))) &&
  openOf s != .closed && (policyFor b s rEv).ways.contains rEv.sender.verifier &&
  s.started.all (fun y => y.id != itemId rEv.id 0) && rEv.sender.who != .system &&
  !rEv.sender.who.isReaction

-- theCodeDoesNotCheckBasedOn (D5): on a right that covers one exact act, the
-- act with another `:based-on` is judged as the act (taken); on G taken, on G2
-- refused, whatever `:based-on`
#guard
  let h := h0 ++ [gEx Table.v5]
  let s := (lineOf Table.v5 h).state
  ok Table.v5 (h ++ [aX]) &&
  judge Table.v5 (bOf Table.v5 h) s (aX.withBasedOn [(999, 0)]) == T &&
  judge Table.v5 (bOf Table.v5 h) s aX == T &&
  (vs Table.v5 (h ++ [aX.withBasedOn [(999, 0)]])).getLast? == some T
#guard
  let h := h0 ++ [gFull, gSee]
  let s := (lineOf Table.v5 h).state
  judge Table.v5 (bOf Table.v5 h) s (rG.withBasedOn [(999, 3)]) == T &&
  judge Table.v5 (bOf Table.v5 h) s (rG2.withBasedOn [(999, 3)]) == R .backed

-- aReadGivesBasedOnBack: her taken row and her refused row each come back on
-- her receipt with the `:based-on` she sent
#guard [(h0 ++ [gFull], rG, T), (h0 ++ [gSee], rG2, R .backed)].all fun (h, a, v) =>
  let a' := a.withBasedOn [(999, 3)]
  ok Table.v5 (h ++ [a']) && (vs Table.v5 (h ++ [a'])).getLast? == some v &&
  ((lineOf Table.v5 (h ++ [a'])).seenByParty (.person 4)).receipts.any (fun j =>
    j.act.id == a.id && j.verdict == v && j.act.basedOn == [(999, 3)])

-- aReceiptIsReadByItsSenderAndTheOwners (D12): person 4 lends write to stored
-- reaction 1, writes a row, and the reaction writes: the reaction's receipt is
-- read by the reaction and the owner, not by person 4 (who is no owner); with
-- no lend its act is refused and read the same
def L4 := mid (pers 4) 33
def lendR := G4R.lend (pers 4) 33 G (.reaction 1) wr
def cause4 := gRow (pers 4) 54 5 G
def reactR (on : Id) : Act :=
  { id := .caused (.reaction 1) (aid (pers 4) 54), sender := { who := .reaction 1 },
    place := .part 5, cause := some ⟨aid (pers 4) 54, some (.part 5), 1⟩,
    starts := [{ id := ⟨.caused (.reaction 1) (aid (pers 4) 54), 0⟩, kind := .row,
                 holder := .reaction 1, payload := .body (.row (.value 2)), slot := some (1, 2),
                 src := some on }],
    standsOn := [on] }
def readers (h : List Act) : Bool :=
  let l := lineOf Table.v5 h
  let mine (j : Judged) := j.act.sender.who == .reaction 1
  (l.seenByParty (.reaction 1)).receipts.any mine && (l.seenBy 1).receipts.any mine &&
  (l.seenByParty (.person 1)).receipts.any mine &&
  !(l.seenBy 4).receipts.any mine && !(l.seenByParty (.person 4)).receipts.any mine &&
  !(l.seenBy 5).receipts.any mine && !(l.seenByParty .everyone).receipts.any mine
#guard
  let h := h0 ++ [gFull, lendR, cause4, reactR L4]
  ok Table.v5 h && vs Table.v5 h == [T, T, T, T, T] && readers h
#guard
  let h := h0 ++ [gFull, cause4, reactR L4]
  ok Table.v5 h && (vs Table.v5 h).getLast? != some T && readers h

end Machine.LawsPairs.G5

/-! ## Run 5, stage 3: the statements said again after the break

Each pair shows the breaker's history (`R5/sections/G_PartsReading-break.md`)
is now caught by the statement as mended. -/

namespace Machine.LawsPairs.G5R

open Machine Machine.LawsPairs.G4 Machine.LawsPairs.G5

-- aWriteThatNamesNoRowIsTaken, aStaleWriteIsRefusedByDefault (breaks 1 to 4):
-- person 4's row on G held by everyone, or sent with a sign-in outcome that
-- names the deploy (way 7 beside it), is refused `.backed`; each fails the
-- hypothesis now added (`st.holder = a.sender.who`, `a.sender.deploy = false`),
-- which her own row, taken, meets
def rGev : Act := { rG with starts := rG.starts.map fun st => { st with holder := .everyone } }
def rGdep : Act := { rG with sender := { rG.sender with deploy := true } }
#guard vs Table.v5 (h0 ++ [gFull, rG]) == [T, T, T] &&
  vs Table.v5 (h0 ++ [gFull, rGev]) == [T, T, R .backed] &&
  vs Table.v5 (h0 ++ [gFull, rGdep]) == [T, T, R .backed]
#guard rG.starts.all (·.holder == rG.sender.who) && rG.sender.deploy == false &&
  rGev.starts.all (·.holder != rGev.sender.who) && rGdep.sender.deploy == true &&
  rGev.sender == rG.sender && rGdep.starts == rG.starts

-- aReceiptIsReadByItsSenderAndTheOwners (break 5): person 4's refused row is
-- an older receipt once the owner's give is judged after it; it is read by
-- her and by owner 1, and still not by person 9 or everyone (a read that served
-- older receipts to every party is caught by the conjunct now said of every
-- receipt)
def hOld := h0 ++ [gSee, rG2, gFull]
#guard
  let l := lineOf Table.v5 hOld
  let old (j : Judged) := j.act.id == rG2.id
  ok Table.v5 hOld && (vs Table.v5 (h0 ++ [gSee, rG2])).getLast? == some (R .backed) &&
  l.record.getLast?.any (fun j => !old j) &&
  (l.seenByParty (.person 4)).receipts.any old && (l.seenByParty (.person 1)).receipts.any old &&
  !(l.seenByParty (.person 9)).receipts.any old && !(l.seenByParty .everyone).receipts.any old &&
  (l.seenBy 4).receipts.any old && (l.seenBy 1).receipts.any old && !(l.seenBy 9).receipts.any old

-- aReadGivesBasedOnBack (break 6): her taken row's `:based-on` comes back on
-- her receipt after a later act is judged (a step that wiped it from older
-- receipts is caught by the conjunct now said of every kept receipt)
#guard
  let h := h0 ++ [gFull, rG.withBasedOn [(999, 3)], gSee]
  let l := lineOf Table.v5 h
  ok Table.v5 h && l.record.getLast?.any (fun j => j.act.id != rG.id) &&
  (l.seenByParty (.person 4)).receipts.any (fun j =>
    j.act.id == rG.id && j.verdict == T && j.act.basedOn == [(999, 3)])

-- theCodeDoesNotCheckBasedOn (break 7): under an id the line does not hold, a
-- `:based-on` that names an id the line never started leaves the line's answer
-- (taken) and the state it leaves as they are (a line that refused it is
-- caught by the conjunct now said of the line)
#guard
  let h := h0 ++ [gFull]
  let l := lineOf Table.v5 h
  let b := bOf Table.v5 h
  let a' := rG.withBasedOn [(999, 3)]
  l.held rG.id == none && (find l.state.started 999).isNone &&
  l.answer Table.v5 b a' == l.answer Table.v5 b rG && l.answer Table.v5 b rG == .judged T &&
  (l.step Table.v5 b a').state == (l.step Table.v5 b rG).state

end Machine.LawsPairs.G5R

/-! ## G, after neon (run 5, stage 4)

Neon's histories (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`), at lane 5
after the base's first acts and person 1's making of the lane. -/

namespace Machine.LawsPairs.G5N

open Machine Machine.Laws Machine.ReachedExamples

def nS5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def nMk5 : Act := mk5 (pers 1) 10 1 4
def nW : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 nMk5])
def nB : BaseRecord := nW.base.2
def nL : Line := (nW.lanes.line 5).getD ⟨{}, []⟩
#guard nL.verdicts == [.taken]

-- replacesNamesARowOfItsCellAndNeedsSee (W9): person 1 gives person 4 a live
-- see and write (g1) and a see (g2), writes row r0, ends g2; person 4's
-- replacing row naming only the ended g2 is refused (she may see through
-- g1); the named right does not stand, so neon's judge taking it fails now
def g1 : Act :=
  { id := .picked (.person 1) 5 50, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 50, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some nS5 }],
    standsOn := [nS5] }
def g2 : Act :=
  { id := .picked (.person 1) 5 51, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 51, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some nS5 }],
    standsOn := [nS5] }
def r0 : Act :=
  { id := .picked (.person 1) 5 52, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 52, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some nS5 }],
    standsOn := [nS5] }
def endG2 : Act :=
  { id := .picked (.person 1) 5 53, sender := pers 1, place := .part 5, stamp := { base := 4 },
    ends := [⟨.picked (.person 1) 5 51, 0⟩], standsOn := [nS5] }
def lG : Line := [g1, g2, r0, endG2].foldl (Line.step Table.v5 nB) nL
def repOnDeadSee : Act :=
  { id := .picked (.person 4) 5 54, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 54, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 2)), slot := some (1, 1),
                 src := some ⟨.picked (.person 1) 5 50, 0⟩,
                 replaces := some ⟨.picked (.person 1) 5 52, 0⟩ }],
    standsOn := [⟨.picked (.person 1) 5 51, 0⟩] }
#guard lG.verdicts == List.replicate 5 .taken
#guard maySee lG.state (.person 4) (.part 5) &&
  !stands lG.state.started lG.state.ended ⟨.picked (.person 1) 5 51, 0⟩
#guard judge Table.v5 nB lG.state repOnDeadSee == .refused .live

-- anActHasOnePlace (W10): a sign-in way at the policy, sent in lane 5, is
-- refused (neon's line took it); the point kept is read from its own place
def policyActInLane : Act :=
  { id := .picked (.person 1) 5 60, sender := pers 1, place := .policy, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 60, 0⟩, kind := .signInWay, holder := .person 1,
                 payload := .body (.num 99) }] }
#guard nL.state.line != .base &&
  (nL.step Table.v5 nB policyActInLane).verdicts == [.taken, .refused .backed]
#guard ((nL.step Table.v5 nB policyActInLane).record.getLast?.map (·.point)).any (fun p =>
  p == policyActInLane.stamp.later (reachedOf nL.state .policy) || p == policyActInLane.stamp)

end Machine.LawsPairs.G5N
