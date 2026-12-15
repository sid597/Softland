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
#guard Laws.lawRoot { rowIn 501 (agent 9) 5 321 1 with standsOn := [320, 321] }
  (stateOf (hDrain.take 3)).started [] == .person 1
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
