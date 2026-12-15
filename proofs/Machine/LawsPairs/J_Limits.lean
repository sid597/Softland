import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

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

end Machine.LawsPairs
