import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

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
#guard (verdicts .v3 b0 lane3 (histI (os3 2) ++ [erI [421, 422]])).getLast? == some (R .backed)
#guard (stateOf (histI osKeepI)).wellMade == true

end Machine.LawsPairs
