import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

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
-- (fourth pass, the break mended, laws 43, 44): D writes on a right that A
-- lent her. Her rows are counted to her, by the judge as by the record: her
-- third is refused, and A's own row is then taken.
#guard verdicts .v3 b0 lane3 ([limit2, lendW] ++ dFour ++ [rowIn 600 (me 1) 5 101 9]) ==
  [T, T, T, T, R .limit, R .limit, T]
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).countedTo (.person 4) (.part 5) == 2
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).record.map (·.root) ==
  [.person 1, .person 1, .person 4, .person 4, .person 4, .person 4]
-- (fourth pass, the break mended): an agent that stands on rights from two
-- lenders, with no fact of whose it is, is held against the first and its
-- rows are counted to the first
#guard verdicts .v3 b0 lane3
  ([limit2, lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩,
    lend 321 (me 2) 102 (.agent 9) ⟨5, false, true, false⟩] ++
   [1, 2, 3, 4].map (fun c =>
     { rowIn (500 + c) (agent 9) 5 321 c with standsOn := [320, 321] })) ==
  [T, T, T, T, R .limit, R .limit, R .limit]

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

end Machine.LawsPairs
