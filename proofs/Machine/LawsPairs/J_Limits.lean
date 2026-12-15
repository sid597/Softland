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

-- aSettingAboveTheCapIsKept, the table: one owner starts a limit, at level 1
#guard decide ((Table.v3.entry .limit).startedBy = .oneOwner)
#guard decide ((Table.v3.entry .limit).level = .is 1)

-- aSettingAboveTheCapIsKept, taken: a limit of 9 under a cap of 1, and under
-- a cap of 0, is taken by one owner and kept as 9; the cap is what holds
#guard verdicts .v3 bCap lane3 [bigLimit] == [T]
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3 [bigLimit] == [T]
#guard (run .v3 bCap lane3 [bigLimit]).state.limitOf (.part 5) == some 9
#guard (run .v3 [{ pol0 with cap := some 0 }] lane3 [bigLimit]).state.limitOf (.part 5) == some 9
#guard (viewOf .v3 (run .v3 bCap lane3 [bigLimit]).state g1).limit == some 9
#guard verdicts .v3 bCap lane3 [bigLimit, g1, g4] == [T, T, R .limit]
-- the hypotheses hold together: only limits started, the last one's number is
-- 9, taken; a second limit takes the place of the first
#guard bigLimit.starts.all (·.kind == .limit) &&
  bigLimit.starts.getLast?.map (·.payload) == some (.body (.num 9))
#guard (run .v3 bCap lane3 [limit2, control 342 (me 1) 101 5 .limit (.num 9)]).state.limitOf (.part 5)
  == some 9
-- refused: D, who holds no ownership, sets the same limit; nothing is kept
def dLimit : Act := control 341 (me 4) 101 5 .limit (.num 9)
#guard (verdicts .v3 bCap lane3 [dLimit]).all (· != T)
#guard (run .v3 bCap lane3 [dLimit]).state.limitOf (.part 5) == none

-- aSettingAboveTheCapIsKept, kept until replaced: after the limit of 9, a
-- row and an act that starts nothing in part 5, and a limit of 0 in part 6,
-- leave 9 in part 5; a later limit of 2 in part 5 replaces it
def idle5 : Act := { aRow with id := own (me 1) 345, starts := [] }
#guard (run .v3 bCap (step .v3 bCap lane3 bigLimit).1
  [aRow, idle5, control 343 (me 1) 101 6 .limit (.num 0)]).state.limitOf (.part 5) == some 9
#guard (run .v3 bCap (step .v3 bCap lane3 bigLimit).1
  [control 344 (me 1) 101 5 .limit (.num 2)]).state.limitOf (.part 5) == some 2
-- aSettingAboveTheCapIsKept, taken: the witness for a cap c and a number n
-- above it is owner 1's limit in part 5 of lane3
def limitN (n : Nat) : Act := control 340 (me 1) 101 5 .limit (.num n)
def capC (c : Nat) : BaseRecord := [{ pol0 with cap := some c }]
#guard [(0, 1), (1, 9), (5, 100), (99, 100)].all (fun (c, n) =>
  judge .v3 (capC c) lane3 (limitN n) == .taken &&
    (policyFor (capC c) lane3 (limitN n)).cap == some c)
-- ownsLive, by evaluation: owner 1 stands on her live ownership 101
#guard lane3.started.any (fun o => o.kind == .ownership && o.holder == .person 1 &&
  (limitN 9).standsOn.contains o.id && stands lane3.started lane3.ended o.id)

-- theCodeHoldsNoLifetimeTotal: with no limit and no cap, twenty rows of one
-- person into one part are all taken; with a limit of 2 the third is refused
#guard (verdicts .v3 b0 lane3 ((List.range 20).map (fun c => rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c))).all
  (· == T)
#guard verdicts .v3 b0 lane3 (limit2 :: (List.range 3).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, T, R .limit]
-- the lower of the two is in force: a limit of 2 under a cap of 9 refuses the
-- third row; a limit of 9 under a cap of 1 refuses the second
#guard verdicts .v3 [{ pol0 with cap := some 9 }] lane3 (limit2 :: (List.range 3).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, T, R .limit]
#guard verdicts .v3 bCap lane3 (bigLimit :: (List.range 2).map (fun c =>
  rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)) == [T, T, R .limit]
-- the limit is the one that was set last in the act's own place: a limit of 0
-- on part 6 refuses nothing in part 5, and a second limit on part 5 takes the
-- place of the first
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 6 .limit (.num 0), aRow] == [T, T]
#guard (stateOf [limit2]).limitOf (.part 5) == some 2 &&
  (stateOf [limit2]).limitOf (.part 6) == none
-- the code's refusal reads no view: an act over the ceiling is refused in the
-- code's name under an empty view and under one with a count of 1000 and a
-- limit of 0; a row under that view is refused by the limit, not the code
def overCeiling : Act := { aRow with standsOn := List.replicate 16 101 }
def fullView : View := { rows := none, rules := [], limit := some 0, count := 1000 }
def emptyView : View := { rows := none, rules := [], limit := none, count := 0 }
#guard refuser overCeiling emptyView .open pol0 3 Table.v3.code == some .code
#guard refuser overCeiling fullView .open pol0 3 Table.v3.code == some .code
#guard refuser aRow fullView .open pol0 3 Table.v3.code == some .limit
#guard refuser aRow emptyView .open pol0 3 Table.v3.code == none

-- theCodeHoldsNoLifetimeTotal, no total by the judge: the witness for n is
-- n rows of person 1 into part 5 of lane3 under b0; run for 0, 3 and 40
def rowsN (n : Nat) : List Act := (List.range n).map (fun c => rowIn (Id.ofNat (500 + c)) (me 1) 5 101 c)
#guard lane3.limitOf (.part 5) == none && b0.all (·.cap == none)
#guard [0, 3, 40].all (fun n => verdicts .v3 b0 lane3 (rowsN n) == List.replicate n T)
-- the number in force is passed by what was started in the part: with a
-- limit of 2, two rows in part 5 and the third refused
#guard ((stateOf (limit2 :: rowsN 2)).started.filter (·.place == .part 5)).length == 3

end Machine.LawsPairs
