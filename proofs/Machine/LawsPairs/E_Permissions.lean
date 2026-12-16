import Machine.LawsDefs
import Machine.Laws.E_Permissions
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
-- edition 4 (D13), law 59: naming no ownership, her standing as an owner is
-- not read: refused as an id not hers, `.live`
#guard verdicts .v3 b0 lane3 (hGiven ++ [endOf 313 (me 2) (.part 5) [306]]) == [T, T, R .live]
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
-- edition 3: laws 25, 28 (C11): a lender above sees what is lent below her only
-- while she stands; C's ownership 103 is ended, so 320 is no more hers to see
-- (was [320, 322])
#guard ((lineOf (h27 ++ hGiven)).rightsSeenBy (.person 3)).map (·.id) == [322]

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

/-! ### After neon's second check (check-neon-2.md rows 43-45) -/

/-- D's row 501 on part 5, standing on 301, and another, 502. -/
def eActA : Act := rowIn 501 (me 4) 5 301 1 1
def eActB : Act := rowIn 502 (me 4) 5 301 2 9
/-- A narrows 301 (D's full right on part 5) to the one exact act `eActA`. -/
def eNarrowToA : Act :=
  { id := own (me 1) 380, sender := me 1, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf eActA), true, true, false⟩),
                 src := some 301 }],
    standsOn := [101] }
-- aNarrowingKeepsTheIdAndCapsWhatWasLent: narrowed to one exact act, that act
-- is taken, and another act of the part is not (run 4: C9 mended, so the
-- refused half is a guard; it was a comment on edition 2)
#guard verdicts .v3 b0 lane3 [g1, eNarrowToA, eActB] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 [g1, eNarrowToA, eActA] == [T, T, T]

/-- A gives D see on the one exact act `eActA`. -/
def eGiveExactSee : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := 381, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf eActA), true, false, false⟩),
                 src := some 101 }],
    standsOn := [101] }
-- whoMaySee: see on the whole part lets D see it. See on one exact act is
-- taken as a give, and does not let her see the whole part (run 4: C9 mended,
-- so the refused half is a guard)
#guard !maySee (stateOf [eGiveExactSee]) (.person 4) (.part 5)
#guard maySee (stateOf [g4]) (.person 4) (.part 5)
#guard verdicts .v3 b0 lane3 [eGiveExactSee] == [T]

/-- A base whose maker 777 is agent 1, for person 1 (a draft lane, law 55). -/
-- run 4, last round (laws 55, 60): the base also keeps agent 1 as person 1's,
-- as a base that reached this maker row does
def eDraftBase : BaseRecord :=
  [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)], agents := [(1, 1)] }]
def eAgentMakes : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def eDraft : State := (run Table.v3 eDraftBase {} [eAgentMakes]).state
def eDraftWrite (on : List Id) : Act :=
  { id := .picked (.agent 1) 0 9, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 990, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := on }
-- aWriteNeedsTheRightToWrite: in the draft lane the agent writes standing on
-- its standing 777, which it names. Naming nothing it is refused (law 59;
-- run 4: C3 mended, so this half is a guard)
#guard judge Table.v3 eDraftBase eDraft (eDraftWrite []) != .taken
#guard judge Table.v3 eDraftBase eDraft (eDraftWrite [777]) == .taken

end Machine.LawsPairs

/-! ## Run 4: pairs on reached lines (rule 4, K262)

Every history below starts where a deploy leaves the machine (`eD`, which is
`Deploy.ok`) and runs at lane 5, each act finding its base point
(`Whole.pointsExist`): so each line it reaches is a `ReachedLane`, and
`ok t h` is the Bool half of `ReachedWhole`. Ids are written as `Table.v5`
makes them (`⟨act id, index⟩`), so one history serves both tables; each pair
runs under `Table.v3` and `Table.v5`. Person 1 makes the lane and owns it
(seat `S`); persons 4 and 5 have signed in; agent ⟨4, 9⟩ is person 4's. -/

namespace Machine.LawsPairs.E4

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def ag9 : Sender := { who := .agent ⟨4, 9⟩, verifier := 7 }

def eD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }

def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of a lane, with one ownership for `owner` (law 55). -/
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }

/-- Person 1's ownership of lane 5. -/
def S : Id := mid (pers 1) 10 1

/-- A give; `wid` is an id the act writes for it, other than the made one. -/
def eGive (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) (wid : Option Id := none) :
    Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := wid.getD (mid s v), kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def eLend (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }
def eEnd (s : Sender) (v : Nat) (pl : Place) (ends standsOn : List Id) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := standsOn }
def eRow (s : Sender) (v part : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some src }], standsOn := [src] }
def eControl (s : Sender) (v : Nat) (seat : Id) (part : Nat) (k : Kind) (b : Body) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := k, holder := s.who, payload := .body b, slot := some (0, 0) }],
    standsOn := [seat] }
def eNarrow (s : Sender) (v : Nat) (src : Id) (holder : Party) (r : Right) (on : List Id) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }], standsOn := on }

def wOf (t : Table) (h : List Act) : Whole :=
  Whole.run t (Whole.begin eD [5]) (h.map (.lane 5))
def ok (t : Table) (h : List Act) : Bool :=
  eD.ok && Whole.pointsExist t (Whole.begin eD [5]) (h.map (.lane 5))
def lineOf (t : Table) (h : List Act) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def vs (t : Table) (h : List Act) : List Verdict := (lineOf t h).verdicts
def tables : List Table := [Table.v3, Table.v5]

def full : Right := ⟨5, true, true, true⟩
def see : Right := ⟨5, true, false, false⟩
def wr : Right := ⟨5, false, true, false⟩
def h0 : List Act := [mk (pers 1) 10 1]
/-- Person 1 gives person 4 every right on part 5 (`G`), or see alone (`G2`). -/
def gFull := eGive (pers 1) 20 S (.person 4) full
def gSee := eGive (pers 1) 21 S (.person 4) see
def G := mid (pers 1) 20
def G2 := mid (pers 1) 21
/-- Person 4 gives person 5 see on part 5 from `G` (`G5`). -/
def g45 := eGive (pers 4) 30 G (.person 5) see
def G5 := mid (pers 4) 30
def hG : List Act := h0 ++ [gFull, g45]

#guard eD.ok
#guard tables.all fun t => ok t hG && vs t hG == [.taken, .taken, .taken]

-- passingARightToAPersonNeedsTheRightToGive: from G2 (see, no give) person 4
-- neither gives nor lends to person 5; from G (give) she does
#guard tables.all fun t =>
  let h := h0 ++ [gSee, eGive (pers 4) 30 G2 (.person 5) see, eLend (pers 4) 31 G2 (.person 5) see]
  ok t h && vs t h == [.taken, .taken, .refused .backed, .refused .backed]
#guard tables.all fun t =>
  let h := h0 ++ [gFull, g45, eLend (pers 4) 31 G (.person 5) see]
  ok t h && vs t h == [.taken, .taken, .taken, .taken]

-- agentsRunsAndReactionsOnlyBorrow: a give to her agent is refused; a lend to
-- it is taken, and it hangs on G
#guard tables.all fun t =>
  let h := h0 ++ [gFull, eGive (pers 4) 31 G (.agent ⟨4, 9⟩) see,
    eLend (pers 4) 32 G (.agent ⟨4, 9⟩) see]
  ok t h && vs t h == [.taken, .taken, .refused .backed, .taken] &&
    (find (lineOf t h).state.started (mid (pers 4) 32)).any (fun it => it.hangs && it.src == some G)

-- anOwnerHoldsEveryPartOfHerLane: the owner may see a part nobody named, and
-- sees every permission; person 4 may not see that part
#guard tables.all fun t =>
  maySee (lineOf t h0).state (.person 1) (.part 77) &&
    !maySee (lineOf t h0).state (.person 4) (.part 77) &&
    ((lineOf t hG).rightsSeenBy (.person 1)).map (·.id) == [G, G5]

-- aPermissionIsEndedByOneOfFour: G5's holder, its giver standing on G, and the
-- owner standing on S each end it; agent 9, standing on nothing, does not;
-- person 5 does not end G, which is not hers (law 59: refused as not there);
-- and the giver ends nothing once G is ended
#guard tables.all fun t =>
  [eEnd (pers 5) 40 (.part 5) [G5] [], eEnd (pers 4) 40 (.part 5) [G5] [G],
   eEnd (pers 1) 40 (.part 5) [G5] [S]].all (fun a => ok t (hG ++ [a]) && vs t (hG ++ [a]) ==
     [.taken, .taken, .taken, .taken])
#guard tables.all fun t =>
  vs t (hG ++ [eEnd ag9 40 (.part 5) [G5] []]) == [.taken, .taken, .taken, .refused .live] &&
  vs t (hG ++ [eEnd (pers 5) 40 (.part 5) [G] []]) == [.taken, .taken, .taken, .refused .live] &&
  vs t (hG ++ [eEnd (pers 1) 41 (.part 5) [G] [S], eEnd (pers 4) 40 (.part 5) [G5] [G]]) ==
    [.taken, .taken, .taken, .taken, .refused .live]

-- eachOfTheFourCanEndAPermission: in the reached state of hG, the three ends
-- are backed and agent 9's is not
#guard tables.all fun t =>
  let s := (lineOf t hG).state
  [eEnd (pers 5) 40 (.part 5) [G5] [], eEnd (pers 4) 40 (.part 5) [G5] [G],
   eEnd (pers 1) 40 (.part 5) [G5] [S], eEnd ag9 40 (.part 5) [G5] []].map
    (fun a => endBacked t a s.started [] s.ended {} G5) == [true, true, true, false]

-- whoMayEndAPermissionMaySeeIt, aPermissionIsSeenByTheSameFour: the owner, the
-- giver and the holder see G5, agent 9 does not; once G is ended its giver
-- sees G5 no more
#guard tables.all fun t =>
  [Party.person 1, .person 4, .person 5, .agent ⟨4, 9⟩].map
    (fun w => ((lineOf t hG).rightsSeenBy w).any (·.id == G5)) == [true, true, true, false] &&
  !((lineOf t (hG ++ [eEnd (pers 1) 41 (.part 5) [G] [S]])).rightsSeenBy (.person 4)).any
    (·.id == G5)

-- anOwnershipIsEndedOnlyByAnOwnerAct: the owner naming her own ownership in an
-- end does not end it
#guard tables.all fun t =>
  ok t (h0 ++ [eEnd (pers 1) 41 .fixed [S] [S]]) &&
    vs t (h0 ++ [eEnd (pers 1) 41 .fixed [S] [S]]) == [.taken, .refused .backed]

-- aPermissionIsOnOnePartAndGivesWhatItSays: what the reached line keeps sits on
-- the part its right is on; G gives on part 5 and nothing on part 6
#guard tables.all fun t =>
  (lineOf t hG).state.started.all (fun it =>
    !(it.kind == .given || it.kind == .lent) ||
      match it.payload with | .body (.right q) => it.place == .part q.part | _ => true) &&
  ((find (lineOf t hG).state.started G).map (fun it => (rightOn it (.part 5), rightOn it (.part 6))))
    == some (some full, none)
-- K266: a cover of one exact act reaches that act as each table reads it
#guard tables.all fun t =>
  (Right.reaches ⟨Covers.act (contentOf (t.idsOf (eRow (pers 4) 60 5 G))), true, false, false⟩
    (t.idsOf (eRow (pers 4) 60 5 G))) &&
  !(Right.reaches ⟨Covers.act (contentOf (t.idsOf (eRow (pers 4) 60 5 G))), true, false, false⟩
    (t.idsOf (eRow (pers 4) 61 5 G2)))

-- aPermissionKeepsWhoGaveItAndWhatFrom (Table.v5, laws 26, 54): a give that
-- writes id 999 is kept under the id made from its act, with its giver and
-- what it was given from; under Table.v3 the written id stays. A refused give
-- is not kept.
#guard ok Table.v5 (h0 ++ [eGive (pers 1) 22 S (.person 4) see (some 999)]) &&
  (let s := (lineOf Table.v5 (h0 ++ [eGive (pers 1) 22 S (.person 4) see (some 999)])).state
   (find s.started 999).isNone &&
   (find s.started (mid (pers 1) 22)).map (fun it => (it.giver, it.givenFrom, it.lentFrom)) ==
     some (some (.person 1), some S, none))
#guard (find (lineOf Table.v3 (h0 ++ [eGive (pers 1) 22 S (.person 4) see (some 999)])).state.started
  999).isSome
#guard (find (lineOf Table.v5 (h0 ++ [gFull, eLend (pers 4) 32 G (.agent ⟨4, 9⟩) see])).state.started
  (mid (pers 4) 32)).map (fun it => (it.giver, it.lentFrom)) == some (some (.person 4), some G)
#guard tables.all fun t =>
  (find (lineOf t (h0 ++ [gSee, eGive (pers 4) 30 G2 (.person 5) see])).state.started G5).isNone

-- aNarrowingKeepsTheIdAndCapsWhatWasLent (Table.v5): the owner narrows G to
-- see; G and agent 9's lend from it stand and give see alone; person 5's
-- narrowing, standing on nothing, is refused
def hN : List Act :=
  h0 ++ [gFull, eLend (pers 4) 32 G (.agent ⟨4, 9⟩) full, eNarrow (pers 1) 50 G (.person 4) see [S]]
#guard tables.all fun t =>
  ok t hN && vs t hN == [.taken, .taken, .taken, .taken] &&
  (let s := (lineOf t hN).state
   [G, mid (pers 4) 32].all (fun i => stands s.started s.ended i &&
     ((find s.started i).bind (fun it => rightNow s.started it (.part 5))) == some see))
#guard tables.all fun t =>
  vs t (h0 ++ [gFull, eNarrow (pers 5) 51 G (.person 4) see []]) ==
    [.taken, .taken, .refused .live]

-- whoMaySee: see on part 5 lets person 4 see it; write alone does not; nor
-- does a give once it is ended
#guard tables.all fun t =>
  maySee (lineOf t (h0 ++ [gSee])).state (.person 4) (.part 5) &&
  !maySee (lineOf t (h0 ++ [eGive (pers 1) 21 S (.person 4) wr])).state (.person 4) (.part 5) &&
  !maySee (lineOf t (h0 ++ [gSee, eEnd (pers 1) 41 (.part 5) [G2] [S]])).state (.person 4) (.part 5)

-- aWriteNeedsTheRightToWrite: G2 (see alone) backs no row; G does on part 5
-- and not on part 6
#guard tables.all fun t =>
  let h := h0 ++ [gSee, eRow (pers 4) 60 5 G2, gFull, eRow (pers 4) 61 5 G, eRow (pers 4) 62 6 G]
  ok t h && vs t h == [.taken, .taken, .refused .backed, .taken, .taken, .refused .backed]

-- onlyAnOwnerSetsARuleALimitOrASetting: person 4, holding every right on part
-- 5, sets no limit; the owner, standing on S, does
#guard tables.all fun t =>
  let h := h0 ++ [gFull, eControl (pers 4) 70 G 5 .limit (.num 1),
    eControl (pers 1) 71 S 5 .limit (.num 1)]
  ok t h && vs t h == [.taken, .taken, .refused .backed, .taken]

/-! ### Run 4, after the break (fable's five, checked in Lean)

Each history below is the breaker's, under `Table.v5`; each guard shows what
the mended statement now reads of it. -/

-- whoMaySee: person 1 narrows G2 (see on part 5) with a right on part 6; the
-- narrowing is taken and person 4 may not see part 5. The mended statement
-- asks each narrowing's right to cover part 5 itself, which this one does not.
def hW6 : List Act := h0 ++ [gSee, eNarrow (pers 1) 50 G2 (.person 4) ⟨6, true, false, false⟩ [S]]
#guard ok Table.v5 hW6 && vs Table.v5 hW6 == [.taken, .taken, .taken] &&
  !maySee (lineOf Table.v5 hW6).state (.person 4) (.part 5) &&
  (lineOf Table.v5 hW6).state.started.any (fun n => n.kind == .narrowing && n.src == some G2 &&
    (match n.payload with
     | .body (.right x) => x.see && x.covers != .part 5
     | _ => false))

-- aNarrowingKeepsTheIdAndCapsWhatWasLent: a give on one exact act narrowed to
-- another exact act of the same part is taken; what is left keeps the old
-- cover, not within the narrowing's, and gives no flag, so the mended cover
-- halves (said of a right with a flag) do not ask it.
def exA : Right := ⟨.exact 5 ⟨[1]⟩, true, true, false⟩
def exB : Right := ⟨.exact 5 ⟨[2]⟩, true, true, false⟩
def hX : List Act :=
  h0 ++ [eGive (pers 1) 24 S (.person 4) exA, eNarrow (pers 1) 50 (mid (pers 1) 24) (.person 4) exB [S]]
#guard ok Table.v5 hX && vs Table.v5 hX == [.taken, .taken, .taken] &&
  ((find (lineOf Table.v5 hX).state.started (mid (pers 1) 24)).bind
    (fun it => rightNow (lineOf Table.v5 hX).state.started it (.part 5))).any
    (fun r => !r.covers.within exB.covers && !(r.see || r.write || r.give))

-- aWriteNeedsTheRightToWrite: person 4 holds write on one exact act, the row as
-- the gate reads it; she sends it with an id of her own (999). It is taken;
-- her right reaches the row as the gate reads it and not as sent.
def GC : Id := mid (pers 1) 23
def rowW : Act :=
  { id := aid (pers 4) 60, sender := pers 4, place := .part 5,
    starts := [{ id := 999, kind := .row, holder := .person 4, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some GC }], standsOn := [GC] }
def covW : Right := ⟨Covers.act (contentOf (Table.v5.idsOf rowW)), false, true, false⟩
#guard
  let h := h0 ++ [eGive (pers 1) 23 S (.person 4) covW, rowW]
  ok Table.v5 h && vs Table.v5 h == [.taken, .taken, .taken] &&
    covW.reaches (Table.v5.idsOf rowW) && !covW.reaches rowW

-- anOwnerHoldsEveryPartOfHerLane: what her ownership gives, read as the gate
-- reads it (`rightNow`), is every right on a part nobody named
#guard ((find (lineOf Table.v5 hG).state.started S).bind
  (fun it => rightNow (lineOf Table.v5 hG).state.started it (.part 77))) ==
    some ⟨77, true, true, true⟩

-- aPermissionIsOnOnePartAndGivesWhatItSays: a cover of one exact act reaches no
-- act that says something else (a row of another value, same part, same source)
#guard
  let x := Table.v5.idsOf (eRow (pers 4) 60 5 G)
  let y : Act := { x with starts := x.starts.map (fun st => { st with payload := .body (.row (.value 2)) }) }
  let r : Right := ⟨Covers.act (contentOf x), false, true, false⟩
  r.reaches x && !r.reaches (Table.v5.idsOf y) && contentOf (Table.v5.idsOf y) != contentOf x

end Machine.LawsPairs.E4

/-! ### Run 4, after neon (breaks 7, 16, 17, checked in Lean)

Each history below is neon's (`proofs/.lake/scratch/neon-3/Break_E_F.lean`),
on the reached examples of `Machine/Reached.lean`, under `Table.v5`; each
guard shows what the mended statement reads of it, and so what a core that
neon's mutant stands for would break. -/

namespace Machine.LawsPairs.E4N

open Machine Machine.ReachedExamples

-- aWriteNeedsTheRightToWrite (break 7): in agent 9's draft lane, person 4
-- reuses the pick of her base lend to agent 9 (C1's half in `next-edition.md`:
-- a picked id's lane is not held to the lane), so a lane item carries the
-- base lend's id, and she ends it. Agent 9's row standing on that id names an
-- id of its draft standing that the lane has started; the core refuses it, and
-- the mended statement's draft half (`find … = none`) asks it not to be taken.
def draftSeat4 : Id := seatOf ag9 10
def lendMkId : Id := ⟨.picked (.person 4) 0 672, 0⟩
def clashGive : Act :=
  let i : ActId := .picked (.person 4) 0 672
  { id := i, sender := pers 4, place := .part 5, stamp := { base := 3 },
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨.part 5, false, true, false⟩), src := some draftSeat4,
                 hangs := true }],
    standsOn := [draftSeat4] }
def clashEnd : Act :=
  let i : ActId := .picked (.person 4) 0 673
  { id := i, sender := pers 4, place := .part 5, stamp := { base := 3 },
    ends := [lendMkId], standsOn := [draftSeat4] }
def hDraftClash : List Arrival := hDraft ++ [.lane 5 clashGive, .lane 5 clashEnd]
def bDC : BaseRecord := (wOf Table.v5 hDraftClash).base.2
def lDC : Line := laneOf Table.v5 hDraftClash
def draftWriteEnded : Act :=
  { id := .picked (.agent ⟨4, 9⟩) 0 681, sender := ag9, place := .part 5,
    stamp := { base := 3 },
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 0 681, 0⟩, kind := .row,
                 holder := .agent ⟨4, 9⟩, payload := .body (.row (.value 7) none),
                 slot := some (1, 1), src := some lendMkId }],
    standsOn := [lendMkId] }
#guard ok Table.v5 hDraftClash && allTaken lDC
#guard (draftStanding (bDC.at (judgingPoint Table.v5 lDC.state draftWriteEnded).base) lDC.state
  draftWriteEnded).contains lendMkId &&
  (find lDC.state.started lendMkId).isSome &&
  !stands lDC.state.started lDC.state.ended lendMkId
#guard judge Table.v5 bDC lDC.state draftWriteEnded == .refused .live

-- eachOfTheFourCanEndAPermission (break 16): person 4 gave person 5 a right
-- from the right person 1 gave her. She is not its holder and holds no
-- ownership, so she sees it by the giver's line of `seesItem` alone; her end
-- is backed, seen, and taken.
def s1E : Id := seatOf (pers 1) 10
def g1to4Id : Id := ⟨.picked (.person 1) 0 20, 0⟩
def g4to5Id : Id := ⟨.picked (.person 4) 0 21, 0⟩
def g1to4 : Act :=
  { id := .picked (.person 1) 0 20, sender := pers 1, place := .part 5,
    starts := [{ id := g1to4Id, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨.part 5, true, true, true⟩), src := some s1E }],
    standsOn := [s1E] }
def g4to5 : Act :=
  { id := .picked (.person 4) 0 21, sender := pers 4, place := .part 5,
    starts := [{ id := g4to5Id, kind := .given, holder := .person 5,
                 payload := .body (.right ⟨.part 5, true, false, false⟩), src := some g1to4Id }],
    standsOn := [g1to4Id] }
def giverEnds : Act :=
  { id := .picked (.person 4) 0 22, sender := pers 4, place := .part 5,
    ends := [g4to5Id], standsOn := [g1to4Id] }
def hGiver : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 g1to4, .lane 5 g4to5]
def bG : BaseRecord := (wOf Table.v5 hGiver).base.2
def lG : Line := laneOf Table.v5 hGiver
#guard ok Table.v5 hGiver && allTaken lG
#guard (find lG.state.started g4to5Id).all (fun it =>
  seesItem lG.state (.person 4) it && it.holder != .person 4 && !it.hangs &&
    it.src == some g1to4Id &&
    !lG.state.started.any (fun o => o.kind == .ownership && o.holder == .person 4))
#guard endBacked Table.v5 giverEnds lG.state.started lG.state.sent lG.state.ended
  (judgingPoint Table.v5 lG.state giverEnds) g4to5Id
#guard judge Table.v5 bG lG.state giverEnds == .taken

-- aPermissionKeepsWhoGaveItAndWhatFrom (break 17): owner 1 lends a stored
-- reaction see on part 5 from her ownership (a release). It is kept under the
-- id made from her act, with her as giver and her ownership as what it is
-- lent from; a step that kept no giver and no source breaks the mended
-- statement.
def relAct : Act :=
  { id := .picked (.person 1) 0 30, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨.picked (.person 1) 0 30, 0⟩, kind := .release, holder := .reaction 7,
                 payload := .body (.right ⟨.part 5, true, false, false⟩),
                 src := some s1E, hangs := true }],
    standsOn := [s1E] }
def hRelBase : List Arrival := [.lane 5 (mk (pers 1) 10 1)]
def bRel : BaseRecord := (wOf Table.v5 hRelBase).base.2
def lRel : Line := laneOf Table.v5 hRelBase
#guard ok Table.v5 hRelBase && allTaken lRel
#guard lRel.answer Table.v5 bRel relAct == .judged .taken
#guard (find (lRel.step Table.v5 bRel relAct).state.started (itemId relAct.id 0)).map
  (fun x => (x.kind, x.giver, x.givenFrom, x.lentFrom)) ==
    some (.release, some (.person 1), none, some s1E)

end Machine.LawsPairs.E4N

/-! ## Run 5: everyone (D6), the judge's see (D13)

On `E4`'s lane 5 under `Table.v5` (persons 1, 4 and 5 have signed in; person
1 owns). Owner 1 gives everyone see and the right to give on part 5 (`All`);
person 5 gives person 6 see from it (`G56`). Checked first in
`proofs/.lake/scratch/E_Permissions/Try.lean`. The guards marked "the core's"
show what the frozen core does where the mended statement asks otherwise: each
is a line of `R5/next-edition.md`, and turns when the core is mended. -/

namespace Machine.LawsPairs.E5

open Machine Machine.Pairs Machine.LawsPairs.E4

def giveAll : Right := ⟨5, true, false, true⟩
def gAll := eGive (pers 1) 30 S .everyone giveAll
def All := mid (pers 1) 30
def gAllSee := eGive (pers 1) 37 S .everyone see
def AllSee := mid (pers 1) 37
def g5to6 := eGive (pers 5) 32 All (.person 6) see
def G56 := mid (pers 5) 32
def hAll := h0 ++ [gAll, g5to6]
def lA := lineOf Table.v5 hAll

-- the hypotheses hold together: every act of these histories is taken at a
-- reached line
#guard ok Table.v5 hAll && vs Table.v5 hAll == [T, T, T]

-- onlyAnOwnerGivesToEveryone: owner 1 gives everyone from her ownership;
-- person 4, holding every right on part 5 with the right to give, may not
#guard vs Table.v5 (h0 ++ [gAll]) == [T, T]
#guard vs Table.v5 (h0 ++ [gFull, eGive (pers 4) 31 G .everyone see]) == [T, T, R .backed]
-- the remend (run 5, the breaker's break 1): a lend to everyone is said too.
-- Person 4, who owns nothing, lends see of part 5 to everyone from `G`, a give
-- that carries the right to give: the core refuses it, and were it taken the
-- statement would ask for an ownership of person 4's as its source, which the
-- line does not hold (`G` is a give, and person 4 holds no ownership)
def lendAll := eLend (pers 4) 40 G .everyone see
def lP := lineOf Table.v5 (h0 ++ [gFull])
#guard vs Table.v5 (h0 ++ [gFull, lendAll]) == [T, T, R .backed]
#guard lendAll.starts.all (fun st =>
  st.kind == .lent && st.holder == .everyone && st.src == some G)
#guard (find lP.state.started G).all (fun it =>
  it.kind != .ownership && it.holder == .person 4 &&
    (rightNow lP.state.started it (.part 5)).any (·.give))
#guard !lP.state.started.any (fun it => it.kind == .ownership && it.holder == .person 4)
-- the owner's own lend to everyone is refused by the core as well (D6); the
-- statement does not say whether it may be taken
#guard vs Table.v5 (h0 ++ [eLend (pers 1) 41 S .everyone see]) == [T, R .backed]

-- passingARightToAPersonNeedsTheRightToGive: person 5 gives from what
-- everyone holds when it carries the right to give, and not when it does not
#guard vs Table.v5 hAll == [T, T, T]
#guard vs Table.v5 (h0 ++ [gAllSee, eGive (pers 5) 38 AllSee (.person 6) see]) ==
  [T, T, R .backed]

-- agentsRunsAndReactionsOnlyBorrow: a give to everyone is taken; a lend to
-- everyone is not, nor a lend from what everyone holds
#guard vs Table.v5 (h0 ++ [gAll]) == [T, T]
#guard vs Table.v5 (h0 ++ [eLend (pers 1) 35 S .everyone see]) == [T, R .backed]
#guard vs Table.v5 (h0 ++ [gAll, eLend (pers 4) 36 All (.agent ⟨4, 9⟩) see]) ==
  [T, T, R .backed]

-- aPermissionIsEndedByOneOfFour: the line keeps person 5 as the giver of
-- G56; she ends it, naming what she gave from; person 4, naming nothing, may
-- not
#guard (find lA.state.started G56).map (·.giver) == some (some (.person 5))
#guard vs Table.v5 (hAll ++ [eEnd (pers 5) 34 (.part 5) [G56] [All]]) == [T, T, T, T]
#guard vs Table.v5 (hAll ++ [eEnd (pers 4) 39 (.part 5) [G56] []]) == [T, T, T, R .live]
-- the core's: person 4, not its giver, ends it by standing on what everyone
-- holds (`endBacked`'s `.giverById` and `namesSee` read `heldBy`)
#guard vs Table.v5 (hAll ++ [eEnd (pers 4) 33 (.part 5) [G56] [All]]) == [T, T, T, T]

-- eachOfTheFourCanEndAPermission: the giver's end is backed and named as the
-- judge reads it (`namesSee`), where `seesItem` does not show it to her
def end5 := eEnd (pers 5) 34 (.part 5) [G56] [All]
#guard (find lA.state.started G56).all (fun it =>
  namesSee lA.state end5 it && !seesItem lA.state (.person 5) it &&
    endBacked Table.v5 end5 lA.state.started lA.state.sent lA.state.ended
      (judgingPoint Table.v5 lA.state end5) G56)

-- aPermissionIsSeenByTheSameFour: every person sees what everyone holds, and
-- an agent does not; G56's giver and holder see it
#guard [Party.person 4, .person 7, .agent ⟨4, 9⟩].map
  (fun w => (lA.rightsSeenBy w).any (fun it => it.id == All)) == [true, true, false]
#guard [Party.person 5, .person 6].all
  (fun w => (lA.rightsSeenBy w).any (fun it => it.id == G56))
-- the core's: person 7, neither its giver nor a holder, sees G56
#guard (lA.rightsSeenBy (.person 7)).any (fun it => it.id == G56)

-- whoMaySee: a person may see part 5 by what everyone holds, and not once
-- it is ended
#guard maySee lA.state (.person 7) (.part 5)
#guard !maySee (lineOf Table.v5 (h0 ++ [gAll, eEnd (pers 1) 40 (.part 5) [All] [S]])).state
  (.person 7) (.part 5)
-- the core's: an agent and a stored reaction may see it too
#guard maySee lA.state (.agent ⟨4, 9⟩) (.part 5) && maySee lA.state (.reaction 3) (.part 5)

end Machine.LawsPairs.E5

/-! ### Run 5, stage 4, after neon: W6 and W7 (neon's histories,
`proofs/.lake/scratch/neon-4/WeakABEFG.lean`), at lane 5 after the base's
first acts. -/

namespace Machine.LawsPairs.E6N

open Machine Machine.Laws

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def mkLane5 : Act := ReachedExamples.mk5 (ReachedExamples.pers 1) 10 1 4
def wL5 : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 [5]) (ReachedExamples.firstActs ++ [.lane 5 mkLane5])
def bL5 : BaseRecord := wL5.base.2
def lL5 : Line := (wL5.lanes.line 5).getD ⟨{}, []⟩
#guard lL5.verdicts == [.taken]

-- agentsRunsAndReactionsOnlyBorrow (W6): owner 1 lends part 5, with the
-- right to give, to agent ⟨4, 9⟩; the agent gives person 4 from that lend,
-- `hangs = false`. The core refuses it; had it been taken, the clause the
-- mend adds (what a give comes from does not hang) fails on it, while the
-- clauses before the mend hold of it.
def lendAg : Act :=
  { id := .picked (.person 1) 5 30, sender := ReachedExamples.pers 1, place := .part 5,
    stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 30, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some S5, hangs := true }],
    standsOn := [S5] }
def srcL : Id := ⟨.picked (.person 1) 5 30, 0⟩
def agEscalatesGive : Act :=
  { id := .picked (.agent ⟨4, 9⟩) 5 31, sender := ReachedExamples.ag9, place := .part 5,
    stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.agent ⟨4, 9⟩) 5 31, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some srcL,
                 hangs := false }],
    standsOn := [srcL] }
def lAfterLend : Line := lL5.step Table.v5 bL5 lendAg
def givesFromNoBorrow (s : State) (a : Act) : Bool :=
  a.starts.all (fun st => st.kind != .given ||
    st.src.all (fun g => (find s.started g).all (fun x => !x.hangs)))
#guard lAfterLend.verdicts == [.taken, .taken]
#guard judge Table.v5 bL5 lAfterLend.state agEscalatesGive == .refused .backed
#guard !givesFromNoBorrow lAfterLend.state agEscalatesGive
#guard agEscalatesGive.starts.all (fun st => st.kind != .given || st.holder.isPerson)

-- eachOfTheFourCanEndAPermission (W7): owner 1 releases see on part 5 to the
-- stored reaction 3; she, a lender above it and an owner, ends it: backed, and
-- she may name it. An `endBacked` that refused every release passed the
-- statement before the mend; the release is now among what it reads.
def relId : Id := ⟨.picked (.person 1) 5 40, 0⟩
def relAct : Act :=
  { id := .picked (.person 1) 5 40, sender := ReachedExamples.pers 1, place := .part 5,
    stamp := { base := 4 },
    starts := [{ id := relId, kind := .release, holder := .reaction 3,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }
def lRel : Line := lL5.step Table.v5 bL5 relAct
def endRel : Act :=
  { id := .picked (.person 1) 5 41, sender := ReachedExamples.pers 1, place := .part 5,
    stamp := { base := 4 }, ends := [relId], standsOn := [S5] }
#guard lRel.verdicts == [.taken, .taken]
#guard (find lRel.state.started relId).any (·.kind == .release)
#guard endBacked Table.v5 endRel lRel.state.started lRel.state.sent lRel.state.ended
  { base := 4 } relId
#guard (find lRel.state.started relId).any (fun it => namesSee lRel.state endRel it)
#guard (lRel.step Table.v5 bL5 endRel).verdicts == [.taken, .taken, .taken]

end Machine.LawsPairs.E6N

