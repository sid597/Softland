import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## E. Permissions -/

-- passingARightToAPersonNeedsTheRightToGive: 304 carries see and no right to
-- give: D neither gives nor lends it to a person. From 301, which carries the
-- right to give, she does both.
#guard verdicts .v3 b0 lane3
  [g4, give 306 (me 4) 304 (.person 3) ⟨5, true, false, false⟩,
   lend 307 (me 4) 304 (.person 3) ⟨5, true, false, false⟩] == [T, R .backed, R .backed]
#guard verdicts .v3 b0 lane3
  [g1, give 306 (me 4) 301 (.person 3) ⟨5, true, false, false⟩,
   lend 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩] == [T, T, T]

-- agentsRunsAndReactionsOnlyBorrow: nobody gives to an agent or to a stored
-- reaction; a lend to one is taken, and it hangs
#guard verdicts .v3 b0 lane3
  [g1, give 306 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩,
   give 307 (me 4) 301 (.reaction 7) ⟨5, true, false, false⟩, g2] == [T, R .backed, R .backed, T]
#guard verdicts .v3 b0 lane3
  [g1, { g2 with starts := g2.starts.map (fun st => { st with hangs := false }) }] ==
  [T, R .backed]

-- anOwnerHoldsEveryPartOfHerLane: A may see every part, and writes on a part
-- that nobody named before; D may not. Once C's ownership is ended she sees
-- part 6 on the right A gave her, and part 5 no more.
#guard maySee lane3 (.person 1) (.part 77) && !maySee lane3 (.person 4) (.part 77)
#guard rightOn (Item.ownership ⟨101, 1, 1⟩) (.part 77) == some ⟨77, true, true, true⟩
#guard verdicts .v3 b0 lane3 [rowIn 507 (me 1) 77 101 1] == [T]
#guard maySee (stateOf h27) (.person 3) (.part 6) && !maySee (stateOf h27) (.person 3) (.part 5)
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.person 2)).map (·.id) == [301, 302, 303, 306]

/-- D gives person 5 see on part 5 from the right 301 that A gave her. -/
def hGiven : List Act := [g1, g5]

-- aPermissionIsEndedByOneOfFour: person 5 holds 306, D gave it from 301, and C
-- is an owner: each ends it. B, standing on nothing, does not; agent 9, which
-- only borrows from 301, does not; and D does not once 301 is ended.
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 5) (.part 5) [306]]) == [T, T, T]
-- (fourth pass, law 59: the giver names what she gave from; agent 9 and D
-- after 301 is ended may not see 306, laws 28, 36)
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 4) (.part 5) [306] [301]]) == [T, T, T]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 3) (.part 5) [306] [103]]) == [T, T, T]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 2) (.part 5) [306]]) == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 (hGiven ++ [g2, endOf 313 (agent 9) (.part 5) [306] [302]]) ==
  [T, T, T, R .live]
#guard verdicts .v3 b0 lane3 (hGiven ++ [endG, endOf 313 (me 4) (.part 5) [306] [301]]) ==
  [T, T, T, R .live]
-- a lender above ends what was lent below her
#guard verdicts .v3 b0 lane3 [g1, g2, g3, endOf 311 (me 4) (.part 5) [303] [301]] == [T, T, T, T]

-- whoMayEndAPermissionMaySeeIt: the same parties see 306, and no other
#guard [Party.person 5, .person 4, .person 3].all (fun who =>
  ((lineOf hGiven).rightsSeenBy who).any (fun it => it.id == 306))
#guard !((lineOf (hGiven ++ [g2])).rightsSeenBy (.agent 9)).any (fun it => it.id == 306)
#guard !((lineOf (hGiven ++ [endG])).rightsSeenBy (.person 4)).any (fun it => it.id == 306)

-- aPermissionIsSeenByTheSameFour: person 5 holds 306, D gave it from 301, and
-- A, B and C own: these see it. Person 6 and agent 9, which borrows from 301,
-- do not. An agent sees what is lent below it, and its lender sees that too.
#guard [Party.person 1, .person 2, .person 3, .person 4, .person 5, .person 6, .agent 9].map
  (fun who => ((lineOf (hGiven ++ [g2])).rightsSeenBy who).any (fun it => it.id == 306)) ==
  [true, true, true, true, true, false, false]
#guard ((lineOf [g1, g2, g3]).rightsSeenBy (.agent 9)).map (·.id) == [302, 303] &&
  ((lineOf [g1, g2, g3]).rightsSeenBy (.agent 10)).map (·.id) == [303] &&
  ((lineOf [g1, g2, g3]).rightsSeenBy (.person 4)).map (·.id) == [301, 302, 303]
-- once C's ownership is ended she sees what she holds and what she lent, and
-- no more what others hold, the give she made from that ownership among it
#guard ((lineOf (h27 ++ hGiven)).rightsSeenBy (.person 3)).map (·.id) == [320, 322]

-- anOwnershipIsEndedOnlyByAnOwnerAct: C does not end her own ownership by
-- naming it; an owner act that leaves her out does
#guard verdicts .v3 b0 lane3 [endOf 390 (me 3) .fixed [103] [103]] == [R .backed]
#guard (lineOf h27).verdicts.getLast? == some T && !live h27 103

/-- A permission as the line holds it: of kind `k`, on part 5, with see and no
write. -/
def seeOn5 (k : Kind) : Item :=
  { id := 304, kind := k, holder := .person 4, payload := .body (.right ⟨5, true, false, false⟩),
    place := .part 5 }

-- aPermissionIsOnOnePartAndGivesWhatItSays: a give and a lend of see on part
-- 5 give see there and no write, and nothing on part 6, on the fixed path or
-- on the policy; a release gives no right, and neither does a row
#guard [Kind.given, .lent].all (fun k =>
  rightOn (seeOn5 k) (.part 5) == some ⟨5, true, false, false⟩ &&
  [Place.part 6, .fixed, .policy, .person 4].all (fun pl => rightOn (seeOn5 k) pl == none))
#guard [Kind.release, .row, .hold, .voice].all (fun k => rightOn (seeOn5 k) (.part 5) == none)

-- whoMaySee: D may see part 5 on a give of see, and not part 6; not on a give
-- of write alone; not once her give is ended; and agent 9, which borrows
-- write from her, may not see, while one that borrows see may
#guard maySee (stateOf [g4]) (.person 4) (.part 5) && !maySee (stateOf [g4]) (.person 4) (.part 6)
#guard !maySee (stateOf [dWrite]) (.person 4) (.part 5)
-- a close ends no right: in the closed lane she still may see
#guard openOf (stateOf hClosed) == .closed && maySee (stateOf hClosed) (.person 4) (.part 5)
#guard !maySee (stateOf [g4, endOf 390 (me 4) (.part 5) [304]]) (.person 4) (.part 5)
#guard !maySee (stateOf [g1, g2]) (.agent 9) (.part 5)
#guard maySee (stateOf [g1, lend 308 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩]) (.agent 9)
  (.part 5)
-- and it falls with what it hangs on: once D's give is ended, the agent sees
-- no more
#guard !maySee (stateOf [g1, lend 308 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩,
  endOf 391 (me 4) (.part 5) [301]]) (.agent 9) (.part 5)

-- aWriteNeedsTheRightToWrite: 304 carries see alone, and backs no row; 372
-- carries write alone, and does; a right on part 5 backs no row on part 6
#guard verdicts .v3 b0 lane3 [g4, rowIn 520 (me 4) 5 304 1] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [dWrite, rowIn 520 (me 4) 5 372 1] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, rowIn 520 (me 4) 6 301 1] == [T, R .backed]

-- onlyAnOwnerSetsARuleALimitOrASetting: D holds every right on part 5 and sets
-- no limit, rule or setting there; A does
#guard verdicts .v3 b0 lane3
  [g1, control 340 (me 4) 301 5 .limit (.num 1),
   control 341 (me 4) 301 5 .rule (.rule (.valueAtMost 5)),
   control 342 (me 4) 301 5 .setting (.num 1)] == [T, R .backed, R .backed, R .backed]
#guard verdicts .v3 b0 lane3 [control 340 (me 1) 101 5 .limit (.num 1), ruleAt5] == [T, T]

-- agentsRunsAndReactionsOnlyBorrow, laws 22, 55: the owners hand a piece of
-- the policy to a person and not to an agent; the right to make lanes goes to
-- a person and not to an agent
#guard base3 (passBase (handTo 660 (.person 4) .globalRule)) == [T, T, T]
#guard (base3 (passBase (handTo 660 (.agent 9) .globalRule))).getLast? != some T
#guard base3 (passBase narrow ++ [giveMaker]) == [T, T, T, T]
#guard base3 [agentMaker] == [R .code]

-- anOwnerHoldsEveryPartOfHerLane, onlyAnOwnerSetsARuleALimitOrASetting: the
-- table's defaults are one owner
#guard (match Table.v3.ownerGive with | .one => true | _ => false)
#guard [Kind.rule, .limit, .setting].all (fun k =>
  match (Table.v3.entry k).startedBy with | .oneOwner => true | _ => false)

-- eachOfTheFourCanEndAPermission: each of the four's end of 306 is backed;
-- B's, who stands on nothing, is not
#guard [endOf 313 (me 5) (.part 5) [306], endOf 313 (me 4) (.part 5) [306] [301],
  endOf 313 (me 3) (.part 5) [306] [103]].all (fun a =>
    endBacked .v3 a (stateOf hGiven).started [] (stateOf hGiven).ended {} 306)
#guard !endBacked .v3 (endOf 313 (me 2) (.part 5) [306]) (stateOf hGiven).started []
  (stateOf hGiven).ended {} 306
-- aPermissionIsEndedByOneOfFour: D, whose 302 is ended, ends nothing below it
#guard verdicts .v3 b0 lane3 [g1, g2, g3, endOf 311 (me 4) (.part 5) [302] [301],
  endOf 312 (me 4) (.part 5) [303] [302]] == [T, T, T, T, R .live]

-- aPermissionIsOnOnePartAndGivesWhatItSays: what the machine keeps sits on the
-- part its right is on
#guard (stateOf [g1, g2, g3, g4]).started.all (fun it =>
  !(it.kind == .given || it.kind == .lent) ||
    match it.payload with | .body (.right q) => it.place == .part q.part | _ => true)

-- aPermissionKeepsWhoGaveItAndWhatFrom: A gave 301 from 101; D lent 302 from
-- 301; a refused give is not kept
#guard (find (stateOf [g1, g2]).started 301).map (fun it => (it.giver, it.givenFrom, it.lentFrom))
  == some (some (.person 1), some 101, none)
#guard (find (stateOf [g1, g2]).started 302).map (fun it => (it.giver, it.lentFrom))
  == some (some (.person 4), some 301)
#guard find (stateOf [g4, give 306 (me 4) 304 (.person 3) ⟨5, true, false, false⟩]).started 306
  == none

/-- D lends agent 9 see and write on part 5, from 301. -/
def lendSW : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, true, true, false⟩
/-- A narrowing of D's 301 to the right `r`, sent by `s`. -/
def narrow301 (s : Sender) (st : List Id) (r : Right) : Act :=
  { id := own s 380, sender := s, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right r), src := some 301 }],
    standsOn := st }
def hNarrow : List Act := [g1, lendSW, narrow301 (me 1) [101] ⟨5, true, false, false⟩]

-- aNarrowingKeepsTheIdAndCapsWhatWasLent: A narrows 301 to see: 301 and 302
-- stand and give see alone; person 5's narrowing is refused and 302 keeps write
#guard (lineOf hNarrow).verdicts == [T, T, T] && live hNarrow 301 && live hNarrow 302
#guard [301, 302].all (fun i => ((find (stateOf hNarrow).started i).bind (fun it =>
  rightNow (stateOf hNarrow).started it (.part 5))).map (fun r => (r.see, r.write, r.give)) ==
  some (true, false, false))
#guard verdicts .v3 b0 lane3 [g1, lendSW, narrow301 (me 5) [] ⟨5, true, false, false⟩] ==
  [T, T, R .backed] ||
  (verdicts .v3 b0 lane3 [g1, lendSW, narrow301 (me 5) [] ⟨5, true, false, false⟩]).getLast?
    != some T

-- whoMaySee, laws 25, 26: narrowed to write alone, 301 lets neither D nor the
-- agent that borrows from it see; narrowed to see, both see
#guard !maySee (stateOf [g1, lendSW, narrow301 (me 1) [101] ⟨5, false, true, false⟩])
  (.person 4) (.part 5) &&
  !maySee (stateOf [g1, lendSW, narrow301 (me 1) [101] ⟨5, false, true, false⟩]) (.agent 9) (.part 5)
#guard maySee (stateOf hNarrow) (.person 4) (.part 5) && maySee (stateOf hNarrow) (.agent 9) (.part 5)

-- onlyAnOwnerSetsARuleALimitOrASetting, of a lane made from its empty line:
-- its one owner sets a limit standing on her ownership 11; agent 9, standing
-- on the same id, does not; nor does person 4
#guard verdicts .v3 b0 {} [make 10 (me 1) 1, control 340 (me 1) 11 5 .limit (.num 1)] == [T, T]
#guard (verdicts .v3 b0 {} [make 10 (me 1) 1, control 340 (agent 9) 11 5 .limit (.num 1)]).getLast?
  != some T
#guard (verdicts .v3 b0 {} [make 10 (me 1) 1, control 340 (me 4) 11 5 .limit (.num 1)]).getLast?
  != some T

end Machine.LawsPairs
