import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## B. Judging -/

-- theBaseJudgesAnActByItsNewestPolicy: way 8 is ended at the base's fourth
-- point. B's act through way 8, stamped with point 0, is judged by the policy
-- the base holds when it arrives: refused. Before the end it is taken.
-- (fourth pass, law 7: the two voices make no point)
#guard (runBase .v3 aBase3 (passBase endWay)).2.length == 2
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1 ==
  (runBase .v3 aBase3 (passBase endWay)).1.step .v3
    [policyOf (runBase .v3 aBase3 (passBase endWay)).1.state] (late.atBasePoint 2)
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1.verdicts.getLast? == some (R .backed)
#guard base3 [late] == [T]

-- anActComesThroughALiveSignInWay: way 9 is no way; way 8 is ended at point 1
#guard verdicts .v3 b0 lane3 [aRow, rowIn 502 (me 1 9) 5 101 2] == [T, R .backed]
#guard verdicts .v3 [pol0, { pol0 with ways := [7] }] lane3
  [rowIn 502 (me 1 8) 5 101 2, rowIn 503 (me 1 8) 5 101 3 1 { base := 1 }] == [T, R .backed]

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

end Machine.LawsPairs
