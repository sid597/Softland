import Machine.Statements

/-!
# Test pairs for the statements

For each statement of `Machine/Statements.lean`, short histories in which the
guarded act is taken and in which it is refused, with the verdicts checked by
evaluation (`#guard`). Nothing here is a proof. A statement of the silence
operation has no history: its pair is two evaluations.

Persons: 1 (A), 2 (B), 3 (C), 4 (D). Sign-in ways: 7, and 8 where a way is
revoked. Ids are chosen by hand; an act that starts one item gives it the
value of the act's own id.

**Changed 15 December 2026 for the third pass.** The machine's half of each
pair runs on `Table.v3`. Every check on `Table.page` is the check it was: the
histories and the verdicts are unchanged. Where a clash of the laws before the
third pass is kept on `Table.page`, the same history is run on `Table.v3`
beside it. Items 10 on are the checks that the third pass adds; where a check
is a field of the table, the history is also run with that field off.
-/

namespace Machine.Pairs

/-! ## Fixtures -/

/-- The policy of the base of `Statements.lean` as deployed. -/
def pol0 : Policy :=
  { ways := [7, 8], keys := [(1, 11), (2, 12), (3, 13)], signedIn := [1, 2, 3, 4] }

/-- A base that never changes: one point. -/
def b0 : BaseRecord := aRecord

#guard b0 == [pol0]
-- a lane reads the same of the base's two first states
#guard [policyOf aBase3] == b0
#guard aLane.sound && aBase.sound && aBase3.sound

/-- The lane of `Statements.lean`: A, B and C, each of weight 1, T = 2;
ownerships 101, 102, 103; owner state 100; "open" 99. -/
def lane3 : State := aLane

/-- The same lane with the silence timer on, set to 10. -/
def lane3t : State := aLane (timer := some 10)

/-- The same lane with signatures on. -/
def lane3s : State := aLane (signatures := true)

def me (p : Nat) (way : Nat := 7) (key : Option Nat := none) : Sender :=
  { who := .person p, verifier := way, key := key }

def agent (n : AgentId) : Sender := { who := .agent n, verifier := 7 }

/-- A stored reaction. The core's runner sends for it; it signs in through no
way. -/
def reaction (n : Nat) : Sender := { who := .reaction n }

/-- An act id of the sender's own: herself, and a value she picks (law 54). -/
def own (s : Sender) (n : Id) : ActId :=
  .picked s.who 0 (match n.act with
                   | .picked _ _ v => v
                   | _ => 0)

/-- A row into cell (1, 1) of a part, standing on the right `src`. -/
def row (id : Id) (s : Sender) (part : Nat) (src : Id) (v : Nat)
    (replaces : Option Id := none) (stamp : Stamp := {}) : Act :=
  { id := own s id, sender := s, place := .part part, stamp := stamp,
    starts := [{ id := id, kind := .row, holder := s.who, payload := .body (.row (.value v)),
                 slot := some (1, 1), src := some src, replaces := replaces }],
    standsOn := [src] }

/-- A give of a right to a person. -/
def give (id : Id) (s : Sender) (src : Id) (to : Party) (r : Right) (stamp : Stamp := {}) :
    Act :=
  { id := own s id, sender := s, place := .part r.part, stamp := stamp,
    starts := [{ id := id, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }],
    standsOn := [src] }

/-- A lend of a right. -/
def lend (id : Id) (s : Sender) (src : Id) (to : Party) (r : Right) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }],
    standsOn := [src] }

/-- An act that only ends ids. -/
def endOf (id : Id) (s : Sender) (place : Place) (ends : List Id) (standsOn : List Id := [])
    (stamp : Stamp := {}) : Act :=
  { id := own s id, sender := s, place := place, stamp := stamp, ends := ends,
    standsOn := standsOn }

/-- A rule, limit or setting by one owner. -/
def control (id : Id) (s : Sender) (seat : Id) (part : Nat) (kind : Kind) (b : Body)
    (stamp : Stamp := {}) : Act :=
  { id := own s id, sender := s, place := .part part, stamp := stamp,
    starts := [{ id := id, kind := kind, holder := s.who, payload := .body b,
                 slot := some (0, 0) }],
    standsOn := [seat] }

/-- A voice of owner `p`, from her ownership `seat`, for the act `target`,
given under the owner state `state` (law 53). On `Table.page` the state is
part of what the voice names, and `none` is a voice that names no state. -/
def voice (id : Id) (p : Nat) (seat : Id) (target : Act) (state : Option Id)
    (key : Option Nat := none) (stamp : Stamp := {}) (way : Nat := 7) : Act :=
  { id := own (me p) id, sender := me p way key, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .voice, holder := .person p,
                 payload := .names (contentOf target) state, src := some seat, hangs := true }],
    standsOn := [seat] }

/-- An owner act: the whole new state, the state it replaces, the ownerships
it starts and ends, the voices it cites. -/
def ownerAct (id : Id) (s : Sender) (old : Id) (os : OwnerState) (voices : List Id := [])
    (adds : List Seat := []) (ends : List Id := []) (stamp : Stamp := {}) : Act :=
  { id := own s id, sender := s, place := .fixed, stamp := stamp,
    starts := adds.map (fun x => { id := x.id, kind := .ownership, holder := .person x.person,
                                   payload := .body .none }) ++
      [{ id := id, kind := .ownerState, holder := s.who, payload := .body (.owners os),
         slot := some (0, 0), replaces := some old }],
    ends := ends, standsOn := old :: voices }

/-- A close: it ends the lane's "open". -/
def close (id : Id) (s : Sender) (state : Option Id) (voices : List Id := []) : Act :=
  { id := own s id, sender := s, place := .fixed, ends := [99],
    standsOn := state.toList ++ voices }

/-- A challenge of one owner by another. -/
def challenge (id : Id) (p : Nat) (seat : Id) (against : Nat) (stamp : Stamp := {})
    (key : Option Nat := none) : Act :=
  { id := own (me p) id, sender := me p 7 key, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .challenge, holder := .person p,
                 payload := .body (.person against) }],
    standsOn := [seat] }

/-- An "I am here". -/
def here (id : Id) (p : Nat) (seat : Id) (stamp : Stamp := {}) (way : Nat := 7)
    (key : Option Nat := none) : Act :=
  { id := own (me p) id, sender := me p way key, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .here, holder := .person p, payload := .body .none }],
    standsOn := [seat] }

def verdicts (t : Table) (base : BaseRecord) (s : State) (h : List Act) : List Verdict :=
  (run t base s h).verdicts

abbrev T := Verdict.taken
abbrev R := Verdict.refused

/-- A row with a digest, and the hold on its bytes. The hold's holder is the
writer of the bytes. -/
def upload (id hold : Id) (s : Sender) (part : Nat) (src : Id) (writer : Party := s.who) :
    Act :=
  { id := own s id, sender := s, place := .part part,
    starts := [{ id := id, kind := .row, holder := s.who,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1),
                 src := some src },
               { id := hold, kind := .hold, holder := writer, payload := .body .none,
                 src := some id }],
    standsOn := [src] }

def full : Right := ⟨5, true, true, true⟩

/-- A gives D see, write and give on part 5. -/
def g1 := give 301 (me 1) 101 (.person 4) full
/-- D lends write and give to agent 9. -/
def g2 := lend 302 (me 4) 301 (.agent 9) ⟨5, false, true, true⟩
/-- Agent 9 lends write on to agent 10. -/
def g3 := lend 303 (agent 9) 302 (.agent 10) ⟨5, false, true, false⟩
/-- A gives D a second right: see only. -/
def g4 := give 304 (me 1) 101 (.person 4) ⟨5, true, false, false⟩

def lineOf (h : List Act) : Line := run .v3 b0 lane3 h
def stateOf (h : List Act) : State := (lineOf h).state
def live (h : List Act) (i : Id) : Bool := stands (stateOf h).started (stateOf h).ended i

/-! ## 1. Shape -/

def aRow := row 500 (me 1) 5 101 3
/-- D holds nothing and stands on A's ownership. -/
def dRow := row 501 (me 4) 5 101 3

-- theStateOnlyGrows, and the three components under a refusal
#guard (step .v3 b0 lane3 aRow).2 == T
#guard (step .v3 b0 lane3 aRow).1.started.length == lane3.started.length + 1
#guard (step .v3 b0 lane3 dRow).2 == R .live  -- edition 3: law 59 (fifth pass), was R .backed
#guard (step .v3 b0 lane3 dRow).1 == lane3

-- refusedChangesNothing, theRecordOnlyGrows: on the line a refused act changes
-- one thing, the record (L25); sent again it changes nothing at all
#guard (lineOf [dRow]).state == lane3 && (lineOf [dRow]).record.map (·.verdict) == [R .live]  -- edition 3: law 59, was R .backed
#guard lineOf [dRow, dRow] == lineOf [dRow]
#guard (lineOf [aRow, dRow]).record.map (·.act) == [aRow, dRow]

-- theGateEndsOnlyWhatIsNamed: owner B ends 301; what hangs on it is not named
#guard (lineOf [g1, g2, endOf 310 (me 2) (.part 5) [301] [102]]).verdicts == [T, T, T]
#guard (stateOf [g1, g2, endOf 310 (me 2) (.part 5) [301] [102]]).ended == [301]
-- (fourth pass, laws 28, 36: agent 9 may not see 301, which is above it, so
-- the id is refused as one that does not exist)
#guard (lineOf [g1, g2, endOf 309 (agent 9) (.part 5) [301] [302]]).verdicts == [T, T, R .live]
#guard (stateOf [g1, g2, endOf 309 (agent 9) (.part 5) [301] [302]]).ended == []

-- verdictsIgnoreBytesAndIndexes
def world (bytes : List Nat) (h : List Act) : World Nat :=
  World.run .v3 b0 (fun n _ => n + 1) ⟨⟨lane3, []⟩, [], 0⟩ (h.map (fun a => (a, bytes)))
def up := upload 400 401 (me 4) 5 301

#guard (world [1, 2, 3] [g1, up]).line == (world [9] [g1, up]).line
#guard (world [1, 2, 3] [g1, up]).line == lineOf [g1, up]
#guard (world [1, 2, 3] [g1, up]).line.verdicts == [T, T]
#guard (world [1, 2, 3] [g1, up]).bytes == [(401, [1, 2, 3])]
#guard (world [1, 2, 3] [g1, up]).index == 2
-- an upload that is refused keeps no bytes (law 46): here D stands on a right
-- that was never started
#guard (world [1, 2, 3] [up]).line.verdicts == [R .live]
#guard (world [1, 2, 3] [up]).bytes == []
-- an upload that is only answered keeps no second copy, and the index does not
-- count it twice (law 54)
#guard (world [1, 2, 3] [g1, up, up]).bytes == [(401, [1, 2, 3])]
#guard (world [1, 2, 3] [g1, up, up]).index == 2
-- reading the bytes needs see; ending the hold erases them
#guard (world [1, 2, 3] [g1, up]).read (.person 4) 401 == some [1, 2, 3]
#guard (world [1, 2, 3] [g1, up]).read (.agent 9) 401 == none
#guard (world [1, 2, 3] [g1, up, endOf 402 (me 4) (.part 5) [401]]).bytes == []

-- the writer of bytes that an agent uploads is the person at the root of its
-- lend (law 47): the hold is D's, and she erases it. Before the third pass it
-- was the agent's.
def agentUp (writer : Party) := upload 410 411 (agent 9) 5 302 writer
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.person 4), endOf 412 (me 4) (.part 5) [411]] ==
  [T, T, T, T]
#guard verdicts .v3 b0 lane3 [g1, g2, agentUp (.agent 9)] == [T, T, R .backed]
#guard verdicts .page b0 lane3 [g1, g2, agentUp (.person 4)] == [T, T, R .backed]
#guard verdicts .page b0 lane3 [g1, g2, agentUp (.agent 9)] == [T, T, T]

-- lanesDoNotReadEachOther
def store : Store := [(1, ⟨lane3, []⟩), (2, ⟨lane3, []⟩)]

#guard (Store.run .v3 b0 store [(1, aRow), (2, dRow), (2, aRow), (1, dRow)]).line 1 ==
  some (lineOf [aRow, dRow])
#guard ((Store.run .v3 b0 store [(1, aRow), (2, dRow), (2, aRow), (1, dRow)]).line 2).map
  (·.verdicts) == some [R .live, T]  -- edition 3: law 59, was R .backed

-- oneOwnerActPerOwnerState: an owner act that raises T to 3, sent twice
def os3 (t : Nat) : OwnerState := { seats := threeOwners, T := t, timer := none, signatures := false }
def raiseT (id : Id) (v : List Id) : Act := ownerAct id (me 1) 100 (os3 3) v
def v201 := voice 201 1 101 (raiseT 110 []) (some 100)
def v202 := voice 202 2 102 (raiseT 110 []) (some 100)

#guard verdicts .v3 b0 lane3 [v201, v202, raiseT 110 [201, 202], raiseT 111 [201, 202]] ==
  [T, T, T, R .live]
-- one voice of weight 1 does not reach T = 2
#guard verdicts .v3 b0 lane3 [v201, raiseT 110 [201]] == [T, R .backed]

-- anIdStartsOnce: another act that starts item 500 again
#guard verdicts .v3 b0 lane3 [aRow, { aRow with id := own (me 1) 601 }] == [T, R .live]
#guard verdicts .v3 b0 lane3
  [g1, endOf 320 (me 4) (.part 5) [301], endOf 321 (me 4) (.part 5) [301]] == [T, T, R .live]

/-! ## 2. Silence -/

def subsets : List Nat → List (List Nat)
  | [] => [[]]
  | x :: xs => subsets xs ++ (subsets xs).map (x :: ·)

/-- `Family.Lawful`, by evaluation. -/
def lawful (F : Family) : Bool :=
  distinct F.owners && F.wins F.owners && !F.wins [] &&
    (F.owners.length < 2 || F.owners.all (fun o => !F.wins [o]))

/-- `Family.NoRace` over the subsets of the owners. -/
def noRace (F : Family) : Bool :=
  (subsets F.owners).all (fun S => (subsets F.owners).all (fun S' =>
    !(F.wins S && F.wins S') || S.any S'.contains))

/-- Silence and the page's rule agree on every subset of the owners. -/
def sameRule (ws : List (Nat × Nat)) (t : Nat) (out : List Nat) : Bool :=
  (subsets (ws.map (·.1))).all (fun S =>
    ((Family.weighted ws t).silence out).wins S == (Family.pageRule ws t out).wins S)

def F3 : Family := Family.weighted [(1, 1), (2, 1), (3, 1)] 2

-- silenceKeepsLaw18; with nobody left it does not hold
#guard lawful F3 && lawful (F3.silence [3]) && lawful (F3.silence [2, 3])
#guard !lawful (F3.silence [1, 2, 3])
-- a family that breaks law 18 to begin with: two owners, each reaches T alone
#guard !lawful (Family.weighted [(1, 1), (2, 1)] 1)

-- silenceKeepsNoRace; aRaceAtFourOwnersOfOne; noRaceAtThreeOwnersOfTwo
#guard noRace F3 && noRace (F3.silence [3]) && noRace (F3.silence [2, 3])
#guard !noRace (Family.weighted [(1, 1), (2, 1), (3, 1), (4, 1)] 2)
#guard lawful (Family.weighted [(1, 1), (2, 1), (3, 1), (4, 1)] 2)
#guard noRace (Family.weighted [(1, 2), (2, 2), (3, 2)] 3)

-- silenceIsThePagesRule; theFloorOfOneIsNeeded
#guard sameRule [(1, 1), (2, 1), (3, 1)] 2 [3] && sameRule [(1, 2), (2, 2), (3, 2)] 5 [2, 3] &&
  sameRule [(1, 3), (2, 1), (3, 1)] 4 [1] && sameRule [(1, 3), (2, 1), (3, 1)] 4 [2, 3]
#guard !sameRule [(1, 5), (2, 0), (3, 1)] 6 [1]
#guard ((Family.weighted [(1, 5), (2, 0), (3, 1)] 6).silence [1]).wins [3] == false
#guard (Family.pageRule [(1, 5), (2, 0), (3, 1)] 6 [1]).wins [3] == true

-- severalAreRemovedInOneAct: removing one of two silent owners leaves owner 1
-- waiting for the other; removing both lets her act
#guard ((Family.weighted [(1, 2), (2, 2), (3, 2)] 5).silence [3]).wins [1] == false
#guard ((Family.weighted [(1, 2), (2, 2), (3, 2)] 5).silence [2, 3]).wins [1] == true

-- noWeightsForTwoSeatKinds: two winning sets and two losing sets with the
-- same members between them, so no weights tell them apart
#guard twoMajorities [1, 2, 4, 5] && twoMajorities [1, 3, 4, 6]
#guard !twoMajorities [1, 2, 3, 4] && !twoMajorities [1, 4, 5, 6]
-- what weights can say: every one of the six
#guard (subsets [1, 2, 3, 4, 5, 6]).all (fun S =>
  (Family.weighted [(1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1)] 6).wins S ==
    decide (S.length = 6))

-- Not a statement: the blockers (the dual game). A set blocks when the owners
-- outside it cannot win; for weights, when its weight reaches the whole weight
-- less T, plus 1. No check of the judge reads it.
def sameBlockers (ws : List (Nat × Nat)) (t : Nat) : Bool :=
  (subsets (ws.map (·.1))).all (fun B =>
    (Family.weighted ws t).blockers.wins B == (Family.weighted ws (blockersT ws t)).wins B)

#guard sameBlockers [(1, 1), (2, 1), (3, 1)] 2 && sameBlockers [(1, 3), (2, 1), (3, 1)] 4 &&
  sameBlockers [(1, 2), (2, 2), (3, 2)] 5
#guard blockersT [(1, 1), (2, 1), (3, 1)] 2 == 2 && blockersT [(1, 3), (2, 1), (3, 1)] 4 == 2
-- with weights 3, 1, 1 and T = 4, owner 1 alone blocks every change, and the
-- other two together do as well
#guard (Family.weighted [(1, 3), (2, 1), (3, 1)] 4).blockers.wins [1]
#guard (Family.weighted [(1, 3), (2, 1), (3, 1)] 4).blockers.wins [2, 3]
#guard !(Family.weighted [(1, 3), (2, 1), (3, 1)] 4).blockers.wins [2]
-- the blockers of the blockers are the winning sets again
#guard (subsets [1, 2, 3]).all (fun S => F3.blockers.blockers.wins S == F3.wins S)

/-! ## 3. Grounding -/

/-- Owner B ends the right 301 that A gave. -/
def endG := endOf 310 (me 2) (.part 5) [301] [102]
/-- A gives D the same right again. -/
def regive := give 305 (me 1) 101 (.person 4) full

-- anEndUnseatsExactlyWhatHangsOnIt, onlyWhatHangsFalls
#guard [301, 302, 303, 304].map (live [g1, g2, g3, g4]) == [true, true, true, true]
#guard (lineOf [g1, g2, g3, g4, endG]).verdicts == [T, T, T, T, T]
#guard [301, 302, 303, 304].map (live [g1, g2, g3, g4, endG]) == [false, false, false, true]
#guard hangsUnder (stateOf [g1, g2, g3, g4]).started 303 301
#guard !hangsUnder (stateOf [g1, g2, g3, g4]).started 304 301

-- endedIsEnded: giving again is a new id, and nothing lent from the old one
-- comes back
#guard (lineOf [g1, g2, g3, g4, endG, regive]).verdicts.getLast? == some T
#guard [301, 302, 303, 305].map (live [g1, g2, g3, g4, endG, regive]) ==
  [false, false, false, true]

-- soundIsKept
#guard (stateOf [g1, g2, g3, g4, endG, regive]).sound

-- whatAnOwnerGaveStands (law 27): C lends 320 and gives 321 from her
-- ownership, and holds 322 from A; A and B remove her
def os2 : OwnerState := { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩], T := 2, timer := none, signatures := false }
def removeC (v : List Id) : Act := ownerAct 330 (me 1) 100 os2 v [] [103]
def h27 : List Act :=
  [lend 320 (me 3) 103 (.agent 9) ⟨5, false, true, false⟩,
   give 321 (me 3) 103 (.person 4) ⟨5, true, false, false⟩,
   give 322 (me 1) 101 (.person 3) ⟨6, true, false, false⟩,
   voice 331 1 101 (removeC []) (some 100), voice 332 2 102 (removeC []) (some 100),
   removeC [331, 332]]

#guard (lineOf h27).verdicts == [T, T, T, T, T, T]
#guard [103, 320, 321, 322].map (live h27) == [false, false, true, true]
-- without B's voice the removal is refused and all four stand
#guard (lineOf (h27.take 4 ++ [removeC [331]])).verdicts.getLast? == some (R .backed)
#guard [103, 320, 321, 322].map (live (h27.take 4 ++ [removeC [331]])) ==
  [true, true, true, true]

-- noStartExceedsItsSource: from 304 (see only, no right to give) D can give
-- nothing; from 301 she gives see
#guard verdicts .v3 b0 lane3
  [g1, g4, give 306 (me 4) 304 (.person 3) ⟨5, true, true, false⟩,
   give 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩] == [T, T, R .backed, T]
-- a lend wider than its source
#guard verdicts .v3 b0 lane3 [g1, g2, lend 306 (agent 9) 302 (.agent 10) full] ==
  [T, T, R .backed]

-- noGiveUnderALend: agent 9 cannot give from its borrow; it can lend on
#guard verdicts .v3 b0 lane3
  [g1, g2, give 307 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩,
   lend 308 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩] == [T, T, R .backed, T]

-- nothingLentEndsItsSource: agent 9 cannot end 301; D, a lender above 303,
-- ends 303, and as its holder ends 301
#guard verdicts .v3 b0 lane3
  [g1, g2, g3, endOf 309 (agent 9) (.part 5) [301] [302], endOf 311 (me 4) (.part 5) [303] [301],
   endOf 312 (me 4) (.part 5) [301]] == [T, T, T, R .live, T, T]

-- a release is lent as any right is (law 45): from a see its lender holds, no
-- wider, and it hangs. Its holder, a lender above or any one owner ends it.
def relD : Act :=
  { id := own (me 4) 314, sender := me 4, place := .part 5,
    starts := [{ id := 314, kind := .release, holder := .reaction 7,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301,
                 hangs := true }],
    standsOn := [301] }
#guard verdicts .v3 b0 lane3 [g1, relD] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, { relD with starts := relD.starts.map (fun st =>
  { st with hangs := false }) }] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [g1, relD, endOf 315 (me 4) (.part 5) [314] [301]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, relD, endOf 315 (me 3) (.part 5) [314] [103]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, relD, endOf 315 (agent 9) (.part 5) [314]] == [T, T, R .live]

-- nobodyGivesToHerself (law 24): D, who holds 301 with the right to give, gives
-- herself a copy. Before the third pass it is taken, and the copy outlives
-- 301: B ends 301, and D still holds the same right, which A, who gave her
-- 301, did not give. Under the third pass the give is refused.
def selfGive : Act := give 317 (me 4) 301 (.person 4) full
#guard verdicts .v3 b0 lane3 [g1, selfGive] == [T, R .backed]
#guard verdicts .page b0 lane3 [g1, selfGive, endG] == [T, T, T]
#guard stands (run .page b0 lane3 [g1, selfGive, endG]).state.started
  (run .page b0 lane3 [g1, selfGive, endG]).state.ended 317
#guard maySee (run .page b0 lane3 [g1, selfGive, endG]).state (.person 4) (.part 5)
#guard !maySee (run .v3 b0 lane3 [g1, selfGive, endG]).state (.person 4) (.part 5)
-- a copy is never wider than what it was made from (noStartExceedsItsSource):
-- from 304, which carries see alone and no right to give, she gives nothing
#guard verdicts .page b0 lane3 [g4, give 317 (me 4) 304 (.person 4) full] == [T, R .backed]
-- she may still lend to herself: a lend falls with its source, and gains her
-- nothing
#guard verdicts .v3 b0 lane3 [g1, lend 317 (me 4) 301 (.person 4) full] == [T, T]

-- Not a statement: "one's own agent or run" (law 24). The machine keeps no
-- record of whose an agent is. From 304, which carries no right to give, D
-- lends see to agent 9, and to any other agent, run or stored reaction; to a
-- person she cannot.
#guard verdicts .v3 b0 lane3
  [g4, lend 318 (me 4) 304 (.agent 9) ⟨5, true, false, false⟩,
   lend 319 (me 4) 304 (.agent 10) ⟨5, true, false, false⟩,
   lend 320 (me 4) 304 (.person 3) ⟨5, true, false, false⟩] == [T, R .backed, R .backed, R .backed]
-- (fourth pass, laws 24, 60: the base keeps no fact that agent 9 is hers, so
-- the lend needs the right to give; `Edition2Pairs` f014 has the fact)

-- the longest chain of lends (law 44): the number in force is the lower of the
-- code's ceiling and the number in the base's policy. With either at 1 the
-- second lend is refused.
#guard verdicts .v3 b0 lane3 [g1, g2, g3] == [T, T, T]
#guard verdicts { Table.v3 with maxChain := some 1 } b0 lane3 [g1, g2, g3] == [T, T, R .backed]
#guard verdicts .v3 [{ pol0 with maxLends := some 1 }] lane3 [g1, g2, g3] == [T, T, R .backed]
-- a number in the policy above the ceiling does not lift the ceiling
#guard verdicts { Table.v3 with maxChain := some 1 } [{ pol0 with maxLends := some 5 }] lane3
  [g1, g2, g3] == [T, T, R .backed]
-- before the third pass there was no maximum, whatever the policy says
#guard verdicts .page b0 lane3 [g1, g2, g3] == [T, T, T]
#guard verdicts .page [{ pol0 with maxLends := some 1 }] lane3 [g1, g2, g3] == [T, T, T]

/-- The same rights, whatever their order and ids. -/
def sameRights (l₁ l₂ : List (Party × Right)) : Bool :=
  l₁.length == l₂.length && l₁.all (fun x => l₁.count x == l₂.count x)

-- theCleanEnd: with nothing lent under 301, ending it and giving again
-- brings back the same rights
#guard !lentUnder (stateOf [g1]) 301
#guard sameRights (liveRights (stateOf [g1, endG, regive])) (liveRights (stateOf [g1]))
-- with a lend under it, the lend does not come back
#guard lentUnder (stateOf [g1, g2]) 301
#guard !sameRights (liveRights (stateOf [g1, g2, endG, regive])) (liveRights (stateOf [g1, g2]))
-- nor does a release that was lent under it
#guard lentUnder (stateOf [g1, relD]) 301
#guard !sameRights (liveRights (stateOf [g1, relD, endG, regive]))
  (liveRights (stateOf [g1, relD]))

-- Not a statement: who sees a permission (law 28). Its holder; its giver while
-- the permission she gave it from stands; a lender above it; any one owner.
/-- D gives person 5 see, from 301. -/
def g5 := give 306 (me 4) 301 (.person 5) ⟨5, true, false, false⟩
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.person 4)).map (·.id) == [301, 302, 303, 306]
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.agent 9)).map (·.id) == [302, 303]
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.agent 10)).map (·.id) == [303]
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.person 5)).map (·.id) == [306]
#guard ((lineOf [g1, g2, g3, g5]).rightsSeenBy (.person 2)).map (·.id) == [301, 302, 303, 306]
-- once 301 is ended D no longer sees what she gave from it, and cannot end it
#guard ((lineOf [g1, g5, endG]).rightsSeenBy (.person 4)).map (·.id) == [301]
#guard verdicts .v3 b0 lane3 [g1, g5, endG, endOf 313 (me 4) (.part 5) [306] [301]] ==
  [T, T, T, R .live]
#guard verdicts .v3 b0 lane3 [g1, g5, endOf 313 (me 4) (.part 5) [306] [301]] == [T, T, T]
-- (fourth pass, law 59: the giver names what she gave from)
-- (edition 4, D13, law 59: "A verdict reads her standing from those ids and
-- nowhere else": naming no id she gave from, her end is refused as an id that
-- is not hers, `.live`, and no longer `.backed`)
#guard verdicts .v3 b0 lane3 [g1, g5, endOf 313 (me 4) (.part 5) [306]] == [T, T, R .live]

/-! ## 4. Floor -/

def cl (v : List Id) : Act := close 350 (me 1) (some 100) v

/-- Part 5 gets a limit of 0 and a rule that refuses every row, and the lane
is closed. -/
def hClosed : List Act :=
  [g1, control 340 (me 1) 101 5 .limit (.num 0),
   control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 0)),
   voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]

-- mustTake: in the closed lane D's row is refused and her end is taken; the
-- same end through a sign-in way that is not live is refused by Backed
#guard verdicts .v3 b0 lane3
  (hClosed ++ [row 380 (me 4) 5 301 1, endOf 381 (me 4 9) (.part 5) [301],
               endOf 382 (me 4) (.part 5) [301]]) ==
  [T, T, T, T, T, T, R .close, R .backed, T]
#guard openOf (stateOf hClosed) == .closed
-- each refuser on its own, before any close
#guard verdicts .v3 b0 lane3
  [g1, control 340 (me 1) 101 5 .limit (.num 0), row 380 (me 4) 5 301 1] == [T, T, R .limit]
#guard verdicts .v3 b0 lane3
  [g1, control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 0)), row 380 (me 4) 5 301 1] ==
  [T, T, R .rule]
-- the hypothesis that the third pass adds to it (L20): an act of level 0 that
-- starts nothing and ends nothing meets every other hypothesis, and is refused
def idle : Act :=
  { id := own (me 4) 1, sender := me 4, place := .part 5, stamp := { edition := 7 } }
#guard liveWith Table.v3.staleInLive idle lane3.started lane3.ended &&
  Backed idle lane3.started lane3.sent lane3.ended (judgingPoint .v3 lane3 idle)
    (signInsFor .v3 b0 lane3 idle) .v3 && idle.level .v3 lane3.started == 0
#guard judge .v3 b0 lane3 idle == R .code

-- theLevelZeroLemma: a limit of 1 on part 5; A's second give is refused, and
-- stays refused after D ends the first
def hHeld : List Act := [control 340 (me 1) 101 5 .limit (.num 1), g1]
def eHeld : Act := endOf 383 (me 4) (.part 5) [301]

#guard verdictAfter .v3 b0 lane3 hHeld g4 == R .limit
#guard verdictAfter .v3 b0 lane3 hHeld eHeld == T
#guard Act.level .v3 (stateOf hHeld).started eHeld == 0
-- (edition 4, D11, law 51: "The code holds no lifetime total for a lane": once
-- D ends the first, nothing counted stands, and the give is taken)
#guard verdictAfter .v3 b0 lane3 (hHeld ++ [eHeld]) g4 == T

-- levelZeroNeedsLimitsThatCountActs: where the limit counts what is held, the
-- same end frees room
def tHeld : Table := { Table.v3 with countHeld := true }

#guard verdictAfter tHeld b0 lane3 hHeld g4 == R .limit
#guard verdictAfter tHeld b0 lane3 hHeld eHeld == T
#guard Act.level tHeld (run tHeld b0 lane3 hHeld).state.started eHeld == 0
#guard verdictAfter tHeld b0 lane3 (hHeld ++ [eHeld]) g4 == T
#guard judgingPoint tHeld (run tHeld b0 lane3 (hHeld ++ [eHeld])).state g4 ==
  judgingPoint tHeld (run tHeld b0 lane3 hHeld).state g4

-- levelZeroNeedsAFixedJudgingPoint: A challenges B and C at time 0 with a set
-- time of 10. Her removal stamped 5 is refused. She ends an old voice of her
-- own with a stamp of 20, which moves the fixed path's clock; the same
-- removal is then taken.
def os1 : OwnerState := { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10, signatures := false }
def removeBC (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 1) 100 os1 v [] [102, 103] { time := time }
def hClock : List Act :=
  [voice 360 1 101 (cl []) (some 100), challenge 361 1 101 2, challenge 362 1 101 3,
   voice 363 1 101 (removeBC [] 0) (some 100)]
def eClock : Act := endOf 364 (me 1) .fixed [360] [] { time := 20 }

#guard verdicts .v3 b0 lane3t hClock == [T, T, T, T]
#guard verdictAfter .v3 b0 lane3t hClock (removeBC [363] 5) == R .backed
#guard verdictAfter .v3 b0 lane3t hClock eClock == T
#guard Act.level .v3 (run .v3 b0 lane3t hClock).state.started eClock == 0
#guard verdictAfter .v3 b0 lane3t (hClock ++ [eClock]) (removeBC [363] 5) == T

-- levelZeroNeedsAJudgingPointApartFromSee: the base caps part counts at 0
-- from point 1. D holds see (371) and write (372); part 5 has reached point
-- 1. Her row stamped 0 is refused. She ends her own see: on the machine it is
-- still refused; where a blind writer is judged at her own stamp it is taken.
def tBlind : Table := { Table.v3 with blindAtOwnStamp := true }
def b2 : BaseRecord := [pol0, { pol0 with cap := some 0 }]
def hBlind : List Act :=
  [give 371 (me 1) 101 (.person 4) ⟨5, true, false, false⟩,
   give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩,
   control 373 (me 1) 101 5 .setting (.num 1) { base := 1 }]
def blindRow : Act := row 374 (me 4) 5 372 1
def eBlind : Act := endOf 375 (me 4) (.part 5) [371]

#guard verdictAfter .v3 b2 lane3 hBlind blindRow == R .limit
#guard verdictAfter .v3 b2 lane3 (hBlind ++ [eBlind]) blindRow == R .limit
#guard verdictAfter tBlind b2 lane3 hBlind blindRow == R .limit
#guard verdictAfter tBlind b2 lane3 hBlind eBlind == T
#guard Act.level tBlind (run tBlind b2 lane3 hBlind).state.started eBlind == 0
#guard verdictAfter tBlind b2 lane3 (hBlind ++ [eBlind]) blindRow == T
#guard reachedOf (run tBlind b2 lane3 (hBlind ++ [eBlind])).state (.part 5) ==
  reachedOf (run tBlind b2 lane3 hBlind).state (.part 5)

-- levelZeroNeedsOneLine: a lane of A and B with T = 2, the timer at 10 and
-- signatures on. In the base B revokes her own key: an end, at level 0. In the
-- lane A challenges B; B's "I am here", signed with that key through a door
-- that stamped the base's point 1, is taken while the base has no point 1, and
-- refused once it has. A's removal of B, with an honest stamp of 10, is
-- refused in the first lane and taken in the second.
def lane2 : State := State.lane [⟨101, 1, 1⟩, ⟨102, 2, 1⟩] 2 100 99 (some 10) true
def dropKey : Act := endOf 700 (me 2) (.person 2) [92]
/-- The same, signed with her key 12: law 32 (fourth pass) asks a signature
for every act on a person's keys, her first key apart. -/
def dropKeyS : Act := { dropKey with sender := me 2 7 (some 12) }
def rec0 : BaseRecord := (runBase .v3 aBase3 []).2
def rec1 : BaseRecord := (runBase .v3 aBase3 [dropKeyS]).2
def removeB (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 1 7 (some 11)) 100 { seats := [⟨101, 1, 1⟩], T := 1, timer := some 10, signatures := true } v [] [102]
    { time := time }
def hDrop : List Act :=
  [challenge 361 1 101 2 {} (some 11), here 365 2 102 { base := 1, time := 1 } 7 (some 12),
   voice 363 1 101 (removeB [] 0) (some 100) (some 11)]

#guard (runBase .v3 aBase3 [dropKeyS]).1.verdicts == [T]
#guard Act.level .v3 aBase3.started dropKeyS == 0
#guard rec0.map (·.keys) == [[(1, 11), (2, 12), (3, 13)]] &&
  rec1.map (·.keys) == [[(1, 11), (2, 12), (3, 13)], [(1, 11), (3, 13)]]
#guard verdicts .v3 rec0 lane2 (hDrop ++ [removeB [363] 10]) == [T, T, T, R .backed]
#guard verdicts .v3 rec1 lane2 (hDrop ++ [removeB [363] 10]) == [T, R .backed, T, T]
-- before the third pass the end was one owner ending a sign-in way (kept on
-- the page's table, as the record)
def revoke : Act := endOf 700 (me 1) (.part 0) [89] [101]
#guard (runBase .page aBase [revoke]).1.verdicts == [T]
#guard Act.level .page aBase.started revoke == 1  -- edition 3: laws 19, 20 (C14), was 0
#guard (runBase .page aBase []).2.map (·.ways) == [[7, 8]] &&
  (runBase .page aBase [revoke]).2.map (·.ways) == [[7, 8], [7]]

/-! ## 5. The writer who cannot see -/

-- theWriterWhoCannotSee, herReceiptTellsThePartsClock: the base caps a part's
-- count at 5, and at 0 from point 1. D has write and no see on part 5. In the
-- second history A's setting, stamped 1, moves part 5's clock. D reads the
-- same in both, her row stamped 0 gets two verdicts, and her receipt tells
-- her which.
def b5 : BaseRecord := [{ pol0 with cap := some 5 }, { pol0 with cap := some 0 }]
def hSeen₁ : List Act := [give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩]
def hSeen₂ : List Act := hSeen₁ ++ [control 373 (me 1) 101 5 .setting (.num 1) { base := 1 }]

#guard (run .page b5 lane3 hSeen₁).seenBy 4 == (run .page b5 lane3 hSeen₂).seenBy 4
#guard ((run .page b5 lane3 hSeen₂).seenBy 4).rows == []
#guard ((run .page b5 lane3 hSeen₂).seenBy 4).receipts == []
#guard verdictAfter .page b5 lane3 hSeen₁ blindRow == T
#guard verdictAfter .page b5 lane3 hSeen₂ blindRow == R .limit
#guard (run .page b5 lane3 (hSeen₁ ++ [blindRow])).seenBy 4 !=
  (run .page b5 lane3 (hSeen₂ ++ [blindRow])).seenBy 4
-- the same on the table of the third pass: the two verdicts still happen. Law
-- 36 now says that the point she was judged at is hers to learn, and her
-- receipt carries it.
#guard (run .v3 b5 lane3 hSeen₁).seenBy 4 == (run .v3 b5 lane3 hSeen₂).seenBy 4
#guard verdictAfter .v3 b5 lane3 hSeen₁ blindRow == T
#guard verdictAfter .v3 b5 lane3 hSeen₂ blindRow == R .limit
#guard ((run .v3 b5 lane3 (hSeen₁ ++ [blindRow])).seenBy 4).receipts.map (·.point.base) == [0]
#guard ((run .v3 b5 lane3 (hSeen₂ ++ [blindRow])).seenBy 4).receipts.map (·.point.base) == [1]
-- an owner reads every receipt
#guard ((run .page b5 lane3 (hSeen₂ ++ [blindRow])).seenBy 1).receipts.length == 3

-- Not a statement: what is hers to learn (law 36). D may write on part 5 and
-- cannot see it. The part has a limit, a rule that looks only at the act, and
-- a rule that reads the part. She learns the first two, and from her receipt
-- the point she was judged at. She learns no row and no rule that reads the
-- part; the count that the judge holds for her is not in it either.
def hLearn : List Act :=
  hSeen₁ ++ [control 340 (me 1) 101 5 .limit (.num 9),
             control 341 (me 1) 101 5 .rule (.rule (.valueAtMost 5)),
             { control 342 (me 1) 101 5 .rule (.rule (.rowsAtMost 9)) with
               starts := [{ id := 342, kind := .rule, holder := .person 1,
                            payload := .body (.rule (.rowsAtMost 9)), slot := some (0, 1) }] },
             row 391 (me 1) 5 101 1]
#guard (run .v3 b5 lane3 hLearn).verdicts == [T, T, T, T, T]
#guard (run .v3 b5 lane3 hLearn).hersToLearn .v3 (.part 5) == (some 9, [.valueAtMost 5])
#guard ((run .v3 b5 lane3 hLearn).seenBy 4).rows == []
#guard (viewOf .v3 (run .v3 b5 lane3 hLearn).state blindRow).rules ==
  [.valueAtMost 5, .rowsAtMost 9, .stale .latest]

-- Not a statement: who reads a receipt (law 40). The law says the sender and
-- the lane's owners. The machine gives it to the root person the act is
-- counted to: D reads the receipt of her agent's refused act, and a person
-- who is neither its root nor an owner reads none.
def agentRefused : Act := row 390 (agent 9) 6 302 1
#guard verdicts .v3 b0 lane3 [g1, g2, agentRefused] == [T, T, R .backed]
-- edition 3: laws 43, 60 (C12): agent 9, kept for nobody in `b0`, is someone
-- else's agent; D reads no receipt of it (was `[own (me 4) 302, own (agent 9) 390]`)
#guard ((lineOf [g1, g2, agentRefused]).seenBy 4).receipts.map (·.act.id) ==
  [own (me 4) 302]
#guard ((lineOf [g1, g2, agentRefused]).seenBy 5).receipts == []
#guard ((lineOf [g1, g2, agentRefused]).seenBy 2).receipts.length == 3

/-! ## 6. Authority seams -/

def baseVerdicts (t : Table) (h : List Act) : List Verdict := (runBase t aBase h).1.verdicts

/-- The base under the third pass: its own kinds sit in the policy and in each
person's record. -/
def base3 (h : List Act) : List Verdict := (runBase .v3 aBase3 h).1.verdicts

/-- In the base, A and B give their voices to `act`, signed, and it is sent. -/
def passBase (act : List Id → Act) : List Act :=
  [voice 681 1 101 (act []) (some 100) (some 11),
   voice 682 2 102 (act []) (some 100) (some 12), act [681, 682]]

-- globalRulesChangeBelowT: owner A gives D write on part 2 of the base; D
-- changes a global rule. No voice is given.
def hand : Act := give 601 (me 1) 101 (.person 4) ⟨2, false, true, false⟩
def newRule : Act :=
  { id := own (me 4) 602, sender := me 4, place := .part 2,
    starts := [{ id := 602, kind := .globalRule, holder := .person 4,
                 payload := .body (.rule (.valueAtMost 1)), slot := some (0, 0),
                 src := some 601 }],
    standsOn := [601] }

#guard baseVerdicts .page [hand, newRule] == [T, T]
#guard (runBase .page aBase [hand, newRule]).2.map (·.globalRules) ==
  [[], [], [.valueAtMost 1]]
-- under the third pass the policy is not a part (law 56): no right on a part
-- reaches it. The same act is refused for its place, and in the policy for
-- its standing.
/-- A global rule set in the policy. -/
def setRule (id : Id) (s : Sender) (v : List Id) (r : Rule := .valueAtMost 1) : Act :=
  { id := own s id, sender := s, place := .policy,
    starts := [{ id := id, kind := .globalRule, holder := s.who, payload := .body (.rule r),
                 slot := some (0, 0) }],
    standsOn := v }
#guard base3 [hand, newRule] == [T, R .code]
#guard base3 [hand, setRule 602 (me 4) [601]] == [T, R .backed]
-- an owner alone cannot either: a change to the policy takes T (law 22)
#guard base3 [setRule 602 (me 1) [101]] == [R .backed]
#guard base3 (passBase (setRule 602 (me 1))) == [T, T, T]
#guard (runBase .v3 aBase3 (passBase (setRule 602 (me 1)))).2.getLast?.map (·.globalRules) ==
  some [.valueAtMost 1]

-- anothersKeyIsWritten: owner A writes a key for person 2
def writeKey : Act :=
  { id := own (me 1) 603, sender := me 1, place := .part 1,
    starts := [{ id := 603, kind := .key, holder := .person 2, payload := .body (.num 66),
                 src := some 101 }],
    standsOn := [101] }

#guard baseVerdicts .page [writeKey] == [T]
#guard ((runBase .page aBase [writeKey]).2.getLast?.map (·.keys)) ==
  some [(1, 11), (2, 12), (3, 13), (2, 66)]
-- under the third pass a key sits in its person's record (law 56), and only
-- she adds one: in a part, or in B's record by A, it is refused
#guard base3 [writeKey] == [R .code]
#guard base3 [{ writeKey with place := .person 2 }] == [R .backed]

-- aVoiceSurvivesAChangeOfOwners: A gives a voice for a close; B and C pass an
-- owner act that keeps A; B gives a voice; the close cites A's old voice. On
-- the page (`onState := false`) no voice for a close names an owner state.
def hSurvives (onState : Bool) : List Act :=
  let st := fun (i : Id) => if onState then some i else none
  let keep := fun (v : List Id) => ownerAct 612 (me 2) 100 (os3 2) v
  [voice 611 1 101 (close 610 (me 1) (st 100)) (st 100),
   voice 613 2 102 (keep []) (some 100), voice 614 3 103 (keep []) (some 100), keep [613, 614],
   voice 615 2 102 (close 610 (me 1) (st 612)) (st 612),
   close 610 (me 1) (st 612) [611, 615]]

#guard verdicts .page b0 lane3 (hSurvives false) == [T, T, T, T, T, T]
-- under the third pass a voice is kept with the owner state it was given under
-- (law 53) and, by default, is dead once that state is replaced
#guard verdicts .v3 b0 lane3 (hSurvives true) == [T, T, T, T, T, R .backed]
-- a voice that names no owner state, or one that is not the current one, is
-- refused when it lands
#guard verdicts .v3 b0 lane3 (hSurvives false) == [R .backed, T, T, T, R .backed, R .live]
#guard verdicts .v3 b0 lane3 [voice 611 1 101 (cl []) (some 612)] == [R .backed]

-- noVoiceInAClosedLane: D uploads bytes; the lane is closed; A and B give
-- voices to erase D's bytes. The page takes no voice in a closed lane; on the
-- machine a voice has the level of the act it names, and the erase is taken.
def hErase (onState : Bool) : List Act :=
  let st := if onState then some 100 else none
  let erase := fun (v : List Id) => endOf 420 (me 1) (.part 5) [401] (st.toList ++ v)
  [g1, up,
   voice 351 1 101 (close 350 (me 1) st) st, voice 352 2 102 (close 350 (me 1) st) st,
   close 350 (me 1) st [351, 352],
   voice 421 1 101 (erase []) st, voice 422 2 102 (erase []) st, erase [421, 422]]

#guard verdicts .page b0 lane3 (hErase false) == [T, T, T, T, T, R .close, R .close, R .live]
#guard verdicts .v3 b0 lane3 (hErase true) == [T, T, T, T, T, T, T, T]
-- the writer erases her own in the closed lane, on both tables
#guard verdictAfter .page b0 lane3 ((hErase false).take 5) (endOf 430 (me 4) (.part 5) [401]) == T
#guard verdictAfter .v3 b0 lane3 ((hErase true).take 5) (endOf 430 (me 4) (.part 5) [401]) == T

-- onePersonReachesTAlone: A and B add a second ownership for A. Each
-- ownership has weight 1 and T is 2, so law 18 counted by ownership passes.
-- A then closes the lane with her two voices alone.
def os4 : OwnerState := { seats := threeOwners ++ [⟨104, 1, 1⟩], T := 2, timer := none, signatures := false }
def hTwice : List Act :=
  let add := fun (v : List Id) => ownerAct 630 (me 1) 100 os4 v [⟨104, 1, 1⟩]
  [voice 631 1 101 (add []) (some 100), voice 632 2 102 (add []) (some 100), add [631, 632],
   voice 633 1 101 (close 635 (me 1) none) none, voice 634 1 104 (close 635 (me 1) none) none,
   close 635 (me 1) none [633, 634]]

#guard verdicts .page b0 lane3 hTwice == [T, T, T, T, T, T]
-- under the third pass owners are counted by person (law 18): the owner act
-- that gives A a second ownership is refused in the code's name
#guard ((verdicts .v3 b0 lane3 hTwice).take 3) == [T, T, R .code]

/-! ## 7. The base and doors -/

-- theBaseReadsItsOwnPast, theBaseAtItsOwnPositionDoesNot: A ends way 8; B,
-- through way 8 and a door that stamped point 0, then sets a rule
def late : Act := control 701 (me 2 8) 102 3 .rule (.rule (.valueAtMost 5))

#guard baseVerdicts .page [revoke, late] == [T, T]
#guard baseVerdicts { Table.page with baseAtOwnPosition := true } [revoke, late] ==
  [T, R .backed]
-- under the third pass: ending a way takes T (law 22), and the base judges an
-- act at its own position (law 7)
/-- In the base, the end of sign-in way 8, which sits in the policy. -/
def endWay (v : List Id) : Act := endOf 704 (me 1) .policy [89] v
#guard base3 [endWay [], late] == [R .backed, T]
#guard Act.level .v3 aBase3.started (endWay []) == 1
#guard base3 (passBase endWay ++ [late]) == [T, T, T, R .backed]
-- (fourth pass, law 7: the voices change no policy and make no point)
#guard (runBase .v3 aBase3 (passBase endWay)).2.map (·.ways) == [[7, 8], [7]]

-- aRevokedKeyStillSigns, aVoiceNeedsAKeyHeldAtTheJudgingPoint: the base drops
-- B's key 12 at point 1. Her voice, signed with it and stamped 0, is taken
-- while the fixed path is at 0, and refused once A's "I am here" stamped 1
-- has moved it.
def bKey : BaseRecord := [pol0, { pol0 with keys := [(1, 11), (3, 13)] }]
def signedVoice : Act :=
  voice 710 2 102 (close 711 (me 1) (some 100)) (some 100) (key := some 12)
/-- A's "I am here", signed, through a door that stamped the base's point 1. -/
def nowHere : Act := here 712 1 101 { base := 1 } 7 (some 11)

#guard verdicts .v3 bKey lane3s [signedVoice] == [T]
#guard verdicts .v3 bKey lane3s [nowHere, signedVoice] == [T, R .backed]
-- with no signature it is refused where signatures are on, and taken where not
#guard verdicts .v3 bKey lane3s
  [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)] == [R .backed]
#guard verdicts .v3 bKey lane3
  [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)] == [T]

-- Not a statement: every act on the fixed path is signed where signatures are
-- on (law 32, answers 1 and 2): an "I am here", a challenge, and the act that
-- takes T itself. Before the third pass only a voice was.
#guard verdicts .v3 b0 lane3s [here 712 1 101, challenge 713 1 101 2] == [R .backed, R .backed]
#guard verdicts .v3 b0 lane3s
  [here 712 1 101 {} 7 (some 11), challenge 713 1 101 2 {} (some 11)] == [T, T]
#guard verdicts .page b0 lane3s [here 712 1 101, challenge 713 1 101 2] == [T, T]
-- the close itself is signed by whoever sends it: `closeWithB` in item 9; with
-- no signature it is refused
#guard verdicts .v3 b0 lane3s
  [voice 351 1 101 (cl []) (some 100) (some 11), voice 352 2 102 (cl []) (some 100) (some 12),
   cl [351, 352]] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3s
  [voice 351 1 101 (cl []) (some 100) (some 11), voice 352 2 102 (cl []) (some 100) (some 12),
   { cl [351, 352] with sender := me 1 7 (some 11) }] == [T, T, T]
-- with signatures off neither is signed, and an "I am here" exists with the
-- timer off
#guard verdicts .v3 b0 lane3 [here 712 1 101, challenge 713 1 101 2] == [T, T]
-- a key of another person does not sign for her; any key the base holds for
-- her does (law 33: several keys are one voice)
#guard verdicts .v3 b0 lane3s [here 712 1 101 {} 7 (some 12)] == [R .backed]
#guard verdicts .v3 [{ pol0 with keys := pol0.keys ++ [(1, 19)] }] lane3s
  [here 712 1 101 {} 7 (some 19)] == [T]

-- captureByATimeStampAhead: A challenges B and C and removes both with a
-- stamp of 10, the set time; with a stamp of 9 she is refused
def hCapture (time : Nat) : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, voice 363 1 101 (removeBC [] 0) (some 100),
   removeBC [363] time]

#guard verdicts .v3 b0 lane3t (hCapture 10) == [T, T, T, T]
#guard (ownerState (run .v3 b0 lane3t (hCapture 10)).state.started).map
  (fun x => (x.2.seats.map (·.person), x.2.T)) == some ([1], 1)
#guard verdicts .v3 b0 lane3t (hCapture 9) == [T, T, T, R .backed]
-- an "I am here" of B and of C stops it
#guard verdicts .v3 b0 lane3t
  [challenge 361 1 101 2, challenge 362 1 101 3, here 365 2 102, here 366 3 103,
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10] ==
  [T, T, T, T, T, R .backed]
-- so does a voice of hers on any act that takes T (law 21). Before the third
-- pass only her voice on an owner act did.
def hVoiceAnswers : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, voice 367 2 102 (cl []) (some 100),
   here 366 3 103, voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10]
#guard verdicts .v3 b0 lane3t hVoiceAnswers == [T, T, T, T, T, R .backed]
#guard verdicts { Table.v3 with anyVoiceAnswers := false } b0 lane3t hVoiceAnswers ==
  [T, T, T, T, T, R .backed]
#guard verdicts { Table.v3 with anyVoiceAnswers := false } b0 lane3t
  (hVoiceAnswers.take 3 ++ [here 366 3 103, voice 363 1 101
    (ownerAct 370 (me 1) 100 { seats := [⟨101, 1, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := some 10, signatures := false } [] [] [102])
    (some 100)]) == [T, T, T, T, T]
-- with the timer off nobody is removed by silence
#guard verdicts .v3 b0 lane3 (hCapture 10) == [T, T, T, R .backed]

-- Step 0, law 21: which acts answer. Under the law as written her own
-- challenge of another does not stop her clock; under what was put to Sid
-- ("any taken act of hers on the fixed path") it does. B and C each challenge
-- A back; A's removal of both is taken on the first and refused on the second.
def hOwnChallenge : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, challenge 368 2 102 1, challenge 369 3 103 1,
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10]
-- (fourth pass, law 21: her challenge stops her clock by default)
#guard verdicts .v3 b0 lane3t hOwnChallenge == [T, T, T, T, T, R .backed]
#guard verdicts { Table.v3 with anyFixedActAnswers := true } b0 lane3t hOwnChallenge ==
  [T, T, T, T, T, R .backed]
-- there a challenge is its sender's own mark: A cannot send one in C's name to
-- stop C's clock
def inCsName : Act :=
  { challenge 368 1 101 2 with starts := (challenge 368 3 101 2).starts }
#guard verdicts { Table.v3 with anyFixedActAnswers := true } b0 lane3t [inCsName] ==
  [R .backed]

-- removalBelowTByARevokedSignInWay: B and C sign in through way 8. The base's
-- owners end way 8 by T. In the lane A challenges both; their "I am here",
-- through a door that has heard, is refused; her removal, with an honest stamp
-- of 10, is taken. Law 30 says that ending a way ends no ownership by itself.
def recW : BaseRecord := (runBase .v3 aBase3 (passBase endWay)).2
def hRevoked : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3,
   here 365 2 102 { base := 3, time := 1 } 8, here 366 3 103 { base := 3, time := 1 } 8,
   voice 363 1 101 (removeBC [] 0) (some 100)]

#guard base3 (passBase endWay) == [T, T, T]
#guard !(policyOf (runBase .v3 aBase3 (passBase endWay)).1.state).ways.contains 8
#guard verdicts .v3 rec0 lane3t (hRevoked ++ [removeBC [363] 10]) ==
  [T, T, T, T, T, R .backed]
#guard verdicts .v3 recW lane3t (hRevoked ++ [removeBC [363] 10]) ==
  [T, T, R .backed, R .backed, T, T]
#guard (ownerState (run .v3 recW lane3t (hRevoked ++ [removeBC [363] 10])).state.started).map
  (fun x => x.2.seats.map (·.person)) == some [1]

/-! ## 8. Stale -/

def r1 : Act := row 501 (me 1) 5 101 1
def r2 : Act := row 502 (me 2) 5 102 2
/-- A third row that names row `x` as the one it replaces. -/
def r3 (x : Id) : Act := row 503 (me 1) 5 101 3 (some x)

def staleVerdicts (m : Stale) (h : List Act) : List Verdict :=
  verdicts { Table.page with stale := m } b0 lane3 h

-- staleLatestOrNotReplaced: the cell holds r1; B writes r2 with no
-- `:replaces`; A, who saw only r1, writes r3 with `:replaces r1`
#guard staleVerdicts .latest [r1, r2, r3 501] == [T, T, R .live]
#guard staleVerdicts .notReplaced [r1, r2, r3 501] == [T, T, T]
#guard staleVerdicts .allLive [r1, r2, r3 501] == [T, T, R .live]

-- staleLatestOrAllLive: A names r2, the latest, while r1 is still live
#guard staleVerdicts .latest [r1, r2, r3 502] == [T, T, T]
#guard staleVerdicts .notReplaced [r1, r2, r3 502] == [T, T, T]
#guard staleVerdicts .allLive [r1, r2, r3 502] == [T, T, R .live]

-- Under the third pass "stale" is a rule of the part (law 39): a refuser of
-- rows in Allowed, with "not the latest row of its cell" as the default. The
-- same acts are refused by a rule, and no longer by Live.
#guard verdicts .v3 b0 lane3 [r1, r2, r3 501] == [T, T, R .rule]
#guard verdicts .v3 b0 lane3 [r1, r2, r3 502] == [T, T, T]
/-- The part's own rule on a stale write, set by owner C. -/
def staleRule (m : Stale) : Act := control 510 (me 3) 103 5 .rule (.rule (.stale m))
/-- The verdicts on `h` in a lane whose part 5 stores the rule `m`. -/
def partVerdicts (m : Stale) (h : List Act) : List Verdict :=
  (verdicts .v3 b0 lane3 (staleRule m :: h)).drop 1

#guard verdicts .v3 b0 lane3 [staleRule .never] == [T]
#guard partVerdicts .latest [r1, r2, r3 501] == [T, T, R .rule]
#guard partVerdicts .notReplaced [r1, r2, r3 501] == [T, T, T]
#guard partVerdicts .allLive [r1, r2, r3 501] == [T, T, R .rule]
#guard partVerdicts .never [r1, r2, r3 501] == [T, T, T]
#guard partVerdicts .latest [r1, r2, r3 502] == [T, T, T]
#guard partVerdicts .notReplaced [r1, r2, r3 502] == [T, T, T]
#guard partVerdicts .allLive [r1, r2, r3 502] == [T, T, R .rule]
-- "the named row was not replaced": r3 replaces r1; B then names r1 again
def r4 : Act := row 504 (me 2) 5 102 4 (some 501)
#guard partVerdicts .notReplaced [r1, r3 501, r4] == [T, T, R .rule]
#guard partVerdicts .never [r1, r3 501, r4] == [T, T, T]
-- each meaning is read in the row's own cell: a newer row in another cell of
-- the part does not make r1 stale
def otherCell : Act :=
  { id := own (me 2) 507, sender := me 2, place := .part 5,
    starts := [{ id := 507, kind := .row, holder := .person 2, payload := .body (.row (.value 2)),
                 slot := some (1, 2), src := some 102 }],
    standsOn := [102] }
#guard partVerdicts .latest [r1, otherCell, r3 501] == [T, T, T]
#guard partVerdicts .allLive [r1, otherCell, r3 501] == [T, T, T]
-- and a row of that other cell is not one that a row of this cell may name
#guard partVerdicts .never [r1, otherCell, r3 507] == [T, T, R .live]
-- the code's default is a field too
#guard verdicts { Table.v3 with stale := .notReplaced } b0 lane3 [r1, r2, r3 501] == [T, T, T]
-- before the third pass a part's rule could not change it
#guard verdicts .page b0 lane3 [staleRule .never, r1, r2, r3 501] == [T, T, T, R .live]
-- `:replaces` still names one row of its own cell, in the code: whatever the
-- part's rule, a row that names no row of its cell is refused by Live
#guard partVerdicts .never [r1, r3 999] == [T, R .live]
#guard partVerdicts .never [r1, row 504 (me 1) 6 101 3 (some 501)] == [T, R .live]
-- and it needs see, in the code: D may write on part 5 and cannot see it
def dWrite : Act := give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
#guard partVerdicts .never [dWrite, r1, row 505 (me 4) 5 372 3 (some 501)] == [T, T, R .live]  -- edition 3: laws 39, 59, was R .backed
#guard partVerdicts .never [dWrite, r1, row 505 (me 4) 5 372 3] == [T, T, T]
-- once taken, a replacing write supersedes every earlier row of its cell
#guard (liveRows ((stateOf [r1, r2, r3 502]).started.filter (fun it => it.kind == .row))).map
  (·.id) == [503]
#guard (liveRows ((stateOf [r1, r2]).started.filter (fun it => it.kind == .row))).map
  (·.id) == [501, 502]

/-! ## 9. After the mend of 15 December 2026

Each hole's history is run twice: on the table as the core had it before the
mend, where it is taken, and on the table as it is, where it is refused. A
sender who picks the wrong place is refused in the code's name. -/

/-- A table as the core had it before the mend: the sender chose the place, an
owner state in an empty slot named nothing, and only the first owner state of
an act was checked. -/
def beforeMend (t : Table) : Table :=
  { t with
    kinds := t.kinds.map (fun k => (k.1, { k.2 with
      sits := .anywhere,
      naming := if k.2.naming == .must then .mustUnlessEmpty else k.2.naming })),
    code := { t.code with eachStart := false } }

def old : Table := beforeMend .v3

/-- The same act, sent to part 77, which nothing else uses. -/
def atUnusedPart (a : Act) : Act := { a with place := .part 77 }

-- anIAmHereClosesTheKeyWindow (hole 1): the base has revoked B's key, and A's
-- "I am here" has moved the fixed path past that. B's voice, signed with the
-- old key, is sent to an unused part; a close then cites it.
def closeWithB : List Act :=
  [voice 713 1 101 (close 711 (me 1) (some 100)) (some 100) (key := some 11)
     (stamp := { base := 1 }),
   close 711 (me 1 7 (some 11)) (some 100) [710, 713]]

#guard verdicts old bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB) ==
  [T, T, T, T]
#guard verdicts .v3 bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB) ==
  [T, R .code, T, R .live]
-- on the fixed path it was refused before the mend too
#guard verdicts old bKey lane3s [nowHere, signedVoice] == [T, R .backed]
-- Not a statement: on the page's table a key is read at the voice's own stamp
-- (L1), so there no "I am here" closes the window.
#guard verdicts .page bKey lane3s [nowHere, signedVoice] == [T, T]
-- Law 54, in the statement as restated: an "I am here" that the three
-- functions would take, under an id that the line already holds for another
-- thing, is not taken, and the window stays open
/-- A's earlier "I am here", under the same act id as `nowHere`. -/
def earlyHere : Act := { here 714 1 101 {} 7 (some 11) with id := nowHere.id }
#guard verdictAfter .v3 bKey lane3s [earlyHere] nowHere == T
#guard answerAfter .v3 bKey lane3s [earlyHere] nowHere == .used
#guard verdictAfter .v3 bKey lane3s [earlyHere, nowHere] signedVoice == T

-- theFixedPathIsNotTheSendersChoice (hole 2): the set time is 10 and the fixed
-- path's clock is at 100. A's two challenges are stamped 0 and sent to an
-- unused part; her removal of B and C follows at once.
def removeAtOnce (send : Act → Act) : List Act :=
  [here 800 1 101 { time := 100 }, send (challenge 361 1 101 2), send (challenge 362 1 101 3),
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 0]

#guard verdicts old b0 lane3t (removeAtOnce atUnusedPart) == [T, T, T, T, T]
#guard verdicts .v3 b0 lane3t (removeAtOnce atUnusedPart) ==
  [T, R .code, R .code, T, R .backed]
#guard verdicts .page b0 lane3t (removeAtOnce atUnusedPart) ==
  [T, R .code, R .code, T, R .backed]
-- on the fixed path the challenges start at 100
#guard verdicts .v3 b0 lane3t (removeAtOnce id) == [T, T, T, T, R .backed]

-- Why the place is asked in `Backed` and not in the code's refuser: this act
-- met every hypothesis of `mustTake` before the mend. A refuser that turned it
-- away would have made `mustTake` false.
def strayHere : Act := atUnusedPart (here 714 1 101)
#guard liveWith old.staleInLive strayHere lane3.started lane3.ended &&
  Backed strayHere lane3.started lane3.sent lane3.ended (judgingPoint old lane3 strayHere)
    (signInsFor old b0 lane3 strayHere) old && strayHere.level old lane3.started == 0
#guard !Backed strayHere lane3.started lane3.sent lane3.ended (judgingPoint .v3 lane3 strayHere)
  (signInsFor .v3 b0 lane3 strayHere) .v3

-- anEndSitsWhereWhatItEndsSits: D ends her right on part 5, from part 77
#guard verdicts old b0 lane3 [g1, endOf 715 (me 4) (.part 77) [301]] == [T, T]
#guard verdicts .v3 b0 lane3 [g1, endOf 715 (me 4) (.part 77) [301]] == [T, R .code]
#guard verdicts .v3 b0 lane3 [g1, endOf 715 (me 4) (.part 5) [301]] == [T, T]

/-- An act that starts a second row, in column `c` of the same part. -/
def twoRows (c : Nat) : Act :=
  { aRow with starts := aRow.starts ++
      [{ id := 502, kind := .row, holder := .person 1, payload := .body (.row (.value 9)),
         slot := some (1, c), src := some 101 }] }

-- anActAddsOneItemToASlot: two rows into one cell, and into two cells
#guard verdicts old b0 lane3 [twoRows 1] == [T]
#guard verdicts .v3 b0 lane3 [twoRows 1] == [R .code]
#guard verdicts .v3 b0 lane3 [twoRows 2] == [T]

/-- An owner act that starts two owner states: 800, which keeps T at 2, and 801,
which says `os`. -/
def twoStates (os : OwnerState) (v : List Id) (adds : List Seat := [])
    (first : OwnerState := os3 2) : Act :=
  let a := ownerAct 800 (me 1) 100 first v adds
  { a with starts := a.starts ++
      [{ id := 801, kind := .ownerState, holder := .person 1, payload := .body (.owners os),
         slot := some (0, 0), replaces := some 100 }] }

/-- A and B give it their voices. -/
def passTwo (act : List Id → Act) (state : Id := 100) : List Act :=
  [voice 811 1 101 (act []) (some state), voice 812 2 102 (act []) (some state), act [811, 812]]

def stateAfter (t : Table) (h : List Act) : Option OwnerState :=
  (ownerState (run t b0 lane3 h).state.started).map (·.2)

-- tIsAtLeastOneInEveryOwnerState (hole 3): the second state sets T to 0, and D,
-- who owns nothing, closes the lane with no voice
def hZero : List Act := passTwo (twoStates (os3 0)) ++ [close 820 (me 4) (some 801) []]
#guard verdicts old b0 lane3 hZero == [T, T, T, T]
#guard (stateAfter old hZero).map (·.T) == some 0
#guard verdicts .v3 b0 lane3 hZero == [T, T, R .code, R .live]
#guard (stateAfter .v3 hZero).map (·.T) == some 2

-- everyOwnerStateMeetsLaw18: the second state gives A a weight that reaches T
def osA : OwnerState := { seats := [⟨101, 1, 2⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := none, signatures := false }
#guard verdicts old b0 lane3 (passTwo (twoStates osA)) == [T, T, T]
#guard (stateAfter old (passTwo (twoStates osA))).map (fun os => os.family.wins [1]) == some true  -- edition 3: the family is by person (seat 101 is person 1)
#guard verdicts .v3 b0 lane3 (passTwo (twoStates osA)) == [T, T, R .code]
-- said alone, the same state was refused before the mend too
#guard verdicts old b0 lane3 (passTwo (fun v => ownerAct 800 (me 1) 100 osA v)) == [T, T, R .code]
-- its second half, by person (law 18, list 3): `hTwice` in item 6 above

-- Every owner state is checked on its own account, and not only because a slot
-- takes one: in a state made by hand with a second slot (98, which no first
-- state has), an act puts one owner state in each, and the second sets T to 0
def twoSlots : State :=
  { lane3 with started := lane3.started ++
      [{ id := 98, kind := .ownerState, holder := .system, payload := .body (.owners (os3 2)),
         slot := some (9, 9), place := .fixed }] }
def oneInEach (v : List Id) : Act :=
  { id := own (me 1) 800, sender := me 1, place := .fixed,
    starts := [{ id := 800, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 2)), slot := some (9, 9), replaces := some 98 },
               { id := 801, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 0)), slot := some (0, 0), replaces := some 100 }],
    standsOn := 98 :: v }
def hInEach : List Act := passTwo oneInEach 98
#guard verdicts old b0 twoSlots hInEach == [T, T, T]
#guard verdicts .v3 b0 twoSlots hInEach == [T, T, R .code]

-- The same hole let law 16 be passed by: D has no key and joins a lane whose
-- second state turns signatures on
def osD (signatures : Bool) : OwnerState := { seats := threeOwners ++ [⟨104, 4, 1⟩], T := 2, timer := none, signatures := signatures }
def hNoKey : List Act := passTwo (fun v => twoStates (osD true) v [⟨104, 4, 1⟩] (osD false))
#guard verdicts old b0 lane3 hNoKey == [T, T, T]
#guard verdicts .v3 b0 lane3 hNoKey == [T, T, R .code]

-- everyOwnerActHasItsOwnState: an owner state in an empty slot names nothing
def freshSlot (v : List Id) : Act :=
  { id := own (me 1) 830, sender := me 1, place := .fixed,
    starts := [{ id := 830, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 3)), slot := some (9, 9) }],
    standsOn := 100 :: v }
#guard verdicts old b0 lane3 (passTwo freshSlot) == [T, T, T]
#guard verdicts .v3 b0 lane3 (passTwo freshSlot) == [T, T, R .backed]
#guard oneOwnerSlot lane3 && oneOwnerSlot aBase && oneOwnerSlot aBase3 && oneOwnerSlot {}

-- noJudgeForTheWriterWhoCannotSee: the histories of item 5. In the first the
-- part's clock is not past D's stamp; in the second it is. The mend does not
-- touch it.
#guard reachedOf (run .page b5 lane3 hSeen₁).state (.part 5) == {}
#guard reachedOf (run .page b5 lane3 hSeen₂).state (.part 5) == { base := 1 }

/-- A challenges B and C, gives her voice, and removes both. `c` is the stamp of
the challenges, `r` that of the removal. -/
def timedRemoval (c r : Nat) : List Act :=
  [challenge 361 1 101 2 { time := c }, challenge 362 1 101 3 { time := c },
   voice 363 1 101 (removeBC [] 0) (some 100) (stamp := { time := c }), removeBC [363] r]

-- aStampAheadCapturesALane: true times 0, 0, 0, 1. Stamped 10 the removal is
-- taken; with the true time it is refused.
#guard verdicts .v3 b0 lane3t (timedRemoval 0 10) == [T, T, T, T]
#guard verdicts .v3 b0 lane3t (timedRemoval 0 1) == [T, T, T, R .backed]

-- aStampBehindCapturesALane: the true time is 100 throughout. The challenges
-- are stamped 0 on a quiet path. Stamped with the true time, or on a path that
-- an "I am here" has moved to 100, they start at 100 and the removal is refused.
#guard verdicts .v3 b0 lane3t (timedRemoval 0 100) == [T, T, T, T]
#guard verdicts .v3 b0 lane3t (timedRemoval 100 100) == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (here 800 1 101 { time := 100 } :: timedRemoval 0 100) ==
  [T, T, T, T, R .backed]

-- silenceTakesTheSetTime: with true stamps the removal waits the set time
#guard verdicts .v3 b0 lane3t (timedRemoval 100 109) == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (timedRemoval 100 110) == [T, T, T, T]

/-- Every stamp of a timed history is within `behind` and `ahead` of its true
time (law 58): `Timed.within`, by evaluation. -/
def withinDoor (h : Timed) (behind ahead : Nat) : Bool :=
  h.all (fun x => decide (x.1 ≤ x.2.stamp.time + behind) && decide (x.2.stamp.time ≤ x.1 + ahead))

/-- Every act of `h` at the true time `now`. -/
def allAt (now : Nat) (h : List Act) : Timed := h.map (fun a => (now, a))

-- aTimerAtTheSumRemovesAtOnce (P16): a door's time may be 5 behind and 5
-- ahead. The true time is 5 throughout. A's challenges go through a door that
-- is 5 behind and her removal through one that is 5 ahead. The timer is set to
-- 10, the sum, and B and C are removed with no time to answer.
#guard withinDoor (allAt 5 (timedRemoval 0 10)) 5 5
#guard !withinDoor (allAt 5 (timedRemoval 0 10)) 4 5 && !withinDoor (allAt 5 (timedRemoval 0 10)) 5 4
#guard verdicts .v3 b0 lane3t (timedRemoval 0 10) == [T, T, T, T]
#guard (ownerState (run .v3 b0 lane3t (timedRemoval 0 10)).state.started).map
  (fun x => x.2.seats.map (·.person)) == some [1]
-- with the stamps as far apart as those two distances allow, and no further,
-- a set time above the sum is not reached: silenceTakesTheSetTime's margin
#guard withinDoor (allAt 5 (timedRemoval 0 9)) 5 5
#guard verdicts .v3 b0 lane3t (timedRemoval 0 9) == [T, T, T, R .backed]

/-! ## 10. What the third pass adds -/

/-! ### The line keeps its act ids (law 54) -/

/-- Another row, sent under the act id of `aRow`. -/
def aRow' : Act := { row 600 (me 1) 5 101 4 with id := own (me 1) 500 }

-- aRepeatIsAnsweredNotJudged: the same act again is answered with the verdict
-- that was kept, taken or refused, and is not judged again
#guard replies .v3 b0 lane3 [aRow, aRow, dRow, dRow] ==
  [.judged T, .again T, .judged (R .live), .again (R .live)]  -- edition 3: law 59, was R .backed
#guard (lineOf [aRow, aRow, dRow, dRow]).record.length == 2
-- the same act through another door: the stamp and the sign-in outcome are the
-- door's, and are not part of what was sent
#guard replies .v3 b0 lane3
  [aRow, { aRow with stamp := { time := 9 }, sender := { aRow.sender with signedAt := 3 } }] ==
  [.judged T, .again T]
-- another thing under a used id gets a word and changes nothing
#guard replies .v3 b0 lane3 [aRow, aRow'] == [.judged T, .used]
#guard lineOf [aRow, aRow'] == lineOf [aRow]
-- a refused act uses up its id (L25): D's row is refused; with a right she
-- sends another row under the same id, and gets the word
#guard replies .v3 b0 lane3 [dRow, g1, { row 502 (me 4) 5 301 3 with id := own (me 4) 501 }] ==
  [.judged (R .live), .judged T, .used]  -- edition 3: law 59, was R .backed
-- anActIdIsUsedOnce: before the third pass the line kept no act ids, and two
-- taken acts carried one
#guard replies .page b0 lane3 [aRow, aRow'] == [.judged T, .judged T]
#guard ((lineOf [aRow, aRow', aRow, dRow, dRow]).record.map (·.act.id)) ==
  [own (me 1) 500, own (me 4) 501]

-- nobodyElseUsesHerIds: D sends a row under an id of A's. It is refused in the
-- code's name and does not use the id: A's own act under it is judged.
def dAsA : Act := { row 502 (me 4) 5 101 3 with id := own (me 1) 500 }
#guard replies .v3 b0 lane3 [dAsA, aRow] == [.judged (R .code), .judged T]
#guard replies .v3 b0 lane3 [g1, { row 502 (me 4) 5 301 3 with id := own (me 1) 500 }, aRow] ==
  [.judged T, .judged (R .code), .judged T]

-- Not a statement any more: `aTakenActIsNotTakenAgain`. The three functions
-- would take `aRow` after `aRow'`, and again after that: the line does not,
-- because its id is used.
#guard verdictAfter .v3 b0 lane3 [aRow'] aRow == T
#guard answerAfter .v3 b0 lane3 [aRow'] aRow == .used
#guard verdictAfter .v3 b0 lane3 ([aRow'] ++ [aRow]) aRow == T

/-! ### An act that does nothing (L20) -/

-- anActThatDoesNothingIsRefused: D has signed in and holds nothing. Before the
-- third pass her empty act is taken and moves the clock of part 5.
#guard verdicts .v3 b0 lane3 [idle] == [R .code]
#guard reachedOf (stateOf [idle]) (.part 5) == {}
#guard verdicts .page b0 lane3 [idle] == [T]
#guard reachedOf (run .page b0 lane3 [idle]).state (.part 5) == { edition := 7 }
-- an "I am here" starts its mark, so it is not such an act
#guard verdicts .v3 b0 lane3 [here 2 1 101] == [T]

/-! ### The cause of a stored reaction's act (laws 42, 44, 45) -/

/-- A installs reaction `r`: she lends it see and write on a part. -/
def install (id : Id) (r part : Nat) : Act :=
  lend id (me 1) 101 (.reaction r) ⟨part, true, true, false⟩

/-- An act that the core's runner sends for reaction `r`, fired by `cause`: a
row into cell (2, id) of a part. Its id comes from its cause; the stamp holds
the cause's id, the place it sat in, and the length of the chain. -/
def react (id : Id) (r : Nat) (cause : Act) (part : Nat) (src : Id) (depth : Nat := 1)
    (stands : List Id := []) : Act :=
  { id := .caused (.reaction r) cause.id, sender := reaction r, place := .part part,
    starts := [{ id := id, kind := .row, holder := .reaction r,
                 payload := .body (.row (.value 1)),
                 slot := some (2, (match id.act with
                                   | .picked _ _ v => v
                                   | _ => 0)), src := some src }],
    standsOn := src :: stands,
    cause := some ⟨cause.id, some cause.place, depth⟩ }

/-- A release from a part, lent to reaction `r` from the right `src`. -/
def release (id : Id) (s : Sender) (src : Id) (r part : Nat) : Act :=
  { id := own s id, sender := s, place := .part part,
    starts := [{ id := id, kind := .release, holder := .reaction r,
                 payload := .body (.right ⟨part, true, false, false⟩), src := some src,
                 hangs := true }],
    standsOn := [src] }

def hReact : List Act := [install 330 7 5, aRow]
def fired : Act := react 540 7 aRow 5 330

-- onlyAReactionCarriesACause: the reaction's act is taken; it signs in through
-- no way
#guard verdicts .v3 b0 lane3 (hReact ++ [fired]) == [T, T, T]
-- a person's act with a cause, and a reaction's act with none, are refused
#guard verdicts .v3 b0 lane3
  [aRow, { row 502 (me 1) 5 101 3 with id := .caused (.person 1) aRow.id,
                                       cause := some ⟨aRow.id, some (.part 5), 1⟩ }] ==
  [T, R .backed]
#guard verdicts .v3 b0 lane3
  (hReact ++ [{ fired with id := own (reaction 7) 9, cause := none }]) == [T, T, R .backed]
-- an agent's act carries none either
#guard verdicts .v3 b0 lane3
  [g1, g2, aRow, { row 502 (agent 9) 5 302 3 with id := .caused (.agent 9) aRow.id,
                                                  cause := some ⟨aRow.id, some (.part 5), 1⟩ }] ==
  [T, T, T, R .backed]
-- its id comes from its cause: an id of its own choosing is refused in the
-- code's name
#guard verdicts .v3 b0 lane3 (hReact ++ [{ fired with id := own (reaction 7) 9 }]) ==
  [T, T, R .code]

-- aCauseFiresAReactionOnce: a second run sends the same act and is answered;
-- another act of the same reaction for the same cause gets the word
#guard replies .v3 b0 lane3 (hReact ++ [fired, fired, react 541 7 aRow 5 330]) ==
  [.judged T, .judged T, .judged T, .again T, .used]
-- another reaction is fired by the same cause, once
#guard verdicts .v3 b0 lane3
  (hReact ++ [install 331 8 5, fired, react 541 8 aRow 5 331]) == [T, T, T, T, T]

-- aChainOfCausesHasAMaximum: reaction 8 is fired by reaction 7's act. The
-- chain is 2 long; with the maximum at 1 it is refused.
def hChain : List Act := hReact ++ [install 331 8 5, fired]
def second : Act := react 542 8 fired 5 331 2
#guard verdicts .v3 b0 lane3 (hChain ++ [second]) == [T, T, T, T, T]
#guard verdicts (v3WithMaxCauses 1) b0 lane3 (hChain ++ [second]) == [T, T, T, T, R .backed]
#guard verdicts (v3WithMaxCauses 0) b0 lane3 (hReact ++ [fired]) == [T, T, R .backed]
-- the stamp is checked against the line's record: a chain said shorter than
-- it is, a place the cause did not sit in, a cause that was refused, and a
-- cause the line does not hold are each refused in the code's name
#guard verdicts .v3 b0 lane3 (hChain ++ [react 542 8 fired 5 331 1]) == [T, T, T, T, R .code]
#guard verdicts .v3 b0 lane3
  (hReact ++ [{ fired with cause := some ⟨aRow.id, some (.part 6), 1⟩ }]) == [T, T, R .code]
#guard verdicts .v3 b0 lane3 ([install 330 7 5, dRow, react 540 7 dRow 5 330]) ==
  [T, R .live, R .code]  -- edition 3: law 59, was R .backed
#guard verdicts .v3 b0 lane3 [install 330 7 5, fired] == [T, R .code]
-- a cause in another lane: the stamp says so and is believed, as a door's is
-- (law 3). If the line does hold the cause, saying so is refused.
def fromAfar : Act :=
  { react 540 7 aRow 5 330 1 [333] with cause := some ⟨aRow.id, none, 3⟩ }
/-- A releases reaction 7, from part 5. -/
def relA : Act :=
  { id := own (me 1) 333, sender := me 1, place := .part 5,
    starts := [{ id := 333, kind := .release, holder := .reaction 7,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 101,
                 hangs := true }],
    standsOn := [101] }
-- (fourth pass, law 45: a cause in another lane is refused, release or not)
#guard verdicts .v3 b0 lane3 [install 330 7 5, relA, fromAfar] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 (hReact ++ [relA, fromAfar]) == [T, T, T, R .code]
-- a chain is at least 1 long, whoever stamped it
#guard verdicts .v3 b0 lane3
  [install 330 7 5, relA, { fromAfar with cause := some ⟨aRow.id, none, 0⟩ }] ==
  [T, T, R .backed]

-- aReactionWritesWhereItsCauseSat, across lanes: the act does not sit where
-- its cause sat, so it has to stand on a live release (law 45). The release
-- that law 45 means is lent from a see on the source, in the source's lane,
-- which this gate cannot read (law 3). What it can ask is a release that the
-- reaction holds in this lane: without one the act is refused, and when the
-- see that release was lent from ends, it is refused again.
#guard verdicts .v3 b0 lane3
  [install 330 7 5, { fromAfar with standsOn := [330] }] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [install 330 7 5, fromAfar] == [T, R .live]
#guard verdicts .v3 b0 lane3
  [install 330 7 5, g1, release 333 (me 4) 301 7 5, fromAfar] == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3
  [install 330 7 5, g1, release 333 (me 4) 301 7 5, endG, fromAfar] == [T, T, T, T, R .live]

-- aReactionWritesWhereItsCauseSat, in one lane: reaction 7 may write on parts
-- 5 and 6. Its cause sat in part 5. Its row into part 6 is refused; with a
-- release from part 5, lent by A, it is taken.
def hTwoParts : List Act := hReact ++ [install 331 7 6]
#guard verdicts .v3 b0 lane3 (hTwoParts ++ [react 543 7 aRow 6 331]) == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3
  (hTwoParts ++ [release 332 (me 1) 101 7 5, react 543 7 aRow 6 331 1 [332]]) ==
  [T, T, T, T, T]
-- a lend of see on the source is not a release: the reaction holds one (330)
#guard verdicts .v3 b0 lane3 (hTwoParts ++ [react 543 7 aRow 6 331 1 [330]]) ==
  [T, T, T, R .backed]
-- a release from another part does not do
#guard verdicts .v3 b0 lane3
  (hTwoParts ++ [release 332 (me 1) 101 7 6, react 543 7 aRow 6 331 1 [332]]) ==
  [T, T, T, T, R .backed]
-- a release comes from a person who may see the source, and ends when the see
-- it was lent from ends: D lends it from her see, and loses that see
#guard verdicts .v3 b0 lane3
  (hTwoParts ++ [g1, release 332 (me 4) 301 7 5, react 543 7 aRow 6 331 1 [332]]) ==
  [T, T, T, T, T, T]
#guard verdicts .v3 b0 lane3
  (hTwoParts ++ [g1, release 332 (me 4) 301 7 5, endG, react 543 7 aRow 6 331 1 [332]]) ==
  [T, T, T, T, T, T, R .live]
#guard verdicts .v3 b0 lane3
  (hTwoParts ++ [dWrite, release 332 (me 4) 372 7 5]) == [T, T, T, T, R .backed]
-- aReleaseIsAPersonsToAReaction: a release comes from a person. Agent 9, which
-- D lent see on part 5, cannot release reaction 7; and D cannot release an
-- agent, only a stored reaction.
def agentSees : Act := lend 316 (me 4) 301 (.agent 9) ⟨5, true, false, false⟩
#guard verdicts .v3 b0 lane3 [g1, agentSees, release 332 (agent 9) 316 7 5] == [T, T, R .backed]
#guard verdicts .v3 b0 lane3 [g1, release 332 (me 4) 301 7 5] == [T, T]
def releaseToAgent : Act :=
  { id := own (me 4) 332, sender := me 4, place := .part 5,
    starts := [{ id := 332, kind := .release, holder := .agent 9,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301,
                 hangs := true }],
    standsOn := [301] }
#guard verdicts .v3 b0 lane3 [g1, releaseToAgent] == [T, R .backed]
-- a release is lent from a see: one that names no see is refused
def blindRelease : Act :=
  { id := own (me 1) 332, sender := me 1, place := .part 5,
    starts := [{ id := 332, kind := .release, holder := .reaction 7,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some 101,
                 hangs := true }],
    standsOn := [101] }
#guard verdicts .v3 b0 lane3 (hTwoParts ++ [blindRelease]) == [T, T, T, R .backed]
-- a person is never held back by this: A, whose row sat in part 5, writes
-- into part 6
#guard verdicts .v3 b0 lane3 [aRow, row 506 (me 1) 6 101 3] == [T, T]
-- before the third pass no check read a cause
#guard verdicts .page b0 lane3 (hTwoParts ++ [{ react 543 7 aRow 6 331 with sender :=
  { who := .reaction 7, verifier := 7 } }]) == [T, T, T, T]

-- What a person's stored reactions do counts against her, per part (law 43):
-- with a limit of 2 on part 5, A's lend and her row fill it, and the
-- reaction's row is refused
#guard verdicts .v3 b0 lane3
  (control 340 (me 1) 101 5 .limit (.num 2) :: hReact ++ [fired]) == [T, T, T, R .limit]
#guard verdicts .v3 b0 lane3
  (control 340 (me 1) 101 5 .limit (.num 3) :: hReact ++ [fired]) == [T, T, T, T]

/-! ### A closed lane (law 20) -/

/-- The lane with its timer at 10, closed by A and B. D's bytes are in it. -/
def hShut : List Act :=
  [g1, up, voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100),
   cl [351, 352]]
def erase (v : List Id) : Act := endOf 420 (me 1) (.part 5) [401] v
/-- What a closed lane still takes: the voices for an erase by T and the erase;
a challenge, a voice for a removal by silence, and the removal. -/
def hStill : List Act :=
  [voice 421 1 101 (erase []) (some 100), voice 422 2 102 (erase []) (some 100),
   erase [421, 422],
   challenge 361 1 101 2, challenge 362 1 101 3,
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10]

-- aClosedLaneStillTakes
#guard openOf (run .v3 b0 lane3t hShut).state == .closed
#guard verdicts .v3 b0 lane3t (hShut ++ hStill) == [T, T, T, T, T, T, T, T, T, T, T, T]
#guard (ownerState (run .v3 b0 lane3t (hShut ++ hStill)).state.started).map
  (fun x => x.2.seats.map (·.person)) == some [1]
-- an "I am here" is taken there, and stops the removal
#guard verdicts .v3 b0 lane3t
  (hShut ++ [challenge 361 1 101 2, challenge 362 1 101 3, here 365 2 102, here 366 3 103,
             voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10]) ==
  [T, T, T, T, T, T, T, T, T, T, R .backed]
-- where a closed lane does not take a removal by silence, close refuses the
-- removal itself; (edition 4, D4, law 20: "A closed lane takes any voice") it
-- takes the voice for it
#guard verdicts { Table.v3 with closedTakesSilence := false } b0 lane3t
  (hShut ++ hStill.drop 3) == [T, T, T, T, T, T, T, T, R .close]
#guard verdicts { Table.v3 with closedTakesSilence := false } b0 lane3t
  (hShut.take 4 ++ (hStill.drop 3).take 3 ++ [cl [351, 352], removeBC [363] 10]) ==
  [T, T, T, T, T, T, T, T, R .close]
#guard verdicts .v3 b0 lane3t
  (hShut.take 4 ++ (hStill.drop 3).take 3 ++ [cl [351, 352], removeBC [363] 10]) ==
  [T, T, T, T, T, T, T, T, T]
-- before the third pass close refused a challenge too
#guard verdicts .page b0 lane3t
  ([voice 351 1 101 (close 350 (me 1) none) none, voice 352 2 102 (close 350 (me 1) none) none,
    close 350 (me 1) none [351, 352], challenge 361 1 101 2]) == [T, T, T, R .close]

-- aClosedLaneKeepsItsOwnersButForSilence: nothing else changes its owners.
-- A and B, with voices given before the close, cannot remove C by T, though
-- the act has the very shape of a removal; nor raise T; nor change the timer.
def removeCByT (v : List Id) : Act :=
  ownerAct 371 (me 1) 100 { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩], T := 2, timer := some 10, signatures := false } v [] [103]
def offTimer (v : List Id) : Act := ownerAct 372 (me 1) 100 { seats := threeOwners, T := 2, timer := none, signatures := false } v
def hBefore (act : List Id → Act) : List Act :=
  [voice 811 1 101 (act []) (some 100), voice 812 2 102 (act []) (some 100)] ++ hShut.drop 2
#guard verdicts .v3 b0 lane3t (hBefore removeCByT ++ [removeCByT [811, 812]]) ==
  [T, T, T, T, T, R .close]
#guard verdicts .v3 b0 lane3t (hBefore offTimer ++ [offTimer [811, 812]]) ==
  [T, T, T, T, T, R .close]
-- the same two acts are taken while the lane is open
#guard verdicts .v3 b0 lane3t (passTwo removeCByT) == [T, T, T]
#guard verdicts .v3 b0 lane3t (passTwo offTimer) == [T, T, T]
-- (edition 4, D4, law 20: "A closed lane takes any voice. A voice by itself
-- changes nothing: the act it is for is what is judged when it lands") a voice
-- for an owner act that ends an ownership and changes something else is taken
-- in a closed lane; the act it is for is refused there (above)
#guard verdicts .v3 b0 lane3t
  (hShut ++ [voice 811 1 101
    (ownerAct 373 (me 1) 100 { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩], T := 2, timer := none, signatures := false } [] [] [103])
    (some 100)]) == [T, T, T, T, T, T]
-- (edition 4, D4, law 20) a voice for an owner act that is not a removal by
-- silence is taken; a row is refused by close; the ending of a permission is
-- not
#guard verdicts .v3 b0 lane3t
  (hShut ++ [voice 811 1 101 (offTimer []) (some 100), row 380 (me 4) 5 301 1,
             endOf 382 (me 4) (.part 5) [301]]) == [T, T, T, T, T, T, R .close, T]

/-! ### Making a lane (law 55) -/

/-- The act that makes a lane: its "open", its one ownership, and its first
owner state. The lane's id is the id of this act. -/
def make (id : Id) (s : Sender) (owner : Nat) (signatures : Bool := false) : Act :=
  let n := (match id.act with
            | .picked _ _ v => v
            | _ => 0)
  { id := own s id, sender := s, place := .fixed,
    starts := [{ id := id, kind := .lane, holder := .person owner, payload := .body .none },
               { id := Id.ofNat (n + 1), kind := .ownership, holder := .person owner,
                 payload := .body .none },
               { id := Id.ofNat (n + 2), kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨Id.ofNat (n + 1), owner, 1⟩], T := 1, timer := none, signatures := signatures }),
                 slot := some (0, 0) }] }

/-- The owners of a line that began with nothing in it. -/
def ownersOf (base : BaseRecord) (h : List Act) : Option (List Nat) :=
  (ownerState (run .v3 base {} h).state.started).map (fun x => x.2.seats.map (·.person))

-- aLaneIsBornWithOneOwner: by default any person who has signed in makes a
-- lane, and is its one owner. It is then a lane: she writes in it.
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, row 20 (me 4) 5 11 1] == [T, T]
#guard ownersOf b0 [make 10 (me 4) 4] == some [4]
#guard openOf (run .v3 b0 {} [make 10 (me 4) 4]).state == .open
-- a person who has not signed in makes none (law 16); nobody names another
-- person as the owner
#guard verdicts .v3 b0 {} [make 10 (me 5) 5] == [R .code]
#guard verdicts .v3 b0 {} [make 10 (me 4) 3] == [R .policy]
-- it is born with one owner, and made once
#guard verdicts .v3 b0 {}
  [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts.take 1 ++
      [{ id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
       { id := 13, kind := .ownership, holder := .person 3, payload := .body .none },
       { id := 12, kind := .ownerState, holder := .person 4,
         payload := .body (.owners { seats := [⟨11, 4, 1⟩, ⟨13, 3, 1⟩], T := 2, timer := none, signatures := false }),
         slot := some (0, 0) }] }] == [R .backed]
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, make 20 (me 3) 3] == [T, R .backed]
-- nor does a second making act pass that keeps the owner she has: C would set
-- D's timer with no voice of hers
def remake : Act :=
  { id := own (me 3) 30, sender := me 3, place := .fixed,
    starts := [{ id := 30, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 32, kind := .ownerState, holder := .person 3,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1, timer := some 1, signatures := false }),
                 slot := some (0, 0) }] }
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, remake] == [T, R .backed]
-- it starts one "open", and its owner state sits in the one slot that every
-- owner state of the lane will sit in
#guard verdicts .v3 b0 {}
  [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts ++
      [{ id := 14, kind := .lane, holder := .person 4, payload := .body .none }] }] ==
  [R .backed]
#guard verdicts .v3 b0 {}
  [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts.take 2 ++
      [{ id := 12, kind := .ownerState, holder := .person 4,
         payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1, timer := none, signatures := false }), slot := some (9, 9) }] }] ==
  [R .backed]
-- a line that is not made takes nothing else
#guard verdicts .v3 b0 {} [here 2 4 11, row 20 (me 4) 5 11 1, idle] ==
  [R .live, R .live, R .code]
-- the base's owners narrow it to persons who hold a right, as data
def bNarrow : BaseRecord := [{ pol0 with lanesByRight := true, makers := [(0, .person 3, 3)] }]
#guard verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy]
#guard verdicts .v3 bNarrow {} [make 10 (me 3) 3] == [T]
-- an agent makes a lane for the person at the root of its lend, as the base
-- holds it, and that person is its owner (step 0: law 55)
-- run 4, last round (laws 55, 60): the base also keeps agent 9 as person 4's,
-- as a base that reached this maker row does
def bAgent : BaseRecord := [{ pol0 with makers := [(0, .agent 9, 4)], agents := [(9, 4)] }]
#guard verdicts .v3 bAgent {} [make 10 (agent 9) 4] == [T]
#guard ownersOf bAgent [make 10 (agent 9) 4] == some [4]
#guard verdicts .v3 b0 {} [make 10 (agent 9) 4] == [R .policy]
#guard verdicts .v3 bAgent {} [make 10 (agent 9) 3] == [R .policy]
#guard verdicts .v3 [{ pol0 with lanesByRight := true, makers := [(0, .agent 9, 4)] }] {}
  [make 10 (agent 9) 4] == [R .policy]
-- the lane's id is the id of its making act, which carries its maker: nobody
-- else can make it first
#guard replies .v3 b0 {} [{ make 10 (me 3) 3 with id := own (me 4) 10 }, make 10 (me 4) 4] ==
  [.judged (R .code), .judged T]
-- a lane born with signatures on: its owner has a key (law 16), and the making
-- act is signed (law 32)
#guard verdicts .v3 b0 {} [make 10 (me 4) 4 true] == [R .backed]
#guard verdicts .v3 b0 {} [make 10 (me 1 7 (some 11)) 1 true] == [T]
#guard verdicts .v3 b0 {} [make 10 (me 1) 1 true] == [R .backed]
-- before the third pass nothing started a lane
#guard verdicts .page b0 {} [make 10 (me 4) 4] == [R .backed]
-- in the base: the owners narrow it by T, and any one owner gives a person
-- the right
def narrow (v : List Id) : Act :=
  { id := own (me 1) 640, sender := me 1, place := .policy,
    starts := [{ id := 640, kind := .lanesBy, holder := .person 1, payload := .body (.num 1),
                 slot := some (0, 0) }],
    standsOn := v }
def giveMaker : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 4,
    starts := [{ id := 641, kind := .maker, holder := .person 4, payload := .body .none }],
    standsOn := [101] }
#guard base3 [narrow [101]] == [R .backed]
-- D, who owns nothing in the base, gives herself no right
#guard base3 [{ giveMaker with sender := me 4, id := own (me 4) 641, standsOn := [] }] ==
  [R .backed]
-- the right is a person's, in her own record: the base's line gives none to
-- an agent
def agentMaker : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 4,
    starts := [{ id := 641, kind := .maker, holder := .agent 9, payload := .body .none }],
    standsOn := [101] }
#guard base3 [agentMaker] == [R .code]
#guard base3 (passBase narrow ++ [giveMaker]) == [T, T, T, T]
#guard (runBase .v3 aBase3 (passBase narrow ++ [giveMaker])).2.getLast?.map
  (fun p => (p.lanesByRight, p.makers)) == some (true, [(641, .person 4, 4)])
-- a lane reads it at the point its act is judged at: a door that has not
-- heard of the narrowing stamps an older point
def recN : BaseRecord := (runBase .v3 aBase3 (passBase narrow ++ [giveMaker])).2
-- (fourth pass, law 7: only the narrowing and the right make points)
#guard recN.length == 3
#guard verdicts .v3 recN {} [{ make 10 (me 4) 4 with stamp := { base := 2 } }] == [T]
#guard verdicts .v3 recN {} [{ make 10 (me 3) 3 with stamp := { base := 2 } }] == [R .policy]
#guard verdicts .v3 recN {} [{ make 10 (me 4) 4 with stamp := { base := 1 } }] == [R .policy]
#guard verdicts .v3 recN {} [{ make 10 (me 3) 3 with stamp := { base := 0 } }] == [T]

/-! ### The base's own kinds (laws 22, 52, 56) -/

/-- Person `p` adds a key for herself, in her own record. -/
def addKey (id : Id) (p k : Nat) (signedBy : Option Nat := none) : Act :=
  { id := own (me p) id, sender := me p 7 signedBy, place := .person p,
    starts := [{ id := id, kind := .key, holder := .person p, payload := .body (.num k) }] }

-- onlyAPersonAddsHerKey: D has signed in and has no key. Her first key comes
-- by signing in; a further key is signed by a key she already has.
#guard base3 [addKey 650 4 44] == [T]
#guard base3 [addKey 650 4 44, addKey 651 4 45] == [T, R .backed]
#guard base3 [addKey 650 4 44, addKey 651 4 45 (some 44)] == [T, T]
#guard (runBase .v3 aBase3 [addKey 650 4 44, addKey 651 4 45 (some 44)]).2.getLast?.map
  (·.keys) == some [(1, 11), (2, 12), (3, 13), (4, 44), (4, 45)]
-- a key sits in its own person's record, and nobody adds one for another
#guard base3 [{ addKey 650 4 44 with place := .person 2 }] == [R .code]
#guard base3 [{ addKey 650 4 44 with sender := me 1, id := own (me 1) 650 }] == [R .backed]
-- the first key needs no signature, and nothing on the base's fixed path is
-- asked of it (L22): the same act on the fixed path is refused for its place
#guard base3 [{ addKey 650 4 44 with place := .fixed }] == [R .code]
-- a key is a kind of the base: a lane takes none, made or not
#guard verdicts .v3 b0 {} [addKey 650 4 44] == [R .backed]
#guard verdicts .v3 b0 lane3 [addKey 650 4 44] == [R .backed]

-- aKeyIsRevokedByItsPersonOrByT: B revokes her own key; A alone cannot revoke
-- it; A and C by T can
def revokeB (v : List Id) : Act := endOf 652 (me 1) (.person 2) [92] v
#guard base3 [dropKeyS] == [T]
#guard base3 [revokeB [101]] == [R .backed]
#guard base3 [voice 681 1 101 (revokeB []) (some 100) (some 11),
              voice 683 3 103 (revokeB []) (some 100) (some 13),
              { revokeB [681, 683] with sender := me 1 7 (some 11) }] == [T, T, T]
-- (fourth pass, law 32: unsigned, an act on her keys is refused)
#guard base3 [dropKey] == [R .backed]
-- a revoked key stops working on the base's fixed path: B's "I am here"
#guard base3 [here 653 2 102 {} 7 (some 12)] == [T]
#guard base3 [dropKeyS, here 653 2 102 {} 7 (some 12)] == [T, R .backed]
-- revoking a key and erasing a vault entry only take away (law 19): level 0.
-- D erases her own entry; A alone cannot erase it; by T the owners can
#guard Act.level .v3 aBase3.started (endOf 654 (me 4) (.person 4) [97]) == 0
#guard base3 [endOf 654 (me 4) (.person 4) [97]] == [T]
#guard base3 [endOf 654 (me 1) (.person 4) [97] [101]] == [R .backed]
#guard base3 (passBase (fun v => endOf 654 (me 1) (.person 4) [97] v)) == [T, T, T]

-- noKeyAfterTheLastIsRevoked (P15): once B's last key is revoked, signing in
-- does not give her another. On the other reading it does: whoever can sign in
-- as B revokes her key and adds a new one.
#guard base3 [dropKeyS, addKey 655 2 22] == [T, R .backed]
#guard (runBase { Table.v3 with firstKeyEver := false } aBase3
  [dropKeyS, addKey 655 2 22]).1.verdicts == [T, T]
-- Not a statement: on that other reading the level-0 lemma fails in one line.
-- B's unsigned key is refused while she holds key 12 and taken once she has
-- revoked it, which is an end at level 0; the judging point is the same.
def firstAgain : Table := { Table.v3 with firstKeyEver := false }
#guard verdictAfter firstAgain rec0 aBase3 [] (addKey 655 2 22) == R .backed
#guard verdictAfter firstAgain rec0 aBase3 [dropKeyS] (addKey 655 2 22) == T
#guard judgingPoint firstAgain (run firstAgain rec0 aBase3 [dropKeyS]).state (addKey 655 2 22) ==
  judgingPoint firstAgain aBase3 (addKey 655 2 22)
#guard verdictAfter .v3 rec0 aBase3 [dropKeyS] (addKey 655 2 22) == R .backed
-- with a second key she signs the next one, and may then drop the first
#guard base3 [addKey 655 2 22 (some 12), dropKeyS, addKey 656 2 23 (some 22)] == [T, T, T]

-- aPolicyChangeTakesTOrAHand: by T the owners hand the global rules to D, who
-- then changes one alone. One owner hands nothing. A hand of another piece
-- does not reach this one. The hand is ended by its holder or by any one
-- owner, and then lets nothing through.
def handTo (id : Id) (to : Party) (k : Kind) (v : List Id) : Act :=
  { id := own (me 1) id, sender := me 1, place := .policy,
    starts := [{ id := id, kind := .hand, holder := to, payload := .body (.piece k) }],
    standsOn := v }
#guard base3 (passBase (handTo 660 (.person 4) .globalRule) ++ [setRule 661 (me 4) [660]]) ==
  [T, T, T, T]
#guard base3 [handTo 660 (.person 4) .globalRule [101]] == [R .backed]
#guard base3 (passBase (handTo 660 (.person 4) .cap) ++ [setRule 661 (me 4) [660]]) ==
  [T, T, T, R .backed]
#guard base3 (passBase (handTo 660 (.person 4) .globalRule) ++
  [endOf 662 (me 3) .policy [660] [103], setRule 661 (me 4) [660]]) == [T, T, T, T, R .live]
#guard base3 (passBase (handTo 660 (.person 4) .globalRule) ++
  [endOf 662 (me 4) .policy [660], setRule 661 (me 4) [660]]) == [T, T, T, T, R .live]
-- a hand is of a piece of the policy, and of nothing else
#guard base3 (passBase (handTo 660 (.person 4) .key)) == [T, T, R .backed]
-- the hand of the sign-in ways lets its holder end one; a hand of another
-- piece does not, and neither does one owner alone
#guard base3 (passBase (handTo 660 (.person 4) .cap) ++
  [endOf 663 (me 4) .policy [89] [660]]) == [T, T, T, R .backed]
#guard base3 [endWay [101]] == [R .backed]
#guard base3 (passBase (handTo 660 (.person 4) .signInWay) ++
  [endOf 663 (me 4) .policy [89] [660]]) == [T, T, T, T]
-- the other numbers of the policy change the same way: the cap, the longest
-- chain of lends
def setNum (id : Id) (k : Kind) (n : Nat) (v : List Id) : Act :=
  { id := own (me 1) id, sender := me 1, place := .policy,
    starts := [{ id := id, kind := k, holder := .person 1, payload := .body (.num n),
                 slot := some (0, 0) }],
    standsOn := v }
#guard base3 [setNum 664 .lendMax 1 [101]] == [R .backed]
#guard base3 [setNum 664 .cap 3 [101]] == [R .backed]
-- a new sign-in way is a change to the policy too
def addWay (v : List Id) : Act :=
  { id := own (me 1) 665, sender := me 1, place := .policy,
    starts := [{ id := 665, kind := .signInWay, holder := .person 1, payload := .body (.num 9) }],
    standsOn := v }
#guard base3 [addWay [101]] == [R .backed]
#guard (runBase .v3 aBase3 (passBase addWay)).2.getLast?.map (·.ways) == some [7, 8, 9]
#guard (runBase .v3 aBase3 (passBase (setNum 664 .lendMax 1))).2.getLast?.map (·.maxLends) ==
  some (some 1)
#guard (runBase .v3 aBase3 (passBase (setNum 664 .cap 3))).2.getLast?.map (·.cap) ==
  some (some 3)

-- Law 52's one power that is not the start or the end of a kind: giving a
-- permission from an ownership. One owner alone by default; where the table
-- says T, it takes voices (step 0: law 52).
def tGive : Table := { Table.v3 with ownerGive := .T }
#guard verdicts .v3 b0 lane3 [g1] == [T]
#guard verdicts tGive b0 lane3 [g1] == [R .backed]
#guard verdicts tGive b0 lane3
  [voice 811 1 101 g1 (some 100), voice 812 2 102 g1 (some 100),
   { g1 with standsOn := [101, 811, 812] }] == [T, T, T]
-- a holder who is not an owner gives as before
#guard verdicts tGive b0 lane3
  [voice 811 1 101 g1 (some 100), voice 812 2 102 g1 (some 100),
   { g1 with standsOn := [101, 811, 812] }, g5] == [T, T, T, T]

/-! ### Voices (law 53) -/

-- The three defaults, each as the table holds it.
-- 1. A voice is dead once the owner state it was given under is replaced
--    (`hSurvives true`, in item 6). Where the default is off, it counts on.
#guard verdicts { Table.v3 with voiceDiesWithState := false } b0 lane3 (hSurvives true) ==
  [T, T, T, T, T, T]
-- 2. Its owner can take it back before the act lands: A ends her voice, and
--    the close that cites it is refused. Where the voice's row has no ender,
--    she cannot.
def takeBack : Act := endOf 353 (me 1) .fixed [351]
def noTakeBack : Table :=
  { Table.v3 with kinds := Table.v3.kinds.map (fun k =>
      if k.1 == .voice then (k.1, { k.2 with endedBy := [] }) else k) }
#guard verdicts .v3 b0 lane3 ((hClosed.take 5).drop 3 ++ [takeBack, cl [351, 352]]) ==
  [T, T, T, R .live]
#guard verdicts noTakeBack b0 lane3 ((hClosed.take 5).drop 3 ++ [takeBack, cl [351, 352]]) ==
  [T, T, R .backed, T]
-- 3. It cannot be lent: an agent that borrows from A's ownership cannot give
--    A's voice
def lentVoice : Act :=
  { voice 354 1 101 (cl []) (some 100) with
    id := own (agent 9) 354, sender := agent 9, standsOn := [320] }
#guard verdicts .v3 b0 lane3
  [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, lentVoice] == [T, R .backed]
-- every act that takes T passes one way: the voices land first and are acts
-- of their own; an act that names itself as its own voice is not one
#guard verdicts .v3 b0 lane3 [cl []] == [R .backed]

/-! ### Rules and limits (laws 9, 13, 50) -/

-- Law 13, answer 13: a rule reads its part through what the sender may see.
-- D may write on part 5 and cannot see it. The part's rule reads the part only
-- for a row whose value is over 5. Her row of 3 is taken and her row of 9 is
-- refused. Under call 4, before the third pass, the rule refused her every
-- row.
def bigRule : Act := control 511 (me 1) 101 5 .rule (.rule (.bigRowsAtMost 5 0))
def dRows : List Act := [row 520 (me 4) 5 372 3, row 521 (me 4) 5 372 9]
#guard verdicts .v3 b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, T, R .rule]
#guard verdicts .page b0 lane3 ([dWrite, bigRule] ++ dRows) == [T, T, R .rule, R .rule]
#guard verdicts { Table.v3 with code := { Table.v3.code with rulesBySee := false } } b0 lane3
  ([dWrite, bigRule] ++ dRows) == [T, T, R .rule, R .rule]
-- a sender who sees gets what the rule says: with no row in the part yet, a
-- part that may hold one big row takes A's first and refuses her second
/-- A's row of 9 into cell (1, c) of part 5. -/
def bigRow (id c : Nat) : Act :=
  { id := own (me 1) (Id.ofNat id), sender := me 1, place := .part 5,
    starts := [{ id := Id.ofNat id, kind := .row, holder := .person 1, payload := .body (.row (.value 9)),
                 slot := some (1, c), src := some 101 }],
    standsOn := [101] }
#guard verdicts .v3 b0 lane3
  [control 511 (me 1) 101 5 .rule (.rule (.bigRowsAtMost 5 1)), bigRow 520 1, bigRow 521 2] ==
  [T, T, R .rule]
-- a rule that reads its part on every act refuses her on every act, on both
-- tables; a rule that looks only at the act runs for every sender
#guard verdicts .v3 b0 lane3
  ([dWrite, control 511 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))] ++ dRows) ==
  [T, T, R .rule, R .rule]
#guard verdicts .v3 b0 lane3
  ([dWrite, control 511 (me 1) 101 5 .rule (.rule (.valueAtMost 5))] ++ dRows) ==
  [T, T, T, R .rule]

-- Law 9: a global rule judges rows only, and looks only at the act. It is
-- given no rows: one that would read a part refuses every row. The base
-- stores none that reads a part.
def bGlobal (r : Rule) : BaseRecord := [{ pol0 with globalRules := [r] }]
#guard verdicts .v3 (bGlobal (.valueAtMost 5)) lane3
  [row 520 (me 1) 5 101 3, row 522 (me 1) 6 101 9, control 340 (me 1) 101 5 .limit (.num 9)] ==
  [T, R .rule, T]
#guard verdicts .v3 (bGlobal (.rowsAtMost 9)) lane3 [row 520 (me 1) 5 101 3] == [R .rule]
#guard verdicts .page (bGlobal (.rowsAtMost 9)) lane3 [row 520 (me 1) 5 101 3] == [T]
#guard base3 (passBase (fun v => setRule 602 (me 1) v (.rowsAtMost 9))) == [T, T, R .backed]
#guard (runBase .page aBase [hand, { newRule with starts := newRule.starts.map (fun st =>
  { st with payload := .body (.rule (.rowsAtMost 9)) }) }]).1.verdicts == [T, T]

-- Law 50: the limit in force is the lower of the lane's limit and the base's
-- cap at the judging point; a setting above the cap is kept
def bCap : BaseRecord := [{ pol0 with cap := some 1 }]
def bigLimit : Act := control 340 (me 1) 101 5 .limit (.num 9)
#guard verdicts .v3 bCap lane3 [bigLimit, g1, g4] == [T, T, R .limit]
#guard (viewOf .v3 (run .v3 bCap lane3 [bigLimit]).state g1).limit == some 9
#guard verdicts .v3 b0 lane3 [bigLimit, g1, g4] == [T, T, T]

end Machine.Pairs
