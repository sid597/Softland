import Machine.LawsDefs
import Machine.Laws.F_Identity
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


/-! ### Run 3: the statements mended or added -/

-- anActOnHerKeysIsSigned: B's revoking of her key 12 is taken signed with it
-- and refused unsigned; A's further key is refused unsigned and taken signed;
-- D's first key needs no signature
#guard base3 [dropKeyS] == [T] && base3 [dropKey] == [R .backed]
#guard base3 [addKey 651 1 55] == [R .backed] && base3 [addKey 651 1 55 (some 11)] == [T]
#guard base3 [addKey 650 4 44] == [T]

-- anActOnAPartOrThePolicyIsUnsigned, beyond parts and the policy: on the fixed
-- path of a lane with signatures off, and a right to make lanes in D's record,
-- any key or none gets one verdict
#guard [none, some 11, some 99].map (fun k => verdicts .v3 b0 lane3 [here 712 1 101 {} 7 k]) ==
  [[T], [T], [T]]
#guard [none, some 11, some 99].map (fun k =>
  base3 [addKey 650 4 44, { giveMaker with sender := { giveMaker.sender with key := k } }]) ==
  [[T, T], [T, T], [T, T]]

-- anOwnerCountsOnce, on the judge: voices of A and B close the lane; two of
-- A's, signed with two keys, do not, and neither does one of them
#guard verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 2 102 (cl []) (some 100), cl [811, 812]] ==
  [T, T, T]
#guard verdicts .v3 bTwoKeys lane3s
  [voice 811 1 101 (cl []) (some 100) (some 11), voice 812 1 101 (cl []) (some 100) (some 19),
   cl [811, 812]] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 [voice 811 1 101 (cl []) (some 100), cl [811]] == [T, R .backed]

/-- Person `p` says that agent `n` is hers (law 60), sent by `s`, in the
record of `at`. -/
def agentIsHers (id : Id) (p : Nat) (n : AgentId) (s : Sender := me p) (at_ : Nat := p) : Act :=
  { id := own s id, sender := s, place := .person at_,
    starts := [{ id := id, kind := .agentOf, holder := .agent n, payload := .body .none }] }

-- onlyAPersonSaysWhoseAgentIsHers: A says agent 9 is hers; B cannot say it
-- for her; only A ends it
#guard base3 [agentIsHers 670 1 9] == [T]
#guard base3 [agentIsHers 670 1 9 (me 2)] != [T]
-- anAgentIsOnePersonsAgent, false on the frozen core (the arbiter of run 3):
-- B also keeps that agent 9 is hers, in her own record; both acts are taken,
-- and the base's policy, which held no agent, then holds two persons for it
#guard base3 [agentIsHers 670 1 9, agentIsHers 672 2 9 (me 2) 2] == [T, T]
#guard (policyOf aBase3).agents == [] && aBase3.sound
#guard let ag := (policyOf (runBase .v3 aBase3
    [agentIsHers 670 1 9, agentIsHers 672 2 9 (me 2) 2]).1.state).agents
  ag.contains (9, 1) && ag.contains (9, 2)
#guard base3 [agentIsHers 670 1 9, endOf 671 (me 1) (.person 1) [670]] == [T, T]
#guard base3 [agentIsHers 670 1 9, endOf 671 (me 2) (.person 1) [670]] == [T, R .backed]

-- theBasesRecordIsItsLinesPolicy, law 60: the fact enters the base's record
-- at the point of the act that keeps it, and leaves it when she ends it
#guard ((runBase .v3 aBase3 [agentIsHers 670 1 9]).2.getLast?.map (·.agents)) == some [(9, 1)]
-- (after the break) a point only for a taken act that changed the policy or a
-- person's record: a refused act adds none; and a later act keeps every point
#guard (runBase .v3 aBase3 [dropKey]).2.length == 1 &&
  (runBase .v3 aBase3 [dropKeyS]).2.length == 2
#guard (runBase .v3 aBase3 [agentIsHers 670 1 9]).2.isPrefixOf
  (runBase .v3 aBase3 [agentIsHers 670 1 9, endOf 671 (me 1) (.person 1) [670]]).2
#guard (runBase .v3 aBase3 [agentIsHers 670 1 9]).1.state.sound
-- (after the prover) the hypotheses hold: the base's first state is placed,
-- and a lane made from its empty line is reached
-- (after neon) anOwnerCountsOnce: the close citing A's voice first and B's
-- after is taken; citing only the first of A's two voices is refused, as
-- citing both is
#guard verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 2 102 (cl []) (some 100), cl [811, 812]] ==
  verdicts .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 2 102 (cl []) (some 100), cl [811, 812, 811]]
-- (after neon) onlyAPersonAddsAKeyForHerself: A, who holds key 11, adds a
-- further key only signed; the leave is for one who holds none
#guard base3 [addKey 651 1 55] == [R .backed]
#guard Machine.Laws.placedStart aBase3 && aBase3.sound
-- (after the second prover) the lane of the anOwnerCountsOnce pairs is sound
-- before and after the close
#guard lane3.sound && (run .v3 b0 lane3
  [voice 811 1 101 (cl []) (some 100), voice 812 2 102 (cl []) (some 100), cl [811, 812]]).state.sound
#guard verdicts .v3 b0 {} [make 10 (me 1) 1 false] == [T]
-- in the base, out of a placed start, a global rule by T with any key: one verdict
#guard [none, some 11, some 99].map (fun k =>
  base3 (passBase (fun v => { setRule 602 (me 1) v with sender := me 1 7 k }))) ==
  [[T, T, T], [T, T, T], [T, T, T]]
#guard ((runBase .v3 aBase3
  [agentIsHers 670 1 9, endOf 671 (me 1) (.person 1) [670]]).2.getLast?.map (·.agents)) ==
  some []

-- everyKindSitsWhereTheTableSays: the fact on a part, and a key in a lane,
-- are refused
#guard base3 [{ agentIsHers 670 1 9 with place := .part 1 }] == [R .code]
#guard verdicts .v3 b0 lane3 [addKey 650 4 44] != [T]
#guard verdicts .v3 b0 lane3 [agentIsHers 670 1 9] != [T]

/-- D holds see and write on part 5 from A, without the right to give. -/
def gNoGive := give 301 (me 1) 101 (.person 4) ⟨5, true, true, false⟩
/-- D lends see and write to agent 9. -/
def lendTo9 := lend 302 (me 4) 301 (.agent 9) ⟨5, true, true, false⟩

-- aLendToAnAgentNotHersNeedsTheRightToGive: with nothing kept, or with agent 9
-- kept as A's, D's lend without the right to give is refused; with it kept as
-- D's, it is taken; with the right to give, it is taken anyway
#guard verdicts .v3 b0 lane3 [gNoGive, lendTo9] == [T, R .backed]
#guard verdicts .v3 [{ pol0 with agents := [(9, 1)] }] lane3 [gNoGive, lendTo9] == [T, R .backed]
#guard verdicts .v3 [{ pol0 with agents := [(9, 4)] }] lane3 [gNoGive, lendTo9] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, lendTo9] == [T, T]
-- (after neon) the lend stands on 301, which D holds; standing on nothing it
-- is refused even with the right to give
#guard lendTo9.standsOn == [301]
#guard verdicts .v3 b0 lane3 [g1, { lendTo9 with standsOn := [] }] != [T, T]

-- onlyAPersonAddsAKeyForHerself: A cannot add a key for D; D's first key is
-- hers to add; once B has revoked her only key she cannot add one alone
#guard base3 [{ addKey 650 4 44 with sender := me 1 7 (some 11), id := own (me 1) 650 }] ==
  [R .backed]
#guard base3 [addKey 650 4 44] == [T]
#guard base3 [dropKeyS, addKey 653 2 66] == [T, R .backed]

end Machine.LawsPairs
