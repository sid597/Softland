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
-- edition 4 (D13), law 59: an item of another's record she may not name is
-- refused as an id that is not there, `.live`
#guard base3 [agentIsHers 670 1 9, endOf 671 (me 2) (.person 1) [670]] == [T, R .live]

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
#guard aBase3.sound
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

/-! ### Run 4: the pairs on reached lines

Every history runs from a deploy (`Machine/Reached.lean`); `ok t h` is the
Bool half of `ReachedWhole`. Ids are written as `Table.v5` makes them
(`⟨act id, index⟩`). Person 1 owns the base (seat 101) and holds key 11;
persons 2 and 4 have signed in and hold no key; agent ⟨4, 9⟩ is made from
person 4. The older guards above stay on `Table.v3`. -/

namespace Machine.LawsPairs.F4

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def sgn (n k : Nat) : Sender := { who := .person n, verifier := 7, key := some k }

def fD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 2)] }

def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of lane 5, one ownership for `owner`, signatures as `sig`,
stamped at base point `bp`. -/
def mk (s : Sender) (v owner : Nat) (sig : Bool := false) (bp : Nat := 0) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed, stamp := { base := bp },
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1,
                                             signatures := sig }),
                 slot := some (0, 0) }] }
/-- Person 1's ownership of lane 5, made by `mk (pers 1) 10 1`. -/
def S : Id := mid (pers 1) 10 1

def addKey (s : Sender) (p v k : Nat) : Act :=
  { id := aid s v, sender := s, place := .person p,
    starts := [{ id := mid s v, kind := .key, holder := .person p, payload := .body (.num k) }] }
def hersBy (s : Sender) (p v : Nat) (n : AgentId) : Act :=
  { id := aid s v, sender := s, place := .person p,
    starts := [{ id := mid s v, kind := .agentOf, holder := .agent n, payload := .body .none }] }
def endIn (s : Sender) (v : Nat) (pl : Place) (ends : List Id) (on : List Id := []) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := on }
def row (s : Sender) (v : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some src }], standsOn := [src] }
def giveR (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def lendR (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) (bp : Nat := 0) : Act :=
  { id := aid s v, sender := s, place := .part r.part, stamp := { base := bp },
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }

def wOf (t : Table) (h : List Arrival) : Whole := Whole.run t (Whole.begin fD [5]) h
def ok (t : Table) (h : List Arrival) : Bool := fD.ok && Whole.pointsExist t (Whole.begin fD [5]) h
def laneOf (t : Table) (h : List Arrival) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def baseOf (t : Table) (h : List Arrival) : Line × BaseRecord := (wOf t h).base
def lv (t : Table) (h : List Arrival) : List Verdict := (laneOf t h).verdicts
def bv (t : Table) (h : List Arrival) : List Verdict := (baseOf t h).1.verdicts

def v5 : Table := Table.v5
def A9 : AgentId := ⟨4, 9⟩

#guard fD.ok

-- everyActOnTheFixedPathIsSigned: the act that makes a lane with signatures
-- on is refused unsigned and with a key the base does not hold for her, and
-- taken signed with key 11; the hypotheses hold together on the taken one
#guard ok v5 [.lane 5 (mk (sgn 1 11) 10 1 true)] &&
  lv v5 [.lane 5 (mk (sgn 1 11) 10 1 true)] == [.taken]
#guard lv v5 [.lane 5 (mk (pers 1) 10 1 true)] != [.taken] &&
  lv v5 [.lane 5 (mk (sgn 1 99) 10 1 true)] != [.taken]
#guard unmade ({} : State).started && (statesOf (mk (sgn 1 11) 10 1 true)).any (·.signatures)

-- anActOnHerKeysIsSigned: person 1, who holds key 11, adds key 55 only
-- signed; person 4's first key needs no signature
#guard ok v5 [.base (addKey (sgn 1 11) 1 651 55)] &&
  bv v5 [.base (addKey (sgn 1 11) 1 651 55)] == [.taken]
#guard bv v5 [.base (addKey (pers 1) 1 651 55)] != [.taken]
#guard bv v5 [.base (addKey (pers 4) 4 650 44)] == [.taken]

-- anActOnAPartOrThePolicyIsUnsigned: in a lane with signatures off, a row
-- with no key, her key or a key that is not hers is taken; a row standing on
-- nothing of hers is refused with each; in the base, a right to make lanes in
-- person 4's record by T gets one verdict with any key
#guard [none, some 11, some 99].all fun k =>
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 (row { pers 1 with key := k } 20 S)]
  ok v5 h && lv v5 h == [.taken, .taken]
#guard [none, some 11, some 99].all fun k =>
  lv v5 [.lane 5 (mk (pers 1) 10 1), .lane 5 (row { pers 2 with key := k } 20 S)] ==
    [.taken, .refused .live] ||
  lv v5 [.lane 5 (mk (pers 1) 10 1), .lane 5 (row { pers 2 with key := k } 20 S)] ==
    [.taken, .refused .backed]
#guard ([none, some 11, some 99].map fun k =>
  bv v5 [.base { ReachedExamples.giveMaker with sender := { ReachedExamples.giveMaker.sender with key := k } }])
  == [[.taken], [.taken], [.taken]]

-- severalKeysAreOneVoice: once the base holds keys 11 and 55 for person 1,
-- either signs the making of a lane with signatures on; key 99 does not
#guard [11, 55].all fun k =>
  let h := [.base (addKey (sgn 1 11) 1 651 55), .lane 5 (mk (sgn 1 k) 10 1 true 1)]
  ok v5 h && lv v5 h == [.taken]
#guard lv v5 [.base (addKey (sgn 1 11) 1 651 55), .lane 5 (mk (sgn 1 99) 10 1 true 1)] != [.taken]

-- anOwnerCountsOnce, its first half: owner 1 twice is owner 1
#guard !(Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [1, 1]
#guard (Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [2, 1, 1]
#guard (Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [1, 2] ==
  (Family.weighted [(1, 1), (2, 1), (3, 1)] 2).wins [2, 1, 2]

/-- Person 1 adds key 55 (point 1), then revokes it, signed with 11 (point 2). -/
def hRevoke : List Arrival :=
  [.base (addKey (sgn 1 11) 1 651 55), .base (endIn (sgn 1 11) 652 (.person 1) [mid (pers 1) 651])]

-- aRevokedKeyStopsWorkingWithinTheDoorsLag: the base holds key 55 at point 1
-- and no more at point 2; a lane made with it, stamped at point 2, is refused;
-- a door one point behind (stamped at 1) still lets it through
#guard ok v5 hRevoke && bv v5 hRevoke == [.taken, .taken] && (baseOf v5 hRevoke).2.length == 3 &&
  ((baseOf v5 hRevoke).2.at 1).keys.contains (1, 55) &&
  !((baseOf v5 hRevoke).2.at 2).keys.contains (1, 55)
#guard lv v5 (hRevoke ++ [.lane 5 (mk (sgn 1 55) 10 1 true 2)]) != [.taken]
#guard ok v5 (hRevoke ++ [.lane 5 (mk (sgn 1 55) 10 1 true 1)]) &&
  lv v5 (hRevoke ++ [.lane 5 (mk (sgn 1 55) 10 1 true 1)]) == [.taken]

-- theBasesRecordIsItsLinesPolicy: at each reached base the newest point is
-- the line's policy; a refused act adds no point; the next act keeps every
-- point; the fact of agent ⟨4, 9⟩ enters and leaves with her acts
#guard [hRevoke, [.base (addKey (pers 1) 1 651 55)], [.base (hersBy (pers 4) 4 670 A9)]].all fun h =>
  ok v5 h && (baseOf v5 h).2.getLast? == some (policyOf (baseOf v5 h).1.state)
#guard (baseOf v5 [.base (addKey (pers 1) 1 651 55)]).2.length == 1
#guard (baseOf v5 hRevoke).2.isPrefixOf (baseStep v5 (baseOf v5 hRevoke) (addKey (pers 4) 4 650 44)).2
#guard (policyOf (baseOf v5 [.base (hersBy (pers 4) 4 670 A9)]).1.state).agents == [(A9, 4)]
#guard (policyOf (baseOf v5 [.base (hersBy (pers 4) 4 670 A9),
  .base (endIn (pers 4) 671 (.person 4) [mid (pers 4) 670])]).1.state).agents == []

-- everyKindSitsWhereTheTableSays: a key on a part, and the fact of an agent
-- on a part, are refused; person 4's lend of her right to make lanes to her
-- agent is taken in her record, where the right it is lent from sits
#guard bv v5 [.base { addKey (pers 4) 4 650 44 with place := .part 1 }] != [.taken]
#guard bv v5 [.base { hersBy (pers 4) 4 670 A9 with place := .part 1 }] != [.taken]
#guard
  let h := [.base ReachedExamples.giveMaker, .base ReachedExamples.hers, .base ReachedExamples.lendMaker]
  let st := (baseOf v5 h).1.state.started
  ok v5 h && bv v5 h == [.taken, .taken, .taken] &&
    st.any (fun it => it.kind == .lent && it.place == .person 4 &&
      st.any (fun m => some m.id == it.src && m.place == it.place))
-- a lend of a right sits on the part its source sits on
#guard
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 (giveR (pers 1) 20 S (.person 4) ⟨5, true, true, true⟩),
    .lane 5 (lendR (pers 4) 21 (mid (pers 1) 20) (.agent A9) ⟨5, true, false, false⟩)]
  ok v5 h && lv v5 h == [.taken, .taken, .taken] &&
    (find (laneOf v5 h).state.started (mid (pers 4) 21)).any (·.place == .part 5)
-- second mend, the breaker's history (`R4F.everyKindSitsWhereTheTableSays_false`):
-- person 1 lends see and write on part 5 to agent ⟨1, 9⟩ from her ownership S.
-- It is taken on part 5 while S sits on the fixed path, so "where its source
-- sits" fails of it and the statement now asks only "on a part" of a lend of a
-- right; the same lend on the fixed path is refused
#guard
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 (lendR (pers 1) 30 S (.agent ⟨1, 9⟩) ⟨5, true, true, false⟩)]
  let st := (laneOf v5 h).state.started
  ok v5 h && lv v5 h == [.taken, .taken] &&
    (find st (mid (pers 1) 30)).any (·.place == .part 5) &&
    (find st S).any (·.place == .fixed)
#guard
  let v := lv v5 [.lane 5 (mk (pers 1) 10 1),
    .lane 5 { lendR (pers 1) 30 S (.agent ⟨1, 9⟩) ⟨5, true, true, false⟩ with place := .fixed }]
  v.head? == some .taken && v.length == 2 && v.getLast? != some .taken

-- noRightReachesThePolicyOrAPersonsRecord: no ownership gives a right on the
-- policy or a person's record; a lend of a right carries one, a lend of the
-- right to make lanes does not; the right to make lanes given in person 4's
-- record stands on the ownership 101, not on a right, and without it is refused
#guard rightOn (Item.ownership ⟨101, 1, 1⟩) .policy == none &&
  rightOn (Item.ownership ⟨101, 1, 1⟩) (.person 2) == none
#guard
  let h := [.base ReachedExamples.giveMaker, .base ReachedExamples.hers, .base ReachedExamples.lendMaker]
  ((baseOf v5 h).1.state.started.filter (·.kind == .lent)).all (fun it => !Laws.carriesARight it)
#guard bv v5 [.base ReachedExamples.giveMaker] == [.taken] &&
  bv v5 [.base { ReachedExamples.giveMaker with standsOn := [] }] != [.taken]

-- onlyAPersonAddsAKeyForHerself: person 1, signed, cannot add a key for
-- person 4; person 4 adds her own first key
#guard bv v5 [.base { addKey (sgn 1 11) 4 650 44 with place := .person 4 }] != [.taken]
#guard ok v5 [.base (addKey (pers 4) 4 650 44)] && bv v5 [.base (addKey (pers 4) 4 650 44)] == [.taken]

-- onlyAPersonSaysWhoseAgentIsHers: person 4 records agent ⟨4, 9⟩; person 1
-- recording it in her own record is refused where ids are made (and taken
-- under Table.v3, where they are not); only person 4 ends it
#guard ok v5 [.base (hersBy (pers 4) 4 670 A9)] && bv v5 [.base (hersBy (pers 4) 4 670 A9)] == [.taken]
#guard bv v5 [.base (hersBy (pers 1) 1 670 A9)] != [.taken] &&
  bv Table.v3 [.base (hersBy (pers 1) 1 670 A9)] == [.taken]
#guard bv v5 [.base (hersBy (pers 4) 4 670 A9), .base (endIn (pers 4) 671 (.person 4) [mid (pers 4) 670])] ==
  [.taken, .taken]
#guard bv v5 [.base (hersBy (pers 4) 4 670 A9), .base (endIn (pers 2) 671 (.person 4) [mid (pers 4) 670])] !=
  [.taken, .taken]

-- anAgentIsOnePersonsAgent: person 2's record of agent ⟨4, 9⟩ is refused
-- under Table.v5, and the policy holds one person for it, the one its id is
-- made from; under Table.v3 both are taken (run 3's fault)
#guard
  let h := [.base (hersBy (pers 4) 4 670 A9), .base (hersBy (pers 2) 2 672 A9)]
  ok v5 h && bv v5 h == [.taken, .refused .code] ||
    (bv v5 h).head? == some .taken && (bv v5 h).getLast? != some .taken
#guard (policyOf (baseOf v5 [.base (hersBy (pers 4) 4 670 A9), .base (hersBy (pers 2) 2 672 A9)]).1.state).agents ==
  [(A9, 4)]
#guard bv Table.v3 [.base (hersBy (pers 4) 4 670 A9), .base (hersBy (pers 2) 2 672 A9)] == [.taken, .taken]

-- aLendToAnAgentNotHersNeedsTheRightToGive: person 4 holds see and write on
-- part 5 without the right to give. With nothing kept for agent ⟨4, 9⟩ her
-- lend to it is refused, though its id is made from her; once the base keeps
-- it as hers (point 1), the lend is taken; with the right to give it is taken
-- anyway
def gNoGive : Act := giveR (pers 1) 20 S (.person 4) ⟨5, true, true, false⟩
def gGive : Act := giveR (pers 1) 20 S (.person 4) ⟨5, true, true, true⟩
def lend9 (bp : Nat := 0) : Act := lendR (pers 4) 21 (mid (pers 1) 20) (.agent A9) ⟨5, true, true, false⟩ bp
#guard
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 gNoGive, .lane 5 (lend9)]
  ok v5 h && lv v5 h != [.taken, .taken, .taken] && (lv v5 h).take 2 == [.taken, .taken]
#guard
  let h := [.base (hersBy (pers 4) 4 670 A9), .lane 5 (mk (pers 1) 10 1), .lane 5 gNoGive, .lane 5 (lend9 1)]
  ok v5 h && lv v5 h == [.taken, .taken, .taken]
#guard
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 gGive, .lane 5 (lend9)]
  ok v5 h && lv v5 h == [.taken, .taken, .taken]

/-! ### After neon (check-neon-3, breaks 2, 3 and 14) -/

/-- Person `p` starts two keys, 41 and 42, in one act in her own record. -/
def twoKeys (s : Sender) (p v : Nat) : Act :=
  { id := aid s v, sender := s, place := .person p,
    starts := [{ id := mid s v, kind := .key, holder := .person p, payload := .body (.num 41) },
               { id := mid s v 1, kind := .key, holder := .person p, payload := .body (.num 42) }] }
/-- The entry the deploy keeps in person 4's record (`fD.persons`, 97). -/
def rec4 : Id := ⟨.picked .system 0 97, 0⟩
/-- Person 4 starts key 41 and, in the same act, ends her record's entry 97. -/
def keyAndEnd (s : Sender) (v : Nat) : Act :=
  { addKey s 4 v 41 with ends := [rec4] }

-- anActOnHerKeysIsSigned and onlyAPersonAddsAKeyForHerself, neon's history
-- (breaks 2 and 3): person 4 holds no key. Her first key alone is taken
-- unsigned; two keys in one act, unsigned, are refused, the second being a
-- further key; and a first key that ends her entry 97 beside it is refused
-- unsigned, though the same act without the end is taken
#guard (baseOf v5 []).1.state.started.any (·.id == rec4) &&
  !(baseOf v5 []).1.state.started.any (fun it => it.kind == .key && it.holder == .person 4)
#guard ok v5 [.base (addKey (pers 4) 4 640 41)] && bv v5 [.base (addKey (pers 4) 4 640 41)] == [.taken]
#guard ok v5 [.base (twoKeys (pers 4) 4 640)] &&
  bv v5 [.base (twoKeys (pers 4) 4 640)] == [.refused .backed]
#guard ok v5 [.base (keyAndEnd (pers 4) 645)] &&
  bv v5 [.base (keyAndEnd (pers 4) 645)] == [.refused .backed]
-- person 1, who holds key 11, starts two keys signed with it: taken
#guard ok v5 [.base (twoKeys (sgn 1 11) 1 640)] && bv v5 [.base (twoKeys (sgn 1 11) 1 640)] == [.taken]

/-- Owner 1 narrows person 4's right on part 5 (`gGive`) to see alone, in an
act placed on part `n`. -/
def narrowAt (n : Nat) : Act :=
  { id := aid (pers 1) 25, sender := pers 1, place := .part n,
    starts := [{ id := mid (pers 1) 25, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨.part 5, true, false, false⟩),
                 src := some (mid (pers 1) 20) }],
    standsOn := [S] }

-- everyKindSitsWhereTheTableSays, neon's history (break 14): the narrowing of
-- a give on part 5 is refused in the code's name on part 6, and taken on
-- part 5, where the give sits
#guard
  let h := [.lane 5 (mk (pers 1) 10 1), .lane 5 gGive]
  ok v5 h && lv v5 h == [.taken, .taken] &&
    (find (laneOf v5 h).state.started (mid (pers 1) 20)).any (·.place == .part 5)
#guard lv v5 [.lane 5 (mk (pers 1) 10 1), .lane 5 gGive, .lane 5 (narrowAt 6)] ==
  [.taken, .taken, .refused .code]
#guard ok v5 [.lane 5 (mk (pers 1) 10 1), .lane 5 gGive, .lane 5 (narrowAt 5)] &&
  lv v5 [.lane 5 (mk (pers 1) 10 1), .lane 5 gGive, .lane 5 (narrowAt 5)] ==
  [.taken, .taken, .taken]

/-- The base's owners (person 1 alone, T 1) give person `p` leave to add a
new first key, in the record of `at_`, by T: on the base's owner state 100 and
person 1's voice for it. -/
def leaveIn (p at_ : Nat) : Act :=
  { id := aid (pers 1) 660, sender := sgn 1 11, place := .person at_,
    starts := [{ id := mid (pers 1) 660, kind := .keyLeave, holder := .person p,
                 payload := .body .none }],
    standsOn := [100, mid (pers 1) 659] }
/-- Person 1's voice, on seat 101, for `target`. -/
def voiceB (target : Act) : Act :=
  { id := aid (pers 1) 659, sender := sgn 1 11, place := .fixed,
    starts := [{ id := mid (pers 1) 659, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf target)) (some 100), src := some 101,
                 hangs := true }], standsOn := [101] }

-- the owners' leave for person 4 sits in her record: on her voice, in person
-- 2's record it is refused in the code's name, in hers it is taken
#guard ok v5 [.base (voiceB (leaveIn 4 2)), .base (leaveIn 4 2)] &&
  bv v5 [.base (voiceB (leaveIn 4 2)), .base (leaveIn 4 2)] == [.taken, .refused .code]
#guard ok v5 [.base (voiceB (leaveIn 4 4)), .base (leaveIn 4 4)] &&
  bv v5 [.base (voiceB (leaveIn 4 4)), .base (leaveIn 4 4)] == [.taken, .taken]

end Machine.LawsPairs.F4
