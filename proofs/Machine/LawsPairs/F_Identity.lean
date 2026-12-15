import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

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
-- (fourth pass, law 7: a point for each act that changed the policy or a
-- person's record; law 32: the revoking is signed)
#guard (runBase .v3 aBase3 [dropKeyS, dropKeyS]).2.length == 2 &&
  (runBase .v3 aBase3 [dropKeyS]).2.at 1 == policyOf (runBase .v3 aBase3 [dropKeyS]).1.state
#guard (rec1.at 0).keys.contains (2, 12) && !(rec1.at 1).keys.contains (2, 12) &&
  (rec1.at 1).keys.contains (1, 11)
#guard base3 [revokeB [101]] == [R .backed] &&
  ((runBase .v3 aBase3 [revokeB [101]]).2.at 1).keys.contains (2, 12)
#guard ((runBase .v3 aBase3 (passBase endWay)).2.map (fun pol => pol.ways.contains 8)) ==
  [true, false]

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

end Machine.LawsPairs
