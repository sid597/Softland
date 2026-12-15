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

end Machine.LawsPairs
