import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Machine.Laws.H_Reactions
import Machine.Statements

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## H. Reactions -/

/-- The table of the third pass with no check of a cause. -/
def noCauses : Table := { Table.v3 with causes := false }

-- aPersonIsNeverHeldBack: A's row sat in part 5; her next row goes into part
-- 6, and agent 9's row into part 5: each gets the answer it would get with no
-- check of a cause. A stored reaction's act with no cause does not.
#guard (lineOf [aRow]).answer .v3 b0 (rowIn 506 (me 1) 6 101 1) == .judged T
#guard (lineOf [aRow]).answer noCauses b0 (rowIn 506 (me 1) 6 101 1) == .judged T
#guard (lineOf [g1, g2]).answer .v3 b0 (rowIn 502 (agent 9) 5 302 2) == .judged T
#guard (lineOf [g1, g2]).answer noCauses b0 (rowIn 502 (agent 9) 5 302 2) == .judged T
#guard (lineOf hReact).answer .v3 b0 { fired with id := own (reaction 7) 9, cause := none } ==
  .judged (R .backed)

/-- A gives D write on part 5. -/
def giveW : Act := give 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩

/-- A lends D write on part 5. -/
def lendW : Act := lend 320 (me 1) 101 (.person 4) ⟨5, false, true, false⟩

/-- D's rows into four cells of part 5, standing on 320. -/
def dFour : List Act := [1, 2, 3, 4].map (fun c => rowIn (Id.ofNat (500 + c)) (me 4) 5 320 c)

-- oneCountAppliesToEveryParty: D writes on a right that A gave her. Her third
-- row is refused, and the count held against her is what her acts started.
#guard verdicts .v3 b0 lane3 ([limit2, giveW] ++ dFour) == [T, T, T, T, R .limit, R .limit]
#guard (run .v3 b0 lane3 ([limit2, giveW] ++ dFour)).countedTo (.person 4) (.part 5) == 2
-- the hypotheses hold together: D's second row is taken, starts a row, and the
-- limit in force is 2; her count before it is 1, and the row is counted to her
#guard (lineOf ([limit2, giveW] ++ dFour.take 1)).answer .v3 b0 (rowIn 502 (me 4) 5 320 2) == .judged T
#guard limitInForce (viewOf .v3 (stateOf ([limit2, giveW] ++ dFour.take 1)) (rowIn 502 (me 4) 5 320 2)).limit
  (policyFor b0 (stateOf ([limit2, giveW] ++ dFour.take 1)) (rowIn 502 (me 4) 5 320 2)).cap == some 2
#guard ((stateOf ([limit2, giveW] ++ dFour.take 1)).started.filter (fun it =>
  it.place == .part 5 && Laws.countedKind it.kind && it.root == .person 4)).length == 1
#guard ((stateOf ([limit2, giveW] ++ dFour.take 2)).started.drop
  (stateOf ([limit2, giveW] ++ dFour.take 1)).started.length).map (·.root) == [.person 4]
-- a count that the line began with is held too: from the state after D's two
-- rows, her third is refused
#guard verdicts .v3 b0 (stateOf ([limit2, giveW] ++ dFour.take 2)) [rowIn 503 (me 4) 5 320 3] == [R .limit]
-- A's lends to stored reactions in part 5 are counted to her: the third is
-- refused by the limit of 2
#guard verdicts .v3 b0 lane3 [limit2, install 330 7 5, install 331 8 5, install 334 9 5] ==
  [T, T, T, R .limit]
-- a refusal by the limit: D's third row, her count 2 with the row over 2
#guard Laws.heldCount (stateOf ([limit2, giveW] ++ dFour.take 2)) (.part 5) (.person 4) == 2
#guard (lineOf ([limit2, giveW] ++ dFour.take 2)).answer .v3 b0 (rowIn 503 (me 4) 5 320 3) ==
  .judged (R .limit)
-- (the core's break, for edition 3) hDrain: agent 9 holds B's lend on part 6
-- and A's on part 5, and writes into part 5 on A's lend naming B's first. The
-- law counts the row to A; the core counts it to B, and B's own row is refused
def hDrain : List Act :=
  [limit2,
   lend 320 (me 2) 102 (.agent 9) ⟨6, false, true, false⟩,
   lend 321 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩,
   { rowIn 501 (agent 9) 5 321 1 with standsOn := [320, 321] },
   { rowIn 502 (agent 9) 5 321 2 with standsOn := [320, 321] },
   rowIn 503 (me 2) 5 102 3,
   rowIn 504 (me 1) 5 101 4]
#guard verdicts .v3 b0 lane3 hDrain == [T, T, T, T, T, T, T]  -- edition 3: laws 43, 60 (C12), was R .limit for B's row
-- run 4, second mend: an agent of whom the base says nothing is counted to
-- itself (law 60), as the core's record roots below
#guard Laws.lawRoots { rowIn 501 (agent 9) 5 321 1 with standsOn := [320, 321] }
  (stateOf (hDrain.take 3)).started [] == [(agent 9).who]
#guard ((run .v3 b0 lane3 hDrain).record.map (·.root)).drop 3 ==
  [.agent 9, .agent 9, .person 2, .person 1]  -- edition 3: laws 43, 60 (C12), was .person 2 twice
-- (neon, run 3) a limit is per part: with the cap at 0, D's lend of a hand to
-- her agent sits at the policy and is taken; the statement asks nothing of it
def bCap0Ag : BaseRecord :=
  [{ ways := [7], signedIn := [1, 2, 3, 4], keys := [(1, 11), (2, 12), (3, 13)],
     cap := some 0, agents := [(9, 4)] }]
def handCap4 (vs : List Id) : Act :=
  { id := own (me 1) 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4, payload := .body (.piece .globalRule) }],
    standsOn := vs }
def hGiveHand : List Act :=
  [voice 811 1 101 (handCap4 []) (some 100) (some 11),
   voice 812 2 102 (handCap4 []) (some 100) (some 12),
   handCap4 [811, 812]]
def lendHandToAg9 : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
#guard (run .v3 bCap0Ag aBase3 hGiveHand).answer .v3 bCap0Ag lendHandToAg9 == .judged T
#guard lendHandToAg9.place.isPart == false
-- the same cap refuses a row in a part
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3 [rowIn 506 (me 1) 6 101 1] == [R .limit]
-- (the core's break, for edition 3) a release is not counted: after A's lend
-- and her release to reaction 7, her second lend is still taken, where a third
-- counted thing would be refused
#guard verdicts .v3 b0 lane3
  [limit2, install 330 7 5, release 332 (me 1) 101 7 5, install 331 8 5] == [T, T, T, R .limit]  -- edition 3: law 43 with K218 (C13), was T
-- an agent that borrows from D is held against D's count: D's lend and the
-- agent's first row fill it
#guard verdicts .v3 b0 lane3
  [limit2, g1, g2, rowIn 502 (agent 9) 5 302 2, rowIn 503 (agent 9) 5 302 3] ==
  [T, T, T, T, T]  -- edition 3: laws 43, 60 (C12), was R .limit
-- (fourth pass, the break mended, laws 43, 44): D writes on a right that A
-- lent her. Her rows are counted to her, by the judge as by the record: her
-- third is refused, and A's own row is then taken.
#guard verdicts .v3 b0 lane3 ([limit2, lendW] ++ dFour ++ [rowIn 600 (me 1) 5 101 9]) ==
  [T, T, T, T, R .limit, R .limit, T]
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).countedTo (.person 4) (.part 5) == 2
#guard (run .v3 b0 lane3 ([limit2, lendW] ++ dFour)).record.map (·.root) ==
  [.person 1, .person 1, .person 4, .person 4, .person 4, .person 4]
-- (fourth pass, the break mended): an agent that stands on rights from two
-- lenders, with no fact of whose it is, is held against the first and its
-- rows are counted to the first
#guard verdicts .v3 b0 lane3
  ([limit2, lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩,
    lend 321 (me 2) 102 (.agent 9) ⟨5, false, true, false⟩] ++
   [1, 2, 3, 4].map (fun c =>
     { rowIn (Id.ofNat (500 + c)) (agent 9) 5 321 c with standsOn := [320, 321] })) ==
  [T, T, T, T, T, R .limit, R .limit]  -- edition 3: laws 43, 60 (C12): counted to agent 9, was R .limit third

-- aChainOfLendsHasAMaximum: with the ceiling at 1, and with the number in the
-- base's policy at 1, the second lend in a chain is refused
#guard verdicts .v3 b0 lane3 [g1, g2, g3] == [T, T, T]
#guard verdicts (v3WithMaxChain 1) b0 lane3 [g1, g2, g3] == [T, T, R .backed]
#guard verdicts .v3 [{ pol0 with maxLends := some 1 }] lane3 [g1, g2, g3] == [T, T, R .backed]
#guard chainLength (stateOf [g1, g2]).started 302 == 1 &&
  chainLength (stateOf [g1, g2]).started 301 == 0
-- a release is a lend
#guard verdicts (v3WithMaxChain 1) b0 lane3 [g1, g2, release 332 (me 4) 301 7 5] == [T, T, T]
#guard verdicts (v3WithMaxChain 0) b0 lane3 [g1, release 332 (me 4) 301 7 5] == [T, R .backed]

-- storedCodeWritesOnlyWhereItsCauseSat: taken where its cause sat, and in
-- another part on A's release from the cause's part (the hypotheses hold
-- together); refused in another part with no release, and from a cause in
-- another lane even on a release
#guard (lineOf hReact).answer .v3 b0 fired == .judged T
#guard fired.cause.isSome && fired.cause.bind (·.place) == some (.part 5)
#guard ((lineOf hReact).held aRow.id).map (fun j => (j.verdict, j.act.place)) ==
  some (T, .part 5)
-- the starting state's releases hang and a person gave them
#guard (stateOf (hTwoParts ++ [release 332 (me 1) 101 7 5])).started.all (fun it =>
  it.kind != .release || (it.hangs && it.giver == some (.person 1)))
#guard (lineOf (hTwoParts ++ [release 332 (me 1) 101 7 5])).answer .v3 b0
  (react 543 7 aRow 6 331 1 [332]) == .judged T
#guard (lineOf hTwoParts).answer .v3 b0 (react 543 7 aRow 6 331) == .judged (R .backed)
#guard (lineOf [install 330 7 5, relA]).answer .v3 b0 fromAfar != .judged T

-- (neon, run 3; the core's break, for edition 3) hExfil: D (person 4) holds
-- see and write on part 0 and lends reaction 1 a release from it; A narrows
-- her right to no see. The reaction still writes into part 1 on the release,
-- though its giver may no longer see the source; the statement refuses it
def hExfil : List Act :=
  [{ id := own (me 1) 301, sender := me 1, place := .part 0,
     starts := [{ id := 301, kind := .given, holder := .person 4,
                  payload := .body (.right ⟨0, true, true, true⟩), src := some 101 }],
     standsOn := [101] },
   { id := own (me 4) 302, sender := me 4, place := .part 0,
     starts := [{ id := 302, kind := .release, holder := .reaction 1,
                  payload := .body (.right ⟨0, true, false, false⟩), src := some 301, hangs := true }],
     standsOn := [301] },
   { id := own (me 1) 303, sender := me 1, place := .part 1,
     starts := [{ id := 303, kind := .lent, holder := .reaction 1,
                  payload := .body (.right ⟨1, false, true, false⟩), src := some 101, hangs := true }],
     standsOn := [101] },
   { id := own (me 1) 304, sender := me 1, place := .part 0,
     starts := [{ id := 304, kind := .narrowing, holder := .person 4,
                  payload := .body (.right ⟨0, false, true, true⟩), src := some 301 }],
     standsOn := [101] },
   rowIn 500 (me 1) 0 101 1 42]
def exfilAct : Act :=
  { id := .caused (.reaction 1) (rowIn 500 (me 1) 0 101 1 42).id,
    sender := { who := .reaction 1, verifier := 0 }, place := .part 1,
    starts := [{ id := 501, kind := .row, holder := .reaction 1,
                 payload := .body (.row (.value 42)), slot := some (1, 1), src := some 303 }],
    standsOn := [302, 303],
    cause := some { act := (rowIn 500 (me 1) 0 101 1 42).id, place := some (.part 0), depth := 1 } }
#guard (lineOf hExfil).answer .v3 b0 exfilAct == .judged (R .backed)  -- edition 3: law 45 (C10), was .judged T
#guard maySee (stateOf hExfil) (.person 4) (.part 0) == false
-- before the narrowing her see stands, and the giver may see the source
#guard maySee (stateOf (hExfil.take 3)) (.person 4) (.part 0) == true
-- on the twin release history above, A may see part 5 and 101 still gives see
#guard maySee (stateOf (hTwoParts ++ [release 332 (me 1) 101 7 5])) (.person 1) (.part 5) == true

end Machine.LawsPairs

/-! ## H on reached lines (run 4, stage 3)

Each statement's pair at lane 5 of a machine a `Deploy.ok` deploy begins
(`ok t h` is the Bool half of `ReachedWhole`; `point t h a` the Bool half of
`nextActAt` at a lane: the act's point is in the base's record). Ids are
written as `Table.v5` makes them (`⟨act id, index⟩`), so one history serves
`Table.v3` and `Table.v5`. Person 1 makes the lane and owns it (seat `S`);
persons 4 and 5 have signed in; person 1 gives person 4 every right on part 5
(`G`). Probe: `proofs/.lake/scratch/H_I/probe.lean`. -/

namespace Machine.LawsPairs.H4

open Machine Machine.Laws

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def rx (r : Nat) : Sender := { who := .reaction r, verifier := 0 }
def eD : Deploy :=
  { seats := [⟨101, 1, 1⟩], T := 1, stateId := 100, ways := [(90, 7)],
    keys := [(91, 1, 11)], persons := [(94, 1), (97, 4), (98, 5)] }
def aid (s : Sender) (v : Nat) : ActId := .picked s.who 0 v
def mid (s : Sender) (v : Nat) (i : Nat := 0) : Id := ⟨aid s v, i⟩
def mk (s : Sender) (v owner : Nat) : Act :=
  let i := aid s v
  { id := i, sender := s, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .lane, holder := .person owner, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownership, holder := .person owner, payload := .body .none },
               { id := ⟨i, 2⟩, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨⟨i, 1⟩, owner, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def S : Id := mid (pers 1) 10 1
def give (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
def lend (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }
def row (s : Sender) (v part cell : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, cell), src := some src }], standsOn := [src] }
def control (s : Sender) (v : Nat) (seat : Id) (part : Nat) (k : Kind) (b : Body) : Act :=
  { id := aid s v, sender := s, place := .part part,
    starts := [{ id := mid s v, kind := k, holder := s.who, payload := .body b, slot := some (0, 0) }],
    standsOn := [seat] }
/-- What the core's runner sends for reaction `r`, fired by `cause`. -/
def react (r : Nat) (cause : Act) (part : Nat) (src : Id) : Act :=
  let i : ActId := .caused (.reaction r) cause.id
  { id := i, sender := rx r, place := .part part,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction r,
                 payload := .body (.row (.value 1)), slot := some (2, 1), src := some src }],
    standsOn := [src], cause := some ⟨cause.id, some cause.place, 1⟩ }

def wOf (t : Table) (h : List Act) : Whole := Whole.run t (Whole.begin eD [5]) (h.map (.lane 5))
def ok (t : Table) (h : List Act) : Bool :=
  eD.ok && Whole.pointsExist t (Whole.begin eD [5]) (h.map (.lane 5))
def lineOf (t : Table) (h : List Act) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def bOf (t : Table) (h : List Act) : BaseRecord := (wOf t h).base.2
def vs (t : Table) (h : List Act) : List Verdict := (lineOf t h).verdicts
def point (t : Table) (h : List Act) (a : Act) : Bool :=
  ok t h && decide ((judgingPoint t (lineOf t h).state a).base < (bOf t h).length)
def tables : List Table := [Table.v3, Table.v5]

def full : Right := ⟨5, true, true, true⟩
def h0 : List Act := [mk (pers 1) 10 1]
def G : Id := mid (pers 1) 20
def hG : List Act := h0 ++ [give (pers 1) 20 S (.person 4) full]

-- aPersonIsNeverHeldBack: person 4's row on G is taken, person 5's (no right)
-- refused; each gets the answer it would get with no check of a cause
def r4 := row (pers 4) 40 5 1 G
def r5 := row (pers 5) 40 5 1 G
#guard tables.all fun t => point t hG r4 && vs t (hG ++ [r4]) == [.taken, .taken, .taken]
#guard tables.all fun t => vs t (hG ++ [r5]) == [.taken, .taken, .refused .live]
#guard [r4, r5].all fun a =>
  (lineOf .v5 hG).answer .v5 (bOf .v5 hG) a ==
    (lineOf .v5 hG).answer { Table.v5 with causes := false } (bOf .v5 hG) a
#guard (lineOf .v5 hG).answer .v5 (bOf .v5 hG) r4 == .judged .taken

-- oneCountAppliesToEveryParty: person 1 sets a limit of 1 on part 5; person
-- 4's first row is taken, her second refused by the limit
def lim := control (pers 1) 30 S 5 .limit (.num 1)
def hL : List Act := hG ++ [lim]
def r4b := row (pers 4) 41 5 2 G
#guard tables.all fun t => ok t (hL ++ [r4, r4b]) &&
  vs t (hL ++ [r4, r4b]) == [.taken, .taken, .taken, .taken, .refused .limit]
-- the hypotheses hold together: the next act is at a reached line, taken,
-- starts one counted thing in a part, the limit in force is 1, her count 0
#guard point .v5 hL r4 && (lineOf .v5 hL).answer .v5 (bOf .v5 hL) r4 == .judged .taken &&
  limitInForce (viewOf Table.v5 (lineOf .v5 hL).state r4
      ((bOf .v5 hL).at (judgingPoint Table.v5 (lineOf .v5 hL).state r4).base).agents).limit
    (policyFor (bOf .v5 hL) (lineOf .v5 hL).state r4).cap == some 1 &&
  heldCount (lineOf .v5 hL).state (.part 5) (.person 4) == 0
#guard point .v5 (hL ++ [r4]) r4b &&
  heldCount (lineOf .v5 (hL ++ [r4])).state (.part 5) (.person 4) == 1

-- aChainOfLendsHasAMaximum: person 4 lends person 5 from G; taken under a
-- ceiling of 8, refused under a ceiling of 0
def l45 := lend (pers 4) 50 G (.person 5) full
#guard point (v5WithMaxChain 8) hG l45 && vs (v5WithMaxChain 8) (hG ++ [l45]) == [.taken, .taken, .taken]
#guard vs (v5WithMaxChain 0) (hG ++ [l45]) == [.taken, .taken, .refused .backed]
#guard chainLength (lineOf (v5WithMaxChain 8) hG).state.started G + 1 ≤ 8

-- storedCodeWritesOnlyWhereItsCauseSat: person 1 lends reaction 1 see and
-- write on part 5 and writes a row there; the reaction's row in part 5 on its
-- lend is taken; one fired by a row the line does not hold, and one into
-- part 6 (no release), are refused
def cause := row (pers 1) 61 5 1 S
def hR : List Act := h0 ++ [lend (pers 1) 60 S (.reaction 1) ⟨5, true, true, false⟩, cause]
def rOk := react 1 cause 5 (mid (pers 1) 60)
#guard tables.all fun t => point t hR rOk && vs t (hR ++ [rOk]) == [.taken, .taken, .taken, .taken]
#guard tables.all fun t =>
  (vs t (hR ++ [react 1 (row (pers 1) 62 5 1 S) 5 (mid (pers 1) 60)])).getLast? == some (.refused .code)
#guard tables.all fun t =>
  (vs t (hR ++ [{ react 1 cause 6 (mid (pers 1) 60) with place := .part 6 }])).getLast? ==
    some (.refused .backed)
-- the hypotheses hold together: a cause, taken, at a reached line
#guard rOk.cause.isSome && (lineOf .v5 hR).answer .v5 (bOf .v5 hR) rOk == .judged .taken &&
  ((lineOf .v5 hR).held cause.id).any (·.verdict == .taken)

end Machine.LawsPairs.H4

/-! ### Run 4, stage 3, second mend: the breaker's two histories, now caught

On `Reached.lean`'s deploy `d1`, under `Table.v5`, the histories of
`.lake/scratch/H_Reactions/Break4.lean`. -/

namespace Machine.LawsPairs.H4b

open Machine Machine.Laws Machine.ReachedExamples

def seat1 : Id := seatOf (pers 1) 10
def ag49 : Party := .agent ⟨4, 9⟩

-- oneCountAppliesToEveryParty: owner 1 lends write on part 5 to agent
-- ⟨4, 9⟩, of whom the base says nothing; the agent's row is taken and the
-- core counts it to the agent. `lawRoots` now gives the agent, not person 1.
def lendId : Id := ⟨.picked (.person 1) 0 30, 0⟩
def lendAg : Act :=
  { id := .picked (.person 1) 0 30, sender := pers 1, place := .part 5,
    starts := [{ id := lendId, kind := .lent, holder := ag49,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def agRow : Act := wr ag9 40 lendId
def hist : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 lendAg]
def w0 : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hist
def b0 : BaseRecord := w0.base.2
def l0 : Line := (w0.lanes.line 5).getD ⟨{}, []⟩

#guard l0.record.map (·.verdict) == [.taken, .taken]
#guard l0.answer Table.v5 b0 agRow == .judged .taken
#guard lawRoots agRow l0.state.started (b0.at (judgingPoint Table.v5 l0.state agRow).base).agents
  == [ag49]
#guard ((l0.step Table.v5 b0 agRow).state.started.drop l0.state.started.length).map (·.root)
  == [ag49]

-- storedCodeWritesOnlyWhereItsCauseSat: owner 1 lends reaction 7 see and
-- write on part 6; the reaction's row into part 6 with no cause and no
-- release. The core refuses it; the new first clause forbids an answer that
-- takes it (a stored reaction's act with no cause).
def lendR : Id := ⟨.picked (.person 1) 0 31, 0⟩
def install7 : Act :=
  { id := .picked (.person 1) 0 31, sender := pers 1, place := .part 6,
    starts := [{ id := lendR, kind := .lent, holder := .reaction 7,
                 payload := .body (.right ⟨6, true, true, false⟩), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def uncaused : Act :=
  { id := .picked (.reaction 7) 0 60, sender := { who := .reaction 7 }, place := .part 6,
    starts := [{ id := ⟨.picked (.reaction 7) 0 60, 0⟩, kind := .row, holder := .reaction 7,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some lendR }],
    standsOn := [lendR] }
def histR : List Arrival := [.lane 5 (mk (pers 1) 10 1), .lane 5 install7]
def wR : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) histR
def bR : BaseRecord := wR.base.2
def lR : Line := (wR.lanes.line 5).getD ⟨{}, []⟩

#guard lR.record.map (·.verdict) == [.taken, .taken]
#guard lR.answer Table.v5 bR uncaused == .judged (.refused .backed)
-- the first clause, as a Bool: false of this act, so a taking of it breaks
-- the statement
#guard (!uncaused.sender.who.isReaction || uncaused.cause.isSome) == false

end Machine.LawsPairs.H4b

/-! After neon (break 5, checked in Lean). storedCodeWritesOnlyWhereItsCauseSat:
owner 1 gives reaction 7 a release on part 5 and lends it write on part 6,
narrows the release to one exact act of part 5, and writes a row on part 5
(the cause). Reaction 7's row into part 6, caused by that row, stands on the
narrowed release. The core refuses it (`released` asks `seesPart`). The
release clause as it now reads is false of it (the narrowed release does not
see part 5 whole), so an answer that takes it (neon's `answerM_H_B7`) breaks
the statement; under the old words (`.see` alone) it held. -/
namespace Machine.LawsPairs.HAfterNeon

open Machine Machine.Laws Machine.ReachedExamples

def s1G : Id := seatOf (pers 1) 10
def rel7Id : Id := ⟨.picked (.person 1) 0 40, 0⟩
def lend7P6Id : Id := ⟨.picked (.person 1) 0 41, 0⟩
def causeRowAct : Act :=
  let i : ActId := .picked (.person 1) 0 43
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 77) none), slot := some (1, 1), src := some s1G }],
    standsOn := [s1G] }
def giveRel7 : Act :=
  { id := .picked (.person 1) 0 40, sender := pers 1, place := .part 5,
    starts := [{ id := rel7Id, kind := .release, holder := .reaction 7,
                 payload := .body (.right ⟨.part 5, true, false, false⟩),
                 src := some s1G, hangs := true }],
    standsOn := [s1G] }
def lend7P6 : Act :=
  { id := .picked (.person 1) 0 41, sender := pers 1, place := .part 6,
    starts := [{ id := lend7P6Id, kind := .lent, holder := .reaction 7,
                 payload := .body (.right ⟨.part 6, false, true, false⟩),
                 src := some s1G, hangs := true }],
    standsOn := [s1G] }
def narRel7Exact : Act :=
  let i : ActId := .picked (.person 1) 0 42
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .narrowing, holder := .reaction 7,
                 payload := .body (.right ⟨.exact 5 ⟨[999]⟩, true, false, false⟩),
                 src := some rel7Id }],
    standsOn := [s1G] }
def hRelB7 : List Arrival :=
  [.lane 5 (mk (pers 1) 10 1), .lane 5 giveRel7, .lane 5 lend7P6, .lane 5 narRel7Exact,
   .lane 5 causeRowAct]
def bRelB7 : BaseRecord := (wOf Table.v5 hRelB7).base.2
def lRelB7 : Line := laneOf Table.v5 hRelB7
def exfilAct : Act :=
  let i : ActId := .caused (.reaction 7) causeRowAct.id
  { id := i, sender := { who := .reaction 7, verifier := 0 }, place := .part 6,
    cause := some { act := causeRowAct.id, place := some (.part 5), depth := 1 },
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 7,
                 payload := .body (.row (.value 77) none), slot := some (1, 1),
                 src := some lend7P6Id }],
    standsOn := [lend7P6Id, rel7Id] }

#guard ok Table.v5 hRelB7 && allTaken lRelB7
#guard lRelB7.answer Table.v5 bRelB7 exfilAct == .judged (.refused .backed)
-- the release it stands on, as its narrowing leaves it: `see` still true (the
-- old words held), but it no longer sees part 5 whole (the new words fail)
#guard ((find lRelB7.state.started rel7Id).map (fun it =>
  match it.payload with
  | .body (.right r) =>
    ((narrowedTo lRelB7.state.started it r).see, seesPart (narrowedTo lRelB7.state.started it r))
  | _ => (false, false))) == some (true, false)
-- and it is the only release the act stands on; the act is not in its cause's place
#guard (lRelB7.state.started.filter (fun it => exfilAct.standsOn.contains it.id &&
  it.kind == .release)).map (·.id) == [rel7Id]
#guard exfilAct.place != .part 5

end Machine.LawsPairs.HAfterNeon

/-! ### Run 5, stage 3 (edition 4): what still counts (law 51, D11)

`oneCountAppliesToEveryParty` reads `heldCount`, now of what still counts.
On the machine begun empty (`firstActs`, road (b)): person 1 makes lane 5 and
gives person 4 every right on part 5 (`G`). The try's history (K340): person 4
gives person 1 a see from `G` and ends it, a limit of 1 is set, and her row is
taken; without the end it is refused by the limit. And two histories on rows:
a row superseded by `:replaces` no longer counts; a row another person writes
into her cell without `:replaces` does not drop hers (law 39). -/

namespace Machine.LawsPairs.H5

open Machine Machine.Laws Machine.ReachedExamples

def lid (v : Nat) : ActId := .picked (.person 1) 5 v
def pid (v : Nat) : ActId := .picked (.person 4) 5 v
def S : Id := ⟨lid 10, 1⟩
def G : Id := ⟨lid 20, 0⟩
def full : Right := ⟨5, true, true, true⟩

def mkL : Act := mk5 (pers 1) 10 1 4
def giveG : Act :=
  { id := lid 20, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := G, kind := .given, holder := .person 4,
                 payload := .body (.right full), src := some S }], standsOn := [S] }
def give41 : Act :=
  { id := pid 50, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨pid 50, 0⟩, kind := .given, holder := .person 1,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some G }],
    standsOn := [G] }
def end41 : Act :=
  { id := pid 51, sender := pers 4, place := .part 5, stamp := { base := 4 },
    ends := [⟨pid 50, 0⟩], standsOn := [G] }
def lim (n : Nat) : Act :=
  { id := lid 30, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨lid 30, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num n), slot := some (0, 0) }], standsOn := [S] }
/-- Person 4's row into cell (1, `c`) of part 5, on `G`. -/
def row4 (v c : Nat) (rep : Option Id := none) : Act :=
  { id := pid v, sender := pers 4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨pid v, 0⟩, kind := .row, holder := .person 4,
                 payload := .body (.row (.value 1)), slot := some (1, c), src := some G,
                 replaces := rep }],
    standsOn := [G] }
/-- Person 1's row into cell (1, 1), without `:replaces`. -/
def row1 : Act :=
  { id := lid 70, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨lid 70, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 2)), slot := some (1, 1), src := some S }],
    standsOn := [S] }

def lanes (h : List Act) : List Arrival := h.map (Arrival.lane 5)
def agentsAt (h : List Act) (a : Act) : List (AgentId × Nat) :=
  ((wE Table.v5 (lanes h)).base.2.at
    (judgingPoint Table.v5 (laneE Table.v5 (lanes h)).state a).base).agents

def hEnded : List Act := [mkL, giveG, give41, end41, lim 1]
def hKept : List Act := [mkL, giveG, give41, lim 1]

-- taken: the permission she gave is ended, so nothing of hers that counts
-- stands; refused: without the end, the give still counts
#guard okE Table.v5 (lanes (hEnded ++ [row4 60 1])) &&
  (laneE Table.v5 (lanes (hEnded ++ [row4 60 1]))).verdicts == List.replicate 6 .taken
#guard (laneE Table.v5 (lanes (hKept ++ [row4 60 1]))).verdicts ==
  [.taken, .taken, .taken, .taken, .refused .limit]
-- the hypotheses hold together: a reached line, its next act taken, one counted
-- start in a part, the limit in force 1, her count 0 (it was 1, run 4's words)
#guard okE Table.v5 (lanes hEnded) &&
  decide ((judgingPoint Table.v5 (laneE Table.v5 (lanes hEnded)).state (row4 60 1)).base <
    (wE Table.v5 (lanes hEnded)).base.2.length) &&
  (laneE Table.v5 (lanes hEnded)).answer Table.v5 (wE Table.v5 (lanes hEnded)).base.2 (row4 60 1) ==
    .judged .taken &&
  limitInForce (viewOf Table.v5 (laneE Table.v5 (lanes hEnded)).state (row4 60 1)
      (agentsAt hEnded (row4 60 1))).limit
    (policyFor (wE Table.v5 (lanes hEnded)).base.2 (laneE Table.v5 (lanes hEnded)).state (row4 60 1)).cap
    == some 1 &&
  lawRoots (row4 60 1) (laneE Table.v5 (lanes hEnded)).state.started (agentsAt hEnded (row4 60 1))
    == [.person 4] &&
  heldCount (laneE Table.v5 (lanes hEnded)).state (.part 5) (.person 4) == 0
#guard heldCount (laneE Table.v5 (lanes hKept)).state (.part 5) (.person 4) == 1

-- a superseded row no longer counts: under a limit of 2, her row, a row that
-- replaces it, then a row into another cell, all taken; her count is 1
def hRep : List Act := [mkL, giveG, lim 2, row4 60 1, row4 61 1 (some ⟨pid 60, 0⟩)]
#guard okE Table.v5 (lanes (hRep ++ [row4 62 2])) &&
  (laneE Table.v5 (lanes (hRep ++ [row4 62 2]))).verdicts == List.replicate 6 .taken
#guard heldCount (laneE Table.v5 (lanes hRep)).state (.part 5) (.person 4) == 1 &&
  countFor Table.v5 (laneE Table.v5 (lanes hRep)).state (row4 62 2) == 1

-- another's write into her cell does not drop hers: under a limit of 2, her
-- two rows, person 1's row into her first cell, then her third row: refused,
-- her count still 2 (a count of the latest row only would say 1)
def hOther : List Act := [mkL, giveG, lim 2, row4 60 1, row4 61 2, row1]
#guard okE Table.v5 (lanes (hOther ++ [row4 62 3])) &&
  (laneE Table.v5 (lanes (hOther ++ [row4 62 3]))).verdicts ==
    [.taken, .taken, .taken, .taken, .taken, .taken, .refused .limit]
#guard heldCount (laneE Table.v5 (lanes hOther)).state (.part 5) (.person 4) == 2 &&
  countFor Table.v5 (laneE Table.v5 (lanes hOther)).state (row4 62 3) == 2

end Machine.LawsPairs.H5

/-! ### Run 5, stage 4, after neon: W20 (neon's history,
`proofs/.lake/scratch/neon-4/WeakExtra.lean`), at lane 5 after the base's
first acts. Owner 1 gives person 4 write and give on part 6, person 4 lends
part 6 to the stored reaction 3; owner 1 gives person 4 write on part 5, lends
write on part 5 to reaction 3, writes a row and sets a limit of 1 on part 5.
Reaction 3 writes into part 5 under owner 1's lend, standing first on person
4's lend on part 6. -/

namespace Machine.LawsPairs.H6N

open Machine Machine.Laws

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def P1 := ReachedExamples.pers 1
def P4 := ReachedExamples.pers 4
def mkLane5 : Act := ReachedExamples.mk5 P1 10 1 4
def idGiveP4_p6 : Id := ⟨.picked (.person 1) 5 20, 0⟩
def giveP4_p6 : Act :=
  { id := .picked (.person 1) 5 20, sender := P1, place := .part 6, stamp := { base := 4 },
    starts := [{ id := idGiveP4_p6, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨6, false, true, true⟩), src := some S5 }],
    standsOn := [S5] }
def idLendP4ToRx_p6 : Id := ⟨.picked (.person 4) 5 21, 0⟩
def lendP4ToRx_p6 : Act :=
  { id := .picked (.person 4) 5 21, sender := P4, place := .part 6, stamp := { base := 4 },
    starts := [{ id := idLendP4ToRx_p6, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨6, false, true, false⟩), src := some idGiveP4_p6,
                 hangs := true }],
    standsOn := [idGiveP4_p6] }
def idGiveP4_p5 : Id := ⟨.picked (.person 1) 5 22, 0⟩
def giveP4_p5 : Act :=
  { id := .picked (.person 1) 5 22, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := idGiveP4_p5, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5 }],
    standsOn := [S5] }
def idLendP1ToRx_p5 : Id := ⟨.picked (.person 1) 5 23, 0⟩
def lendP1ToRx_p5 : Act :=
  { id := .picked (.person 1) 5 23, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := idLendP1ToRx_p5, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }
def idTrig : ActId := .picked (.person 1) 5 24
def trigRow_p5 : Act :=
  { id := idTrig, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨idTrig, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some S5 }],
    standsOn := [S5] }
def lim1_p5 : Act :=
  { id := .picked (.person 1) 5 25, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .limit, holder := .person 1,
                 payload := .body (.num 1), slot := some (0, 0) }],
    standsOn := [S5] }
def hSetup : List Arrival :=
  ReachedExamples.firstActs ++ [.lane 5 mkLane5, .lane 5 giveP4_p6, .lane 5 lendP4ToRx_p6,
    .lane 5 giveP4_p5, .lane 5 lendP1ToRx_p5, .lane 5 trigRow_p5, .lane 5 lim1_p5]
def wSetup : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hSetup
def bSetup : BaseRecord := wSetup.base.2
def lSetup : Line := (wSetup.lanes.line 5).getD ⟨{}, []⟩
def rxWriteP4First : Act :=
  let i : ActId := .caused (.reaction 3) idTrig
  { id := i, sender := { who := .reaction 3 }, place := .part 5, stamp := { base := 4 },
    cause := some ⟨idTrig, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2),
                 src := some idLendP1ToRx_p5 }],
    standsOn := [idLendP4ToRx_p6, idLendP1ToRx_p5] }
def rxWriteP4Last : Act := { rxWriteP4First with standsOn := [idLendP1ToRx_p5, idLendP4ToRx_p6] }
def agentsAt (a : Act) : List (AgentId × Nat) :=
  (bSetup.at (judgingPoint Table.v5 lSetup.state a).base).agents

#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) hSetup
#guard lSetup.verdicts == List.replicate 7 .taken
-- the mend: only owner 1's lend on part 5 is the act's lend, in either order;
-- before it, person 4 was offered too, and an answer counting the write to her
-- passed (neon's `W20_H_OneCountCrossPartDrain.mutant_passes`)
#guard lawRoots rxWriteP4First lSetup.state.started (agentsAt rxWriteP4First) == [.person 1]
#guard lawRoots rxWriteP4Last lSetup.state.started (agentsAt rxWriteP4Last) == [.person 1]
#guard (stood rxWriteP4First lSetup.state.started).length == 2
-- what owner 1 holds counted on part 5 is 3, over the limit of 1 with the row
#guard heldCount lSetup.state (.part 5) (.person 1) == 3
#guard lSetup.answer Table.v5 bSetup rxWriteP4Last == .judged (.refused .limit)
-- the frozen core takes the write when person 4's lend stands first and counts
-- it to her (`actRoot`): the mended statement is false of the core here
#guard lSetup.answer Table.v5 bSetup rxWriteP4First == .judged .taken
#guard (((lSetup.step Table.v5 bSetup rxWriteP4First).state.started.drop
    lSetup.state.started.length).map (·.root)) == [.person 4]

end Machine.LawsPairs.H6N
