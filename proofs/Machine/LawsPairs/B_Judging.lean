import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.B_Judging

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## B. Judging -/

-- theBaseJudgesAnActByItsNewestPolicy: way 8 is ended at the base's fourth
-- point. B's act through way 8, stamped with point 0, is judged by the policy
-- the base holds when it arrives: refused. Before the end it is taken.
-- (fourth pass, law 7: the two voices make no point)
#guard (runBase .v3 aBase3 (passBase endWay)).2.length == 2
-- the hypothesis holds: the base's first state is a deploy's
#guard aBase3.started.all (fun it => !Laws.isPolicyKind it.kind ||
  it.place == .policy || (match it.place with | .person _ => true | _ => false))
#guard aBase3.started.any (fun it => Laws.isPolicyKind it.kind)
#guard aBase3.sound
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1 ==
  (runBase .v3 aBase3 (passBase endWay)).1.step .v3
    [policyOf (runBase .v3 aBase3 (passBase endWay)).1.state] (late.atBasePoint 2)
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1.verdicts.getLast? == some (R .backed)
#guard base3 [late] == [T]

-- anActComesThroughALiveSignInWay: way 9 is no way; way 8 is ended at point 1
#guard verdicts .v3 b0 lane3 [aRow, rowIn 502 (me 1 9) 5 101 2] == [T, R .backed]
#guard verdicts .v3 [pol0, { pol0 with ways := [7] }] lane3
  [rowIn 502 (me 1 8) 5 101 2, rowIn 503 (me 1 8) 5 101 3 1 { base := 1 }] == [T, R .backed]
-- `:system` signs in through no way, and writes no row: on A's ownership or on
-- nothing, refused
#guard verdicts .v3 b0 lane3 [{ rowIn 550 ⟨.system, 999, 0, none⟩ 5 101 1 with standsOn := [] },
  { rowIn 551 ⟨.system, 999, 0, none⟩ 5 101 2 with id := .picked .system 0 551 }] ==
  [R .backed, R .live]  -- edition 3: law 59 (C4: A's ownership is not hers), was R .backed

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

-- the count is the statement's own (`writesCountedTo`): under the cap of 1,
-- A's give is counted to A and D's row to D, so D's second row is refused
#guard verdicts .v3 bCap lane3 [g1, rowIn 560 (me 4) 5 301 1, rowIn 561 (me 4) 5 301 2] ==
  [T, T, R .limit]
#guard let l := run .v3 bCap lane3 [g1, rowIn 560 (me 4) 5 301 1]
  let a := rowIn 561 (me 4) 5 301 2
  Laws.writesCountedTo bCap l (.part 5) (.person 1) == 1 &&
  Laws.writesCountedTo bCap l (.part 5)
    (Laws.countedTo (policyFor bCap l.state a) l.state.started a) == 1 &&
  l.answer .v3 bCap a == .judged (R .limit)
-- agent 9 writes on D's lend: it is counted to D, the root of its lend, and
-- refused under the cap of 1, which D's lend has used
#guard let l := run .v3 bCap lane3 [g1, g2]
  let a := rowIn 562 (agent 9) 5 302 2
  Laws.countedTo (policyFor bCap l.state a) l.state.started a == .person 4 &&
  Laws.writesCountedTo bCap l (.part 5) (.person 4) == 1 &&
  -- edition 3: laws 43, 60 (C12, K255): kept for nobody, agent 9 is counted to
  -- itself, not to D (was R .limit); the statement's `countedTo` is stage 3's
  l.answer .v3 bCap a == .judged T
-- a run on a chain of lends is counted to the top of the chain: agent 10 on
-- agent 9's lend, on D's lend, on A's give to D, counts to D, who holds the
-- give at the chain's top
#guard let l := run .v3 b0 lane3 [g1, g2, g3]
  let a := rowIn 563 (agent 10) 5 303 2
  Laws.countedTo (policyFor b0 l.state a) l.state.started a == .person 4 &&
  l.verdicts == [T, T, T]
-- the hypotheses hold together: D's first row, taken, within the cap
#guard let l := run .v3 bCap lane3 [g1]
  let a := rowIn 560 (me 4) 5 301 1
  l.answer .v3 bCap a == .judged T &&
  Laws.writesCountedTo bCap l (.part 5) (.person 4) + 1 ≤ 1

-- aGlobalRuleLooksOnlyAtTheAct: the base takes a global rule that looks only
-- at the act, and none that reads a part
#guard base3 (passBase (fun v => setRule 602 (me 1) v (.valueAtMost 9))) == [T, T, T]
#guard base3 (passBase (fun v => setRule 602 (me 1) v (.rowsAtMost 9))) == [T, T, R .backed]
-- a global rule into a part of a lane is refused; a global rule refuses only rows
#guard verdicts .v3 b0 lane3 [control 343 (me 1) 101 5 .globalRule (.rule (.valueAtMost 9))] ==
  [R .code]
-- a lane is not the base: a global rule sent to `.policy` in it is refused,
-- and the base is the base
#guard verdicts .v3 b0 lane3
  [{ control 343 (me 1) 101 5 .globalRule (.rule (.valueAtMost 9)) with place := .policy }] ==
  [R .backed]
#guard !inBase .v3 lane3.started && inBase .v3 aBase3.started

-- anIdComesFromItsSenderAndItsCause: a reaction's act under an id that comes
-- from another act than its cause, and a person's act under another's id, are
-- refused in the code's name
#guard replies .v3 b0 lane3 (hReact ++ [fired]) == [.judged T, .judged T, .judged T]
#guard replies .v3 b0 lane3
  (hReact ++ [{ fired with id := .caused (.reaction 7) (own (me 1) 999) }]) ==
  [.judged T, .judged T, .judged (R .code)]
#guard replies .v3 b0 lane3 [dAsA] == [.judged (R .code)]
-- a reaction's act with no cause, and a person's act with one, are refused
#guard replies .v3 b0 lane3 (hReact ++ [{ fired with cause := none, id := .picked (.reaction 7) 0 540 }]) ==
  [.judged T, .judged T, .judged (R .backed)]
#guard replies .v3 b0 lane3
  [{ aRow with cause := some { act := own (me 1) 1, place := some (.part 5), depth := 1 } }] ==
  [.judged (R .code)]

-- nobodyElseUsesHerIds: D's act under A's id 500 is refused and uses it not;
-- A's act under it is then taken, and sent again it is answered again
#guard replies .v3 b0 lane3 [dAsA, aRow, aRow] == [.judged (R .code), .judged T, .again T]
#guard let l := run .v3 b0 lane3 [aRow]
  l.answer .v3 b0 aRow == .again T &&
  l.record.any (fun j => j.act.id == aRow.id && j.act.sender.who == aRow.sender.who)

-- aBasePointCountsTheActsThatChangeThePolicy: the base starts at one point;
-- the voices for ending way 8 make none, the taken end of way 8 makes one; a
-- refused global rule makes none, a taken one makes one
#guard (runBase .v3 aBase3 []).2.length == 1
#guard (runBase .v3 aBase3 (passBase endWay)).2.length == 2
#guard (runBase .v3 aBase3 (passBase endWay)).2.getLast? ==
  some (policyOf (runBase .v3 aBase3 (passBase endWay)).1.state)
#guard (runBase .v3 aBase3 (passBase (fun v => setRule 602 (me 1) v (.rowsAtMost 9)))).2.length == 1
#guard (runBase .v3 aBase3 (passBase (fun v => setRule 602 (me 1) v (.valueAtMost 9)))).2.length == 2

-- anActStandsOnlyOnRightsSheHolds: A on her ownership is taken; B naming A's
-- ownership is refused; an act that also names a row is refused
#guard verdicts .v3 b0 lane3 [rowIn 530 (me 1) 5 101 1, rowIn 531 (me 2) 5 101 2,
  { rowIn 532 (me 1) 5 101 3 with standsOn := [101, 530] }] == [T, R .live, R .live]  -- edition 3: law 59, was R .backed
-- D's row on her right 301, taken; once 301 is ended, refused
#guard verdicts .v3 b0 lane3 [g1, rowIn 544 (me 4) 5 301 1,
  endOf 545 (me 1) (.part 5) [301] [101], rowIn 546 (me 4) 5 301 2] == [T, T, T, R .live]

-- aVerdictReadsHerStandingOnlyFromTheIdsItNames: D holds 301 and 304; naming
-- 301 she is taken, naming nothing she is refused, though she holds both
#guard verdicts .v3 b0 lane3 [g1, g4, rowIn 540 (me 4) 5 301 1,
  { rowIn 541 (me 4) 5 301 2 with standsOn := [] },
  { rowIn 542 (me 4) 5 301 3 with standsOn := [301, 304] }] == [T, T, T, R .backed, T]
-- the hypotheses hold together: a see right of D's, counted to A, under a new
-- id; her row naming 301 is judged the same with it and without it
/-- A see right of D's on part 5, counted to A, under the new id 777. -/
def seeOfD : Item :=
  { id := 777, kind := .given, holder := .person 4,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
#guard let s := stateOf [g1]
  let a := rowIn 543 (me 4) 5 301 1
  let it := seeOfD
  !(s.started.map (·.id)).contains it.id && !s.ended.contains it.id && !a.named.contains it.id &&
  s.started.all (·.src != some it.id) &&
  it.root != actRoot a s.started (policyFor b0 s a).agents &&
  judge .v3 b0 { s with started := s.started ++ [it] } a == judge .v3 b0 s a &&
  judge .v3 b0 s a == T
-- and with a lend of hers that hangs on a started right (A's give 301)
#guard let s := stateOf [g1]
  let a := rowIn 547 (me 4) 5 301 1
  let it : Item := { seeOfD with kind := .lent, hangs := true, src := some 301 }
  (s.started.map (·.id)).contains 301 &&
  judge .v3 b0 { s with started := s.started ++ [it] } a == judge .v3 b0 s a

-- anIdIsMadeForItsLane, false on the frozen core (the arbiter of run 3): two
-- rows of A in one line, their ids made for lanes 3 and 7, are both taken
#guard verdicts .v3 b0 lane3
  [{ rowIn 530 (me 1) 5 101 1 with id := .picked (.person 1) 3 530 },
   { rowIn 531 (me 1) 5 101 2 with id := .picked (.person 1) 7 531 }] == [T, R .code]  -- edition 3: law 54 (C1, the lane), was [T, T]

end Machine.LawsPairs
