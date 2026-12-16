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
#guard policyPlaced aBase3
#guard aBase3.started.any (fun it => it.kind.readByPolicy)
#guard aBase3.sound
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1 ==
  (runBase .v3 aBase3 (passBase endWay)).1.step .v3
    -- edition 4 (D10), law 5: stamped at the newest point that exists
    [policyOf (runBase .v3 aBase3 (passBase endWay)).1.state] (late.atBasePoint 1)
#guard (runBase .v3 aBase3 (passBase endWay ++ [late])).1.verdicts.getLast? == some (R .backed)
#guard base3 [late] == [T]

-- anActComesThroughALiveSignInWay: way 9 is no way; way 8 is ended at point 1
#guard verdicts .v3 b0 lane3 [aRow, rowIn 502 (me 1 9) 5 101 2] == [T, R .backed]
#guard verdicts .v3 [pol0, { pol0 with ways := [7] }] lane3
  [rowIn 502 (me 1 8) 5 101 2, rowIn 503 (me 1 8) 5 101 3 1 { base := 1 }] == [T, R .backed]
-- `:system` signs in through no way, and writes no row: on A's ownership or on
-- nothing, refused
#guard verdicts .v3 b0 lane3 [{ rowIn 550 ⟨.system, 999, 0, none, false⟩ 5 101 1 with standsOn := [] },
  { rowIn 551 ⟨.system, 999, 0, none, false⟩ 5 101 2 with id := .picked .system 0 551 }] ==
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
-- agent 9 writes on D's lend: kept for nobody, it is counted to itself, not
-- to D, the root of its lend (law 43: "not the person at the root of a lend it
-- uses"; run 4's remend), and taken under the cap of 1, which D's lend has used
#guard let l := run .v3 bCap lane3 [g1, g2]
  let a := rowIn 562 (agent 9) 5 302 2
  Laws.countedTo (policyFor bCap l.state a) l.state.started a == .agent 9 &&
  Laws.writesCountedTo bCap l (.part 5) (.person 4) == 1 &&
  Laws.writesCountedTo bCap l (.part 5) (.agent 9) == 0 &&
  -- edition 3: laws 43, 60 (C12, K255): kept for nobody, agent 9 is counted to
  -- itself, not to D (was R .limit)
  l.answer .v3 bCap a == .judged T
-- an agent on a chain of lends is counted to itself (agent 10 on agent 9's
-- lend, on D's lend, on A's give to D); a stored reaction on the same chain is
-- counted to D, who holds the give at the chain's top
#guard let l := run .v3 b0 lane3 [g1, g2, g3]
  let a := rowIn 563 (agent 10) 5 303 2
  let rx : Act := { a with sender := { who := .reaction 1, verifier := 7 } }
  let st' := l.state.started.map (fun it =>
    if it.id == 303 then { it with holder := .reaction 1 } else it)
  let l' : Line := { l with state := { l.state with started := st' } }
  Laws.countedTo (policyFor b0 l.state a) l.state.started a == .agent 10 &&
  Laws.countedTo (policyFor b0 l'.state rx) l'.state.started rx == .person 4 &&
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

/-! ## Run 4: pairs on reached lines, under `Table.v5` (rule 4, K262)

Every history starts where a deploy leaves the machine (`bD`, which is
`Deploy.ok`) and runs at the base and at lane 5, each act at the lane finding
its base point (`Whole.pointsExist`): so each line it reaches is a
`ReachedBase` or a `ReachedLane`, and `ok h` is the Bool half of
`ReachedWhole`. `nextAt h a` is the Bool half of `nextActAt` for an act at
lane 5 after `h`. Person 1 makes lane 5 and owns it (seat `S`); persons 4 and
5 have signed in. Ids are written as `Table.v5` makes them. -/

namespace Machine.LawsPairs.B4

open Machine

def t5 : Table := Table.v5

def pers (n : Nat) (way : Nat := 7) (key : Option Nat := none) : Sender :=
  { who := .person n, verifier := way, key := key }

def bD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }

def aid (s : Sender) (v : Nat) (ln : Nat := 0) : ActId := .picked s.who ln v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩

/-- The making of lane 5, with one ownership for `owner` (law 55). -/
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def S : Id := mid (pers 1) 10 1

/-- A row of value `val` into cell (1, `cell`) of part 5, on `on`; its id
picked for lane `ln`. -/
def bRow (s : Sender) (v : Nat) (on : List Id) (val : Nat := 1) (cell : Nat := 1)
    (ln : Nat := 0) : Act :=
  { id := aid s v ln, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value val)),
                 slot := some (1, cell), src := on.head? }], standsOn := on }
def bGive (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def bControl (s : Sender) (v : Nat) (seat : Id) (part : Nat) (k : Kind) (b : Body) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := k, holder := s.who, payload := .body b, slot := some (0, 0) }],
    standsOn := [seat] }
/-- Person `p` adds key `k` to the record of `into` (law 56). -/
def addKey (p v k : Nat) (into : Nat := p) : Act :=
  { id := aid (pers p) v, sender := pers p, place := .person into,
    starts := [{ id := mid (pers p) v, kind := .key, holder := .person into, payload := .body (.num k) }] }
/-- Owner 1 sets a global rule in the base's policy, on her voice (law 9). -/
def gRule (v : Nat) (r : Rule) (on : List Id) : Act :=
  { id := aid (pers 1 7 (some 11)) v, sender := pers 1 7 (some 11), place := .policy,
    starts := [{ id := mid (pers 1) v, kind := .globalRule, holder := .person 1,
                 payload := .body (.rule r), slot := some (0, 0) }], standsOn := on }
def gVoice (v : Nat) (target : Act) : Act :=
  { id := aid (pers 1) v, sender := pers 1 7 (some 11), place := .fixed,
    starts := [{ id := mid (pers 1) v, kind := .voice, holder := .person 1,
                 payload := .names (contentOf target) (some 100), src := some 101, hangs := true }],
    standsOn := [101] }

def wOf (h : List Arrival) : Whole := Whole.run t5 (Whole.begin bD [5]) h
def ok (h : List Arrival) : Bool := bD.ok && Whole.pointsExist t5 (Whole.begin bD [5]) h
def lineOf (h : List Arrival) : Line := ((wOf h).lanes.line 5).getD ⟨{}, []⟩
def baseOf (h : List Arrival) : BaseRecord := (wOf h).base.2
def L (h : List Act) : List Arrival := h.map (.lane 5)
def vs (h : List Arrival) : List Verdict := (lineOf h).verdicts
def bvs (h : List Arrival) : List Verdict := (wOf h).base.1.verdicts
def nextAt (h : List Arrival) (a : Act) : Bool := ok (h ++ [.lane 5 a])

def T : Verdict := .taken
def R (w : Why) : Verdict := .refused w

def h0 : List Act := [mk (pers 1) 10 1]
def full : Right := ⟨5, true, true, true⟩
/-- Person 1 gives person 4 every right on part 5 (`G`). -/
def give4 : Act := bGive (pers 1) 20 S (.person 4) full
def G : Id := mid (pers 1) 20

#guard bD.ok
#guard ok (L h0) && vs (L h0) == [T]

-- theBaseJudgesAnActByItsNewestPolicy: the base has two points after person
-- 4's key; an act stamped at point 0 is judged as at point 2 by the newest
-- policy alone, taken (person 5's first key) and refused (person 5 into person 4's
-- record)
def hK : List Arrival := [.base (addKey 4 40 44)]
#guard ok hK && bvs hK == [T] && (baseOf hK).length == 2
#guard [addKey 5 41 45, addKey 5 42 46 4].all (fun a =>
  let x := (wOf hK).base
  -- edition 4 (D10), law 5: stamped at the newest point that exists
  (baseStep t5 x a).1 == x.1.step t5 [policyOf x.1.state] (a.atBasePoint (x.2.length - 1)))
#guard bvs (hK ++ [.base (addKey 5 41 45)]) == [T, T] &&
  bvs (hK ++ [.base (addKey 5 42 46 4)]) == [T, R .backed]

-- anActComesThroughALiveSignInWay: way 7 is the base's, way 8 is none;
-- `:system` writes no row
#guard let h := L (h0 ++ [bRow (pers 1) 20 [S], bRow (pers 1 8) 21 [S] 1 2,
    bRow ⟨.system, 7, 0, none, false⟩ 22 [S] 1 3])
  ok h && vs h == [T, T, R .backed, R .live]
-- the hypotheses hold together: the next act, taken, through way 7
#guard let a := bRow (pers 1) 20 [S]
  nextAt (L h0) a && judge t5 (baseOf (L h0)) (lineOf (L h0)).state a == T &&
  (policyFor (baseOf (L h0)) (lineOf (L h0)).state a).ways.contains 7

-- aTakenRowMeetsEveryRule: the part's rule refuses a 9 and takes a 3; the
-- base's global rule, set at point 1, refuses a 12 and takes a 3
def rule5 : Act := bControl (pers 1) 20 S 5 .rule (.rule (.valueAtMost 5))
#guard let h := L (h0 ++ [rule5, bRow (pers 1) 21 [S] 9 1, bRow (pers 1) 22 [S] 3 2])
  ok h && vs h == [T, T, R .rule, T]
def hG : List Arrival :=
  [.base (gVoice 30 (gRule 31 (.valueAtMost 9) [])),
   .base (gRule 31 (.valueAtMost 9) [mid (pers 1) 30])] ++ L h0
#guard let h := hG ++ L [{ bRow (pers 1) 21 [S] 12 1 with stamp := { base := 1 } },
    { bRow (pers 1) 22 [S] 3 2 with stamp := { base := 1 } }]
  ok h && bvs h == [T, T] && vs h == [T, R .rule, T]
#guard let a := bRow (pers 1) 22 [S] 3 2
  let h := L (h0 ++ [rule5])
  nextAt h a && judge t5 (baseOf h) (lineOf h).state a == T

-- aTakenWriteIsWithinTheLimitInForce: under a limit of 1 on part 5, the first
-- row is taken and the second refused
def limit1 : Act := bControl (pers 1) 20 S 5 .limit (.num 1)
#guard let h := L (h0 ++ [limit1, bRow (pers 1) 21 [S] 1 1, bRow (pers 1) 22 [S] 3 2])
  ok h && vs h == [T, T, T, R .limit]
-- the hypotheses hold together: the first row, taken, within the limit
#guard let h := L (h0 ++ [limit1])
  let a := bRow (pers 1) 21 [S]
  let l := lineOf h
  nextAt h a && l.answer t5 (baseOf h) a == .judged T &&
  Laws.writesCountedTo (baseOf h) l (.part 5)
    (Laws.countedTo (policyFor (baseOf h) l.state a) l.state.started a) + 1 ≤ 1
-- the breaker's history (run 4, `.lake/scratch/B_Judging/r4break.lean`, law
-- 43): under a limit of 1, person 1 lends her right to agent ⟨4, 9⟩, kept for
-- nobody; the agent's first row is counted to the agent itself, as the core's
-- `actRoot` has it, not to person 1 at the root of the lend: within the limit
-- and taken; its second row is refused
def ag : Sender := { who := .agent ⟨4, 9⟩, verifier := 7 }
def lend9 : Act :=
  { id := aid (pers 1) 61, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) 61, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right full), src := some S, hangs := true }],
    standsOn := [S] }
def hLim : List Arrival := L (h0 ++ [bControl (pers 1) 60 S 5 .limit (.num 1), lend9])
#guard let a := bRow ag 62 [mid (pers 1) 61]
  let l := lineOf hLim
  let pol := policyFor (baseOf hLim) l.state a
  nextAt hLim a && l.answer t5 (baseOf hLim) a == .judged T &&
  Laws.countedTo pol l.state.started a == .agent ⟨4, 9⟩ &&
  Laws.countedTo pol l.state.started a == actRoot a l.state.started pol.agents &&
  Laws.writesCountedTo (baseOf hLim) l (.part 5) (Laws.countedTo pol l.state.started a) + 1 ≤ 1
#guard let h := hLim ++ L [bRow ag 62 [mid (pers 1) 61], bRow ag 63 [mid (pers 1) 61] 1 2]
  ok h && vs h == [T, T, T, T, R .limit]

-- aGlobalRuleLooksOnlyAtTheAct: the base takes a global rule that looks only
-- at the act and not one that reads a part; a lane refuses one in the code's
-- name
#guard ok hG && bvs hG == [T, T]
#guard bvs [.base (gVoice 30 (gRule 31 (.rowsAtMost 9) [])),
  .base (gRule 31 (.rowsAtMost 9) [mid (pers 1) 30])] == [T, R .backed]
#guard let h := L (h0 ++ [bControl (pers 1) 20 S 5 .globalRule (.rule (.valueAtMost 9))])
  ok h && vs h == [T, R .code] && !inBase t5 (lineOf (L h0)).state.started

-- anIdComesFromItsSenderAndItsCause: person 4 under person 1's id is refused
-- in the code's name; the row's item is kept under its act's id and index,
-- not under the id the act wrote; the same act sent again gets the same ids
def row20 : Act := bRow (pers 1) 20 [S]
#guard let h := L (h0 ++ [row20, { bRow (pers 1) 21 [S] 1 2 with sender := pers 4 }])
  ok h && vs h == [T, T, R .code]
#guard let a : Act := { row20 with starts := row20.starts.map (fun st => { st with id := 999 }) }
  let l := lineOf (L (h0 ++ [a]))
  vs (L (h0 ++ [a])) == [T, T] &&
  (find l.state.started (itemId a.id 0)).any (·.kind == .row) && (find l.state.started 999).isNone
#guard let a' : Act := { row20 with stamp := { base := 0, time := 9 } }
  row20.sent == a'.sent &&
  (t5.idsOf row20).starts.map (·.id) == (t5.idsOf a').starts.map (·.id) &&
  (t5.idsOf row20).starts.map (·.id) == [itemId row20.id 0]
#guard nextAt (L h0) row20 && (lineOf (L h0)).answer t5 (baseOf (L h0)) row20 == .judged T

-- nobodyElseUsesHerIds: row 20 sent again is answered again, another thing
-- under its id gets the word; neither changes the line
#guard let h := L (h0 ++ [row20])
  let l := lineOf h
  let other := bRow (pers 1) 20 [S] 2
  nextAt h row20 && l.answer t5 (baseOf h) row20 == .again T &&
  l.step t5 (baseOf h) row20 == l &&
  nextAt h other && l.answer t5 (baseOf h) other == .used && l.step t5 (baseOf h) other == l
-- and a fresh id is judged
#guard let h := L (h0 ++ [row20])
  (lineOf h).answer t5 (baseOf h) (bRow (pers 1) 21 [S] 1 2) == .judged T

-- anIdIsMadeForItsLane: the line's ids hold lane 0 (its making act's); a row
-- under lane 0 is taken, one under lane 7 refused in the code's name
#guard let h := L (h0 ++ [row20, bRow (pers 1) 21 [S] 1 2 7])
  ok h && vs h == [T, T, R .code]
#guard let h := L h0
  nextAt h row20 && (lineOf h).answer t5 (baseOf h) row20 == .judged T &&
  (lineOf h).record.all (fun j => j.verdict != T || j.act.id.lane? == some 0)

-- aBasePointCountsTheActsThatChangeThePolicy: a taken key in a person's
-- record adds a point, the policy after it; a refused one adds none
#guard (baseOf hK).length == 2 && (baseOf hK).getLast? == some (policyOf (wOf hK).base.1.state)
#guard let h := [Arrival.base (addKey 5 40 44 4)]
  ok h && bvs h == [R .backed] && (baseOf h).length == 1 &&
  policyOf (wOf h).base.1.state == policyOf bD.state

-- anActStandsOnlyOnRightsSheHolds: person 4 on G is taken; on person 1's
-- ownership (not hers) and on an id that is not there, refused in the same
-- words; on nothing, refused `.backed`; on G and a row, refused
#guard let h := L (h0 ++ [give4, bRow (pers 4) 21 [G], bRow (pers 4) 22 [S] 1 2,
    bRow (pers 4) 23 [mid (pers 1) 999] 1 3, bRow (pers 4) 24 [] 1 4,
    bRow (pers 4) 25 [G, mid (pers 4) 21] 1 5])
  ok h && vs h == [T, T, T, R .live, R .live, R .backed, R .live]
#guard let h := L (h0 ++ [give4])
  let a := bRow (pers 4) 21 [G]
  nextAt h a && judge t5 (baseOf h) (lineOf h).state a == T

-- aVerdictReadsHerStandingOnlyFromTheIdsItNames: a see right of person 4's
-- under a new id, counted to person 1, changes neither her taken row on G nor
-- her refused row on nothing
def seeOf4 : Item :=
  { id := mid (pers 1) 77, kind := .given, holder := .person 4,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
#guard let h := L (h0 ++ [give4])
  let s := (lineOf h).state
  let b := baseOf h
  let it := seeOf4
  [bRow (pers 4) 21 [G], bRow (pers 4) 22 [] 1 2].all (fun a =>
    nextAt h a &&
    !(s.started.map (·.id)).contains it.id && !s.ended.contains it.id && !a.named.contains it.id &&
    it.id.act != a.id && s.started.all (·.src != some it.id) &&
    it.root != actRoot a s.started (policyFor b s a).agents &&
    judge t5 b { s with started := s.started ++ [it] } a == judge t5 b s a) &&
  judge t5 b s (bRow (pers 4) 21 [G]) == T && judge t5 b s (bRow (pers 4) 22 [] 1 2) == R .backed

end Machine.LawsPairs.B4

/-! Neon's histories of run 4 (`R4/check-neon-3.md`, breaks 6 and 13;
`proofs/.lake/scratch/neon-3/Break_A_B.lean`), held as pairs: each is a case
the mended statement speaks of, where neon's mutant answers otherwise. -/
namespace Machine.LawsPairsNeon3B

open Machine Machine.Laws Machine.ReachedExamples

def seat1 : Id := seatOf (pers 1) 10

-- anActStandsOnlyOnRightsSheHolds (break 6, the one refusal): person 4 stands
-- on person 1's limit, an item not hers and not a right: refused `.live`, as
-- an id not there (neon's `judgeM_B_leak` answered `.backed`)
def lim1B : Act :=
  let i : ActId := .picked (.person 1) 0 21
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 5), slot := some (0, 0) }],
    standsOn := [seat1] }
def limIdB : Id := ⟨.picked (.person 1) 0 21, 0⟩
def hLimB : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 lim1B]
def lLimB : Line := laneOf Table.v5 hLimB
def bLimB : BaseRecord := (wOf Table.v5 hLimB).base.2
def probeLim : Act :=
  let i : ActId := .picked (.person 4) 0 80
  { id := i, sender := pers 4, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some limIdB }],
    standsOn := [limIdB] }
def probeMissing : Act :=
  { probeLim with standsOn := [⟨.picked (.person 1) 0 999, 0⟩] }

#guard ok Table.v5 hLimB && allTaken lLimB &&
  (find lLimB.state.started limIdB).any (fun it => it.kind == .limit && !namesAsHers probeLim it) &&
  judge Table.v5 bLimB lLimB.state probeLim == .refused .live &&
  judge Table.v5 bLimB lLimB.state probeMissing == .refused .live

-- anActStandsOnlyOnRightsSheHolds (break 6, C3): in a reached draft lane the
-- lane starts and ends an item under the id of the base's lend to the agent;
-- the agent's write on that id is refused `.live` (neon's `judgeM_B_c3` took
-- it): the id is started, so the draft's standing does not reach it
def draftSeat4 : Id := seatOf ag9 10
def lendMkId : Id := ⟨.picked (.person 4) 0 672, 0⟩
def clashGive : Act :=
  let i : ActId := .picked (.person 4) 0 672
  { id := i, sender := pers 4, place := .part 5, stamp := { base := 3 },
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some draftSeat4,
                 hangs := true }],
    standsOn := [draftSeat4] }
def endClash : Act :=
  let i : ActId := .picked (.person 4) 0 673
  { id := i, sender := pers 4, place := .part 5, stamp := { base := 3 },
    ends := [lendMkId], standsOn := [draftSeat4] }
def hDraftClash : List Arrival := hDraft ++ [.lane 5 clashGive, .lane 5 endClash]
def lDC : Line := laneOf Table.v5 hDraftClash
def bDC : BaseRecord := (wOf Table.v5 hDraftClash).base.2
def agWriteClash : Act :=
  let i : ActId := .picked (.agent ⟨4, 9⟩) 0 90
  { id := i, sender := ag9, place := .part 5, stamp := { base := 3 },
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .agent ⟨4, 9⟩,
                 payload := .body (.row (.value 42)), slot := some (2, 2), src := some lendMkId }],
    standsOn := [lendMkId] }

#guard ok Table.v5 hDraftClash && allTaken lDC &&
  (find lDC.state.started lendMkId).isSome &&
  !stands lDC.state.started lDC.state.ended lendMkId &&
  (draftStanding (policyFor bDC lDC.state agWriteClash) lDC.state agWriteClash).contains lendMkId &&
  judge Table.v5 bDC lDC.state agWriteClash == .refused .live

-- nobodyElseUsesHerIds (break 13): person 1 sends an act under person 4's id:
-- refused, and what the line holds under that id is as before (neon's
-- `ansM_noIdsOnce` took it); her own act under it is then judged
def bobUnderAliceId : Act :=
  { id := .picked (.person 4) 0 99, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨.picked (.person 4) 0 99, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 7)), slot := some (3, 3), src := some seat1 }],
    standsOn := [seat1] }
def lW : Line := laneOf Table.v5 hWrite
def bW : BaseRecord := (wOf Table.v5 hWrite).base.2

#guard lW.answer Table.v5 bW bobUnderAliceId == .judged (.refused .code) &&
  (lW.step Table.v5 bW bobUnderAliceId).held bobUnderAliceId.id == lW.held bobUnderAliceId.id &&
  (lW.step Table.v5 bW bobUnderAliceId).held bobUnderAliceId.id == none

end Machine.LawsPairsNeon3B

/-! ## Run 5: pairs of the statements changed on edition 4, on reached lines
from the empty base (D1): `ReachedExamples.firstActs` (person 1's first key,
seat, voice and way 7, then the door's entries for persons 1 and 4), then
lane 5 made at the base's newest point, 4, with ids picked at lane 5 (D2). -/

namespace Machine.LawsPairs.B5

open Machine Machine.ReachedExamples

def t5 : Table := Table.v5
def at4 (a : Act) : Act := { a with stamp := { base := 4 } }
def i5 (p v : Nat) : ActId := .picked (.person p) 5 v
def seat5 : Id := ⟨i5 1 10, 1⟩
def make5 : Arrival := .lane 5 (mk5 (pers 1) 10 1 4)
def lastTaken (vs : List Verdict) : Bool := vs.getLast? == some .taken
def bOf (h : List Arrival) : BaseRecord := (wE t5 h).base.2
def baseLine (h : List Arrival) : Line := (wE t5 h).base.1

-- theBaseJudgesAnActByItsNewestPolicy (D10): at the reached base after the
-- first acts, the door's entry for person 7 through way 7 is taken and one
-- through way 8 refused; both are judged as if stamped at the newest point
def door8 : Act := { door 7 9 with sender := { who := .system, verifier := 8 } }
#guard okE t5 [] &&
  let x := (wE t5 []).base
  [door 7 8, door8].all fun a =>
    (baseStep t5 x a).1 == x.1.step t5 [policyOf x.1.state] (a.atBasePoint (x.2.length - 1))
#guard lastTaken (baseLine [.base (door 7 8)]).verdicts &&
  !lastTaken (baseLine [.base door8]).verdicts

-- anActComesThroughALiveSignInWay (law 23, D1): person 1's second key, signed
-- with key 11, is taken through way 7 and refused with the deploy's outcome
-- (the lock closed when way 7 was added); in the empty base, after her first
-- key, person 4's first key with the deploy's outcome is refused (not the
-- first owner); the first acts themselves are taken with it
def key12 (s : Sender) : Act :=
  { id := p1 9, sender := s, place := .person 1,
    starts := [{ id := ⟨p1 9, 0⟩, kind := .key, holder := .person 1, payload := .body (.num 12) }] }
#guard lastTaken (baseLine [.base (key12 { who := .person 1, verifier := 7, key := some 11 })]).verdicts &&
  !lastTaken (baseLine [.base (key12 (atDeploy (some 11)))]).verdicts
def firstKey4 : Act :=
  let i : ActId := .picked (.person 4) 0 1
  { id := i, sender := { who := .person 4, deploy := true }, place := .person 4,
    starts := [{ id := ⟨i, 0⟩, kind := .key, holder := .person 4, payload := .body (.num 44) }] }
#guard (Whole.run t5 (Whole.empty t5 [5]) [.base firstKey1, .base firstKey4]).base.1.verdicts.map
  (· == .taken) == [true, false]
-- the hypotheses hold together: the empty base, her first key next, taken,
-- with the deploy's outcome and no started item
#guard let s : State := { line := .base }
  Whole.pointsExist t5 (Whole.empty t5 [5]) [.base firstKey1] &&
  judge t5 [policyOf s] s firstKey1 == .taken && firstKey1.sender.deploy && s.started.isEmpty

-- aTakenWriteIsWithinTheLimitInForce (D11, law 51): under a limit of 2,
-- person 1 gives two writes and ends both; a third give is taken (nothing
-- stands); without the ends the third is refused `.limit`
def limit2 : Act := at4
  { id := i5 1 20, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i5 1 20, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 2), slot := some (0, 0) }], standsOn := [seat5] }
def give (v q : Nat) : Act := at4
  { id := i5 1 v, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i5 1 v, 0⟩, kind := .given, holder := .person q,
                 payload := .body (.right B4.full), src := some seat5 }], standsOn := [seat5] }
def endIt (v : Nat) (i : Id) : Act := at4
  { id := i5 1 v, sender := pers 1, place := .part 5, ends := [i], standsOn := [seat5] }
def hEnded : List Arrival :=
  [make5, .lane 5 limit2, .lane 5 (give 21 4), .lane 5 (give 22 5),
   .lane 5 (endIt 23 ⟨i5 1 21, 0⟩), .lane 5 (endIt 24 ⟨i5 1 22, 0⟩)]
def hHeld : List Arrival := [make5, .lane 5 limit2, .lane 5 (give 21 4), .lane 5 (give 22 5)]
#guard okE t5 (hEnded ++ [.lane 5 (give 25 6)]) &&
  allTaken (laneE t5 (hEnded ++ [.lane 5 (give 25 6)])) &&
  (laneE t5 (hHeld ++ [.lane 5 (give 25 6)])).verdicts.getLast? == some (.refused .limit)
-- the hypotheses hold together: the third give is next and taken, nothing of
-- hers stands in part 5, and the limit there is 2
#guard let l := laneE t5 hEnded
  let b := bOf hEnded
  l.answer t5 b (give 25 6) == .judged .taken &&
  Laws.writesCountedTo b l (.part 5) (.person 1) == 0 &&
  Laws.writesCountedTo b (laneE t5 hHeld) (.part 5) (.person 1) == 2 &&
  l.state.limitOf (.part 5) == some 2

-- aGlobalRuleLooksOnlyAtTheAct (D2): owner 1 sets a global rule on her voice
-- at the base: taken; the same rule sent at lane 5: refused
def sgn : Sender := { who := .person 1, verifier := 7, key := some 11 }
def gRule (on : List Id) : Act :=
  { id := p1 11, sender := sgn, place := .policy,
    starts := [{ id := ⟨p1 11, 0⟩, kind := .globalRule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 9)), slot := some (0, 0) }], standsOn := on }
def gVoice : Act :=
  { id := p1 10, sender := sgn, place := .fixed,
    starts := [{ id := ⟨p1 10, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (gRule [])) (some state1), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def gRule5 : Act := at4
  { id := i5 1 11, sender := pers 1, place := .policy,
    starts := [{ id := ⟨i5 1 11, 0⟩, kind := .globalRule, holder := .person 1,
                 payload := .body (.rule (.valueAtMost 9)), slot := some (0, 0) }],
    standsOn := [seat5] }
#guard okE t5 [.base gVoice, .base (gRule [⟨p1 10, 0⟩])] &&
  allTaken (baseLine [.base gVoice, .base (gRule [⟨p1 10, 0⟩])]) &&
  !lastTaken (laneE t5 [make5, .lane 5 gRule5]).verdicts
#guard let h := [Arrival.base gVoice]
  (baseLine h).state.line == .base &&
  judge t5 (bOf h) (baseLine h).state
    ((gRule [⟨p1 10, 0⟩]).atBasePoint ((bOf h).length - 1)) == .taken

-- anIdIsMadeForItsLane (D2): lane 5's making act picked at lane 5 is taken,
-- and picked at lane 0 refused in the code's name; at the base, person 1's
-- second key picked at lane 5 is refused in the code's name
#guard (laneE t5 [make5]).verdicts == [.taken] &&
  (laneE t5 [.lane 5 { mk5 (pers 1) 10 1 4 with id := .picked (.person 1) 0 10 }]).verdicts ==
    [.refused .code] &&
  (baseLine [.base { key12 sgn with id := .picked (.person 1) 5 9 }]).verdicts.getLast? ==
    some (.refused .code)
-- the hypotheses hold together: the lane says it is lane 5, and the next
-- act, a row picked at lane 5, is taken
def row1 : Act := at4
  { id := i5 1 30, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i5 1 30, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some seat5 }],
    standsOn := [seat5] }
#guard (laneE t5 [make5]).state.line == .lane 5 &&
  (laneE t5 [make5]).answer t5 (bOf [make5]) row1 == .judged .taken

-- aVerdictReadsHerStandingOnlyFromTheIdsItNames: a give to person 4 of every
-- right on part 5 that her row does not name, counted to another root, does
-- not make her row taken; person 1's row stays taken beside one more give of
-- hers she does not name
def row4 : Act := at4
  { id := i5 4 30, sender := pers 4, place := .part 5,
    starts := [{ id := ⟨i5 4 30, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, 1) }] }
def extra (q : Nat) : Item :=
  { id := ⟨i5 1 77, 0⟩, kind := .given, holder := .person q, payload := .body (.right B4.full),
    src := some seat5, place := .part 5, root := .person 9 }
#guard let l := laneE t5 [make5]
  let b := bOf [make5]
  [(row4, 4), (row1, 1)].all fun (a, q) =>
    let s' := { l.state with started := l.state.started ++ [extra q] }
    judge t5 b s' a == judge t5 b l.state a &&
      (extra q).root != actRoot a l.state.started (policyFor b l.state a).agents
#guard judge t5 (bOf [make5]) (laneE t5 [make5]).state row4 != .taken &&
  judge t5 (bOf [make5]) (laneE t5 [make5]).state row1 == .taken &&
  okE t5 [make5, .lane 5 row4]
-- the give above sits where the table says a give sits
#guard [4, 1].all fun q => (t5.entry (extra q).kind).sits.admits (extra q).place

-- aVerdictReadsHerStandingOnlyFromTheIdsItNames, after the break (run 5).
-- (1) The breaker's history: after person 1's first key, her seat act is
-- taken; a give of hers on the fixed path makes it refused, the same give on
-- part 5 does not. The give on the fixed path is no longer an added item of
-- the statement: a give does not sit on the fixed path.
/-- the empty base and a history from it (not `wE`, which runs the first acts) -/
def wK (h : List Arrival) : Whole := Whole.run t5 (Whole.empty t5 [5]) h
def seatK : Act := { seated1 with stamp := { base := (wK [.base firstKey1]).base.2.length - 1 } }
def giveFixed : Item :=
  { id := ⟨.picked (.person 9) 0 999, 0⟩, kind := .given, holder := .person 1,
    payload := .body (.right ⟨5, true, false, false⟩), place := .fixed, root := .system }
#guard let l := (wK [.base firstKey1]).base.1
  let b := (wK [.base firstKey1]).base.2
  judge t5 b l.state seatK == .taken &&
    judge t5 b { l.state with started := l.state.started ++ [giveFixed] } seatK ==
      .refused .backed &&
    judge t5 b { l.state with started := l.state.started ++ [{ giveFixed with place := .part 5 }] }
      seatK == .taken &&
    !(t5.entry giveFixed.kind).sits.admits giveFixed.place &&
    (t5.entry giveFixed.kind).sits.admits (.part 5)
-- (2) The carve-out is only an act that starts an owner state: her voice on
-- the fixed path, after her seat, is taken with and without one more
-- ownership of hers that it does not name, and is now one of the statement's
-- acts; her seat act, which starts an owner state, is moved by one, and is
-- left out.
def voiceS : Act :=
  { voiceFor7 with stamp := { base := (wK [.base firstKey1, .base seated1]).base.2.length - 1 } }
def ownAdded : Item :=
  { id := ⟨.picked (.person 9) 0 998, 0⟩, kind := .ownership, holder := .person 1,
    payload := .body .none, place := .fixed, root := .system }
#guard let h := [Arrival.base firstKey1, .base seated1]
  let l := (wK h).base.1
  let b := (wK h).base.2
  Whole.pointsExist t5 (Whole.empty t5 [5]) h && voiceS.place == .fixed &&
    voiceS.starts.all (fun st => st.kind != .ownerState) &&
    (t5.entry ownAdded.kind).sits.admits ownAdded.place &&
    ownAdded.root != actRoot voiceS l.state.started (policyFor b l.state voiceS).agents &&
    judge t5 b l.state voiceS == .taken &&
    judge t5 b { l.state with started := l.state.started ++ [ownAdded] } voiceS == .taken
#guard let l := (wK [.base firstKey1]).base.1
  let b := (wK [.base firstKey1]).base.2
  seatK.starts.any (fun st => st.kind == .ownerState) &&
    judge t5 b { l.state with started := l.state.started ++ [ownAdded] } seatK != .taken

end Machine.LawsPairs.B5

/-! ## B, after neon (run 5, stage 4)

Neon's histories (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`,
`WeakExtra.lean`), at lane 5 after the base's first acts. -/

namespace Machine.LawsPairs.B5N

open Machine Machine.ReachedExamples

def nS5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def nMk5 : Act := mk5 (pers 1) 10 1 4
def nW : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 nMk5])
def nB : BaseRecord := nW.base.2
def nL : Line := (nW.lanes.line 5).getD ⟨{}, []⟩
#guard nL.verdicts == [.taken]

-- anActComesThroughALiveSignInWay (W3): a stored reaction's act naming the
-- deploy, in a lane: none of the three cases holds of it now, so a judge
-- taking it fails the statement; the core refuses it here
def rogueRxDeploy : Act :=
  { id := .picked (.reaction 3) 5 99, sender := { who := .reaction 3, deploy := true },
    place := .part 5, stamp := { base := 4 }, starts := [] }
#guard rogueRxDeploy.sender.who.isReaction && rogueRxDeploy.sender.deploy &&
  nL.state.line != .base
#guard judge Table.v5 nB nL.state rogueRxDeploy == .refused .backed

-- aGlobalRuleLooksOnlyAtTheAct (W4): person 1's give starts no row, and the
-- base's global rules change nothing of its verdict (taken with none and with
-- one); neon's judge refusing it in the code's name when a rule exists differs
def giveP4 : Act :=
  { id := .picked (.person 1) 5 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some nS5 }],
    standsOn := [nS5] }
#guard judge Table.v5 (nB.map (fun p => { p with globalRules := [.valueAtMost 10] })) nL.state giveP4 ==
    judge Table.v5 nB nL.state giveP4 &&
  judge Table.v5 (nB.map (fun p => { p with globalRules := [] })) nL.state giveP4 == .taken

-- aVerdictReadsHerStandingOnlyFromTheIdsItNames (W5): a give to everyone of
-- write, which person 4 holds (`heldBy`) and the old words never added (its
-- holder is not her); added unnamed, her row naming nothing is refused as
-- before; neon's judge taking it whenever such a right exists differs
def evItem : Item :=
  { id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .given, holder := .everyone, place := .part 5,
    payload := .body (.right ⟨5, false, true, false⟩), src := some nS5 }
def p4BlindNoStand : Act :=
  { id := .picked (.person 4) 5 26, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 26, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 7)), slot := some (1, 1) }],
    standsOn := [] }
#guard evItem.heldBy (.person 4) && evItem.holder != (.person 4 : Party)
#guard judge Table.v5 nB { nL.state with started := nL.state.started ++ [evItem] } p4BlindNoStand ==
    judge Table.v5 nB nL.state p4BlindNoStand &&
  judge Table.v5 nB nL.state p4BlindNoStand == .refused .backed

-- aTakenWriteIsWithinTheLimitInForce (W21): reaction 3 writes in part 5 from
-- owner 1's lend there, naming person 4's lend on part 6 first; `countedTo`
-- now counts it to owner 1, who holds three counted writes on part 5 under a
-- limit of 1, and the core takes it: the statement is false on the frozen
-- core (`actRoot`, neon's `Bug2_ActRootHijack`), for the prover to show
def giveP4_p6 : Act :=
  { id := .picked (.person 1) 5 20, sender := pers 1, place := .part 6, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨6, false, true, true⟩), src := some nS5 }],
    standsOn := [nS5] }
def idGiveP4_p6 : Id := ⟨.picked (.person 1) 5 20, 0⟩
def lendP4ToRx_p6 : Act :=
  { id := .picked (.person 4) 5 21, sender := pers 4, place := .part 6, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 21, 0⟩, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨6, false, true, false⟩), src := some idGiveP4_p6, hangs := true }],
    standsOn := [idGiveP4_p6] }
def idLendP4ToRx_p6 : Id := ⟨.picked (.person 4) 5 21, 0⟩
def giveP4_p5 : Act :=
  { id := .picked (.person 1) 5 22, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 22, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some nS5 }],
    standsOn := [nS5] }
def lendP1ToRx_p5 : Act :=
  { id := .picked (.person 1) 5 23, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 23, 0⟩, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some nS5, hangs := true }],
    standsOn := [nS5] }
def idLendP1ToRx_p5 : Id := ⟨.picked (.person 1) 5 23, 0⟩
def trigRow_p5 : Act :=
  { id := .picked (.person 1) 5 24, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 24, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some nS5 }],
    standsOn := [nS5] }
def idTrig : ActId := .picked (.person 1) 5 24
def lim1_p5 : Act :=
  { id := .picked (.person 1) 5 25, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [nS5] }
def hSetup : List Arrival :=
  firstActs ++ [.lane 5 nMk5, .lane 5 giveP4_p6, .lane 5 lendP4ToRx_p6,
                .lane 5 giveP4_p5, .lane 5 lendP1ToRx_p5, .lane 5 trigRow_p5, .lane 5 lim1_p5]
def wSetup : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hSetup
def bSetup : BaseRecord := wSetup.base.2
def lSetup : Line := (wSetup.lanes.line 5).getD ⟨{}, []⟩
def rxWriteP4First : Act :=
  let i : ActId := .caused (.reaction 3) idTrig
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨idTrig, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some idLendP1ToRx_p5 }],
    standsOn := [idLendP4ToRx_p6, idLendP1ToRx_p5] }
#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) hSetup
#guard lSetup.verdicts == List.replicate 7 .taken
#guard Laws.countedTo (policyFor bSetup lSetup.state rxWriteP4First) lSetup.state.started rxWriteP4First ==
    .person 1 &&
  Laws.writesCountedTo bSetup lSetup (.part 5) (.person 1) == 3 &&
  lSetup.state.limitOf (.part 5) == some 1
#guard lSetup.answer Table.v5 bSetup rxWriteP4First == .judged .taken

end Machine.LawsPairs.B5N
