import Machine.Statements

/-!
# Test pairs for the statements

For each statement of `Machine/Statements.lean`, short histories in which the
guarded act is taken and in which it is refused, with the verdicts checked by
evaluation (`#guard`). Nothing here is a proof. A statement of the silence
operation has no history: its pair is two evaluations.

Persons: 1 (A), 2 (B), 3 (C), 4 (D). Sign-in ways: 7, and 8 where a way is
revoked. Ids are chosen by hand; an act that starts one item gives it the
act's own id.
-/

namespace Machine.Pairs

/-! ## Fixtures -/

/-- The policy of the base of `Statements.lean` as deployed. -/
def pol0 : Policy :=
  { ways := [7, 8], keys := [(1, 11), (2, 12), (3, 13)], signedIn := [1, 2, 3, 4] }

/-- A base that never changes: one point. -/
def b0 : BaseRecord := aRecord

#guard b0 == [pol0]
#guard aLane.sound && aBase.sound

/-- The lane of `Statements.lean`: A, B and C, each of weight 1, T = 2;
ownerships 101, 102, 103; owner state 100; "open" 99. -/
def lane3 : State := aLane

/-- The same lane with the silence timer on, set to 10. -/
def lane3t : State := aLane (timer := some 10)

/-- The same lane with signatures on. -/
def lane3s : State := aLane (signatures := true)

def me (p : Nat) (way : Nat := 7) (key : Option Nat := none) : Sender :=
  { who := .person p, verifier := way, key := key }

def agent (n : Nat) : Sender := { who := .agent n, verifier := 7 }

/-- A row into cell (1, 1) of a part, standing on the right `src`. -/
def row (id : Id) (s : Sender) (part : Nat) (src : Id) (v : Nat)
    (replaces : Option Id := none) (stamp : Stamp := {}) : Act :=
  { id := id, sender := s, place := .part part, stamp := stamp,
    starts := [{ id := id, kind := .row, holder := s.who, payload := .body (.row (.value v)),
                 slot := some (1, 1), src := some src, replaces := replaces }],
    standsOn := [src] }

/-- A give of a right to a person. -/
def give (id : Id) (s : Sender) (src : Id) (to : Party) (r : Right) (stamp : Stamp := {}) :
    Act :=
  { id := id, sender := s, place := .part r.part, stamp := stamp,
    starts := [{ id := id, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }],
    standsOn := [src] }

/-- A lend of a right. -/
def lend (id : Id) (s : Sender) (src : Id) (to : Party) (r : Right) : Act :=
  { id := id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }],
    standsOn := [src] }

/-- An act that only ends ids. -/
def endOf (id : Id) (s : Sender) (place : Place) (ends : List Id) (standsOn : List Id := [])
    (stamp : Stamp := {}) : Act :=
  { id := id, sender := s, place := place, stamp := stamp, ends := ends, standsOn := standsOn }

/-- A rule, limit or setting by one owner. -/
def control (id : Id) (s : Sender) (seat : Id) (part : Nat) (kind : Kind) (b : Body)
    (stamp : Stamp := {}) : Act :=
  { id := id, sender := s, place := .part part, stamp := stamp,
    starts := [{ id := id, kind := kind, holder := s.who, payload := .body b,
                 slot := some (0, 0) }],
    standsOn := [seat] }

/-- A voice of owner `p`, from her ownership `seat`, for the act `target`
standing on the owner state `state`. -/
def voice (id : Id) (p : Nat) (seat : Id) (target : Act) (state : Option Id)
    (key : Option Nat := none) (stamp : Stamp := {}) (way : Nat := 7) : Act :=
  { id := id, sender := me p way key, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .voice, holder := .person p,
                 payload := .names (contentOf target state), src := some seat, hangs := true }],
    standsOn := [seat] }

/-- An owner act: the whole new state, the state it replaces, the ownerships
it starts and ends, the voices it cites. -/
def ownerAct (id : Id) (s : Sender) (old : Id) (os : OwnerState) (voices : List Id := [])
    (adds : List Seat := []) (ends : List Id := []) (stamp : Stamp := {}) : Act :=
  { id := id, sender := s, place := .fixed, stamp := stamp,
    starts := adds.map (fun x => { id := x.id, kind := .ownership, holder := .person x.person,
                                   payload := .body .none }) ++
      [{ id := id, kind := .ownerState, holder := s.who, payload := .body (.owners os),
         slot := some (0, 0), replaces := some old }],
    ends := ends, standsOn := old :: voices }

/-- A close: it ends the lane's "open". -/
def close (id : Id) (s : Sender) (state : Option Id) (voices : List Id := []) : Act :=
  { id := id, sender := s, place := .fixed, ends := [99],
    standsOn := state.toList ++ voices }

/-- A challenge of one owner by another. -/
def challenge (id : Id) (p : Nat) (seat : Id) (against : Nat) (stamp : Stamp := {}) : Act :=
  { id := id, sender := me p, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .challenge, holder := .person p,
                 payload := .body (.person against) }],
    standsOn := [seat] }

/-- An "I am here". -/
def here (id : Id) (p : Nat) (seat : Id) (stamp : Stamp := {}) (way : Nat := 7) : Act :=
  { id := id, sender := me p way, place := .fixed, stamp := stamp,
    starts := [{ id := id, kind := .here, holder := .person p, payload := .body .none }],
    standsOn := [seat] }

def verdicts (t : Table) (base : BaseRecord) (s : State) (h : List Act) : List Verdict :=
  (run t base s h).verdicts

abbrev T := Verdict.taken
abbrev R := Verdict.refused

/-- A row with a digest, and the hold on its bytes. -/
def upload (id hold : Id) (s : Sender) (part : Nat) (src : Id) : Act :=
  { id := id, sender := s, place := .part part,
    starts := [{ id := id, kind := .row, holder := s.who,
                 payload := .body (.row (.value 1) (some 77)), slot := some (1, 1),
                 src := some src },
               { id := hold, kind := .hold, holder := s.who, payload := .body .none,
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

def lineOf (h : List Act) : Line := run .machine b0 lane3 h
def stateOf (h : List Act) : State := (lineOf h).state
def live (h : List Act) (i : Id) : Bool := stands (stateOf h).started (stateOf h).ended i

/-! ## 1. Shape -/

def aRow := row 500 (me 1) 5 101 3
/-- D holds nothing and stands on A's ownership. -/
def dRow := row 501 (me 4) 5 101 3

-- refusedChangesNothing, theStateOnlyGrows
#guard (step .machine b0 lane3 aRow).2 == T
#guard (step .machine b0 lane3 aRow).1.started.length == lane3.started.length + 1
#guard (step .machine b0 lane3 dRow).2 == R .backed
#guard (step .machine b0 lane3 dRow).1 == lane3

-- theGateEndsOnlyWhatIsNamed: owner B ends 301; what hangs on it is not named
#guard (lineOf [g1, g2, endOf 310 (me 2) (.part 5) [301] [102]]).verdicts == [T, T, T]
#guard (stateOf [g1, g2, endOf 310 (me 2) (.part 5) [301] [102]]).ended == [301]
#guard (lineOf [g1, g2, endOf 309 (agent 9) (.part 5) [301] [302]]).verdicts == [T, T, R .backed]
#guard (stateOf [g1, g2, endOf 309 (agent 9) (.part 5) [301] [302]]).ended == []

-- verdictsIgnoreBytesAndIndexes
def world (bytes : List Nat) (h : List Act) : World Nat :=
  World.run .machine b0 (fun n _ => n + 1) ⟨⟨lane3, []⟩, [], 0⟩ (h.map (fun a => (a, bytes)))
def up := upload 400 401 (me 4) 5 301

#guard (world [1, 2, 3] [g1, up]).line == (world [9] [g1, up]).line
#guard (world [1, 2, 3] [g1, up]).line == lineOf [g1, up]
#guard (world [1, 2, 3] [g1, up]).line.verdicts == [T, T]
#guard (world [1, 2, 3] [g1, up]).bytes == [(401, [1, 2, 3])]
#guard (world [1, 2, 3] [g1, up]).index == 2
-- an upload that is refused keeps no bytes (L17): here D stands on a right
-- that was never started
#guard (world [1, 2, 3] [up]).line.verdicts == [R .live]
#guard (world [1, 2, 3] [up]).bytes == []
-- reading the bytes needs see; ending the hold erases them
#guard (world [1, 2, 3] [g1, up]).read (.person 4) 401 == some [1, 2, 3]
#guard (world [1, 2, 3] [g1, up]).read (.agent 9) 401 == none
#guard (world [1, 2, 3] [g1, up, endOf 402 (me 4) (.part 5) [401]]).bytes == []

-- lanesDoNotReadEachOther
def store : Store := [(1, ⟨lane3, []⟩), (2, ⟨lane3, []⟩)]

#guard (Store.run .machine b0 store [(1, aRow), (2, dRow), (2, aRow), (1, dRow)]).line 1 ==
  some (lineOf [aRow, dRow])
#guard ((Store.run .machine b0 store [(1, aRow), (2, dRow), (2, aRow), (1, dRow)]).line 2).map
  (·.verdicts) == some [R .backed, T]

-- oneOwnerActPerOwnerState: an owner act that raises T to 3, sent twice
def os3 (t : Nat) : OwnerState := ⟨threeOwners, t, none, false⟩
def raiseT (id : Id) (v : List Id) : Act := ownerAct id (me 1) 100 (os3 3) v
def v201 := voice 201 1 101 (raiseT 110 []) (some 100)
def v202 := voice 202 2 102 (raiseT 110 []) (some 100)

#guard verdicts .machine b0 lane3 [v201, v202, raiseT 110 [201, 202], raiseT 111 [201, 202]] ==
  [T, T, T, R .live]
-- one voice of weight 1 does not reach T = 2
#guard verdicts .machine b0 lane3 [v201, raiseT 110 [201]] == [T, R .backed]

-- anIdStartsOnce, aTakenActIsNotTakenAgain
#guard verdicts .machine b0 lane3 [aRow, aRow] == [T, R .live]
#guard verdicts .machine b0 lane3
  [g1, endOf 320 (me 4) (.part 5) [301], endOf 320 (me 4) (.part 5) [301]] == [T, T, R .live]

-- Not a statement: what L18 asks for and the three components cannot hold.
-- Two taken acts carry one act id.
#guard verdicts .machine b0 lane3 [aRow, { row 600 (me 1) 5 101 4 with id := 500 }] == [T, T]
-- An act that starts nothing and ends nothing is taken, from anyone who has
-- signed in, and moves the clock of its place.
#guard verdicts .machine b0 lane3 [{ id := 1, sender := me 4, place := .part 5 }] == [T]
#guard reachedOf
  (stateOf [{ id := 1, sender := me 4, place := .part 5, stamp := { edition := 7 } }])
  (.part 5) == { edition := 7 }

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
def os2 : OwnerState := ⟨[⟨101, 1, 1⟩, ⟨102, 2, 1⟩], 2, none, false⟩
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
#guard verdicts .machine b0 lane3
  [g1, g4, give 306 (me 4) 304 (.person 3) ⟨5, true, true, false⟩,
   give 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩] == [T, T, R .backed, T]
-- a lend wider than its source
#guard verdicts .machine b0 lane3 [g1, g2, lend 306 (agent 9) 302 (.agent 10) full] ==
  [T, T, R .backed]

-- noGiveUnderALend: agent 9 cannot give from its borrow; it can lend on
#guard verdicts .machine b0 lane3
  [g1, g2, give 307 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩,
   lend 308 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩] == [T, T, R .backed, T]

-- nothingLentEndsItsSource: agent 9 cannot end 301; D, a lender above 303,
-- ends 303, and as its holder ends 301
#guard verdicts .machine b0 lane3
  [g1, g2, g3, endOf 309 (agent 9) (.part 5) [301] [302], endOf 311 (me 4) (.part 5) [303],
   endOf 312 (me 4) (.part 5) [301]] == [T, T, T, R .backed, T, T]

-- the longest chain of lends (L6): with a maximum of 1 the second lend is refused
#guard verdicts { Table.machine with maxChain := some 1 } b0 lane3 [g1, g2, g3] ==
  [T, T, R .backed]
#guard verdicts .page b0 lane3 [g1, g2, g3] == [T, T, T]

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
#guard verdicts .machine b0 lane3
  (hClosed ++ [row 380 (me 4) 5 301 1, endOf 381 (me 4 9) (.part 5) [301],
               endOf 382 (me 4) (.part 5) [301]]) ==
  [T, T, T, T, T, T, R .close, R .backed, T]
#guard openOf (stateOf hClosed) == .closed
-- each refuser on its own, before any close
#guard verdicts .machine b0 lane3
  [g1, control 340 (me 1) 101 5 .limit (.num 0), row 380 (me 4) 5 301 1] == [T, T, R .limit]
#guard verdicts .machine b0 lane3
  [g1, control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 0)), row 380 (me 4) 5 301 1] ==
  [T, T, R .rule]

-- theLevelZeroLemma: a limit of 1 on part 5; A's second give is refused, and
-- stays refused after D ends the first
def hHeld : List Act := [control 340 (me 1) 101 5 .limit (.num 1), g1]
def eHeld : Act := endOf 383 (me 4) (.part 5) [301]

#guard verdictAfter .machine b0 lane3 hHeld g4 == R .limit
#guard verdictAfter .machine b0 lane3 hHeld eHeld == T
#guard Act.level .machine (stateOf hHeld).started eHeld == 0
#guard verdictAfter .machine b0 lane3 (hHeld ++ [eHeld]) g4 == R .limit

-- levelZeroNeedsLimitsThatCountActs: where the limit counts what is held, the
-- same end frees room
def tHeld : Table := { Table.machine with countHeld := true }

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
def os1 : OwnerState := ⟨[⟨101, 1, 1⟩], 1, some 10, false⟩
def removeBC (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 1) 100 os1 v [] [102, 103] { time := time }
def hClock : List Act :=
  [voice 360 1 101 (cl []) (some 100), challenge 361 1 101 2, challenge 362 1 101 3,
   voice 363 1 101 (removeBC [] 0) (some 100)]
def eClock : Act := endOf 364 (me 1) .fixed [360] [] { time := 20 }

#guard verdicts .machine b0 lane3t hClock == [T, T, T, T]
#guard verdictAfter .machine b0 lane3t hClock (removeBC [363] 5) == R .backed
#guard verdictAfter .machine b0 lane3t hClock eClock == T
#guard Act.level .machine (run .machine b0 lane3t hClock).state.started eClock == 0
#guard verdictAfter .machine b0 lane3t (hClock ++ [eClock]) (removeBC [363] 5) == T

-- levelZeroNeedsAJudgingPointApartFromSee: the base caps part counts at 0
-- from point 1. D holds see (371) and write (372); part 5 has reached point
-- 1. Her row stamped 0 is refused. She ends her own see: on the machine it is
-- still refused; where a blind writer is judged at her own stamp it is taken.
def tBlind : Table := { Table.machine with blindAtOwnStamp := true }
def b2 : BaseRecord := [pol0, { pol0 with cap := some 0 }]
def hBlind : List Act :=
  [give 371 (me 1) 101 (.person 4) ⟨5, true, false, false⟩,
   give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩,
   control 373 (me 1) 101 5 .setting (.num 1) { base := 1 }]
def blindRow : Act := row 374 (me 4) 5 372 1
def eBlind : Act := endOf 375 (me 4) (.part 5) [371]

#guard verdictAfter .machine b2 lane3 hBlind blindRow == R .limit
#guard verdictAfter .machine b2 lane3 (hBlind ++ [eBlind]) blindRow == R .limit
#guard verdictAfter tBlind b2 lane3 hBlind blindRow == R .limit
#guard verdictAfter tBlind b2 lane3 hBlind eBlind == T
#guard Act.level tBlind (run tBlind b2 lane3 hBlind).state.started eBlind == 0
#guard verdictAfter tBlind b2 lane3 (hBlind ++ [eBlind]) blindRow == T
#guard reachedOf (run tBlind b2 lane3 (hBlind ++ [eBlind])).state (.part 5) ==
  reachedOf (run tBlind b2 lane3 hBlind).state (.part 5)

-- levelZeroNeedsOneLine, removalBelowTByARevokedSignInWay: B and C sign in
-- through way 8. In the base, owner A ends way 8: an end, at level 0. In the
-- lane A challenges both; their "I am here" is refused; her removal, with an
-- honest stamp of 10, is taken.
def revoke : Act := endOf 700 (me 1) (.part 0) [89] [101]
def recA : BaseRecord := (runBase .page aBase []).2
def recB : BaseRecord := (runBase .page aBase [revoke]).2
def hRevoked : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3,
   here 365 2 102 { base := 1, time := 1 } 8, here 366 3 103 { base := 1, time := 1 } 8,
   voice 363 1 101 (removeBC [] 0) (some 100)]

#guard (runBase .page aBase [revoke]).1.verdicts == [T]
#guard Act.level .page aBase.started revoke == 0
#guard recA.map (·.ways) == [[7, 8]] && recB.map (·.ways) == [[7, 8], [7]]
#guard verdicts .machine recA lane3t (hRevoked ++ [removeBC [363] 10]) ==
  [T, T, T, T, T, R .backed]
#guard verdicts .machine recB lane3t (hRevoked ++ [removeBC [363] 10]) ==
  [T, T, R .backed, R .backed, T, T]
#guard (ownerState (run .machine recB lane3t (hRevoked ++ [removeBC [363] 10])).state.started).map
  (fun x => x.2.seats.map (·.person)) == some [1]
-- on the machine's own table the base cannot end a sign-in way at all (P7)
#guard (runBase .machine aBase [revoke]).1.verdicts == [R .backed]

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
-- the same on the machine's table: P1 is open for both
#guard verdictAfter .machine b5 lane3 hSeen₁ blindRow == T
#guard verdictAfter .machine b5 lane3 hSeen₂ blindRow == R .limit
-- an owner reads every receipt
#guard ((run .page b5 lane3 (hSeen₂ ++ [blindRow])).seenBy 1).receipts.length == 3

/-! ## 6. Authority seams -/

def baseVerdicts (t : Table) (h : List Act) : List Verdict := (runBase t aBase h).1.verdicts

-- globalRulesChangeBelowT: owner A gives D write on part 2 of the base; D
-- changes a global rule. No voice is given.
def hand : Act := give 601 (me 1) 101 (.person 4) ⟨2, false, true, false⟩
def newRule : Act :=
  { id := 602, sender := me 4, place := .part 2,
    starts := [{ id := 602, kind := .globalRule, holder := .person 4,
                 payload := .body (.rule (.valueAtMost 1)), slot := some (0, 0),
                 src := some 601 }],
    standsOn := [601] }

#guard baseVerdicts .page [hand, newRule] == [T, T]
#guard (runBase .page aBase [hand, newRule]).2.map (·.globalRules) ==
  [[], [], [.valueAtMost 1]]
#guard baseVerdicts .machine [hand, newRule] == [T, R .backed]

-- anothersKeyIsWritten: owner A writes a key for person 2
def writeKey : Act :=
  { id := 603, sender := me 1, place := .part 1,
    starts := [{ id := 603, kind := .key, holder := .person 2, payload := .body (.num 66),
                 src := some 101 }],
    standsOn := [101] }

#guard baseVerdicts .page [writeKey] == [T]
#guard ((runBase .page aBase [writeKey]).2.getLast?.map (·.keys)) ==
  some [(1, 11), (2, 12), (3, 13), (2, 66)]
#guard baseVerdicts .machine [writeKey] == [R .backed]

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
#guard verdicts .machine b0 lane3 (hSurvives true) == [T, T, T, T, T, R .backed]
-- on the machine's table a close that stands on no owner state is refused
#guard verdicts .machine b0 lane3 (hSurvives false) == [T, T, T, T, T, R .backed]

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
#guard verdicts .machine b0 lane3 (hErase true) == [T, T, T, T, T, T, T, T]
-- the writer erases her own in the closed lane, on both tables
#guard verdictAfter .page b0 lane3 ((hErase false).take 5) (endOf 430 (me 4) (.part 5) [401]) == T

-- onePersonReachesTAlone: A and B add a second ownership for A. Each
-- ownership has weight 1 and T is 2, so law 18 counted by ownership passes.
-- A then closes the lane with her two voices alone.
def os4 : OwnerState := ⟨threeOwners ++ [⟨104, 1, 1⟩], 2, none, false⟩
def hTwice : List Act :=
  let add := fun (v : List Id) => ownerAct 630 (me 1) 100 os4 v [⟨104, 1, 1⟩]
  [voice 631 1 101 (add []) (some 100), voice 632 2 102 (add []) (some 100), add [631, 632],
   voice 633 1 101 (close 635 (me 1) none) none, voice 634 1 104 (close 635 (me 1) none) none,
   close 635 (me 1) none [633, 634]]

#guard verdicts .page b0 lane3 hTwice == [T, T, T, T, T, T]
#guard ((verdicts .machine b0 lane3 hTwice).take 3) == [T, T, R .code]

/-! ## 7. The base and doors -/

-- theBaseReadsItsOwnPast, theBaseAtItsOwnPositionDoesNot: A ends way 8; B,
-- through way 8 and a door that stamped point 0, then sets a rule
def late : Act := control 701 (me 2 8) 102 3 .rule (.rule (.valueAtMost 5))

#guard baseVerdicts .page [revoke, late] == [T, T]
#guard baseVerdicts { Table.page with baseAtOwnPosition := true } [revoke, late] ==
  [T, R .backed]

-- aRevokedKeyStillSigns, aVoiceNeedsAKeyHeldAtTheJudgingPoint: the base drops
-- B's key 12 at point 1. Her voice, signed with it and stamped 0, is taken
-- while the fixed path is at 0, and refused once A's "I am here" stamped 1
-- has moved it.
def bKey : BaseRecord := [pol0, { pol0 with keys := [(1, 11), (3, 13)] }]
def signedVoice : Act :=
  voice 710 2 102 (close 711 (me 1) (some 100)) (some 100) (key := some 12)

#guard verdicts .machine bKey lane3s [signedVoice] == [T]
#guard verdicts .machine bKey lane3s [here 712 1 101 { base := 1 }, signedVoice] ==
  [T, R .backed]
-- with no signature it is refused where signatures are on, and taken where not
#guard verdicts .machine bKey lane3s
  [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)] == [R .backed]
#guard verdicts .machine bKey lane3
  [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)] == [T]

-- captureByATimeStampAhead: A challenges B and C and removes both with a
-- stamp of 10, the set time; with a stamp of 9 she is refused
def hCapture (time : Nat) : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, voice 363 1 101 (removeBC [] 0) (some 100),
   removeBC [363] time]

#guard verdicts .machine b0 lane3t (hCapture 10) == [T, T, T, T]
#guard (ownerState (run .machine b0 lane3t (hCapture 10)).state.started).map
  (fun x => (x.2.seats.map (·.person), x.2.T)) == some ([1], 1)
#guard verdicts .machine b0 lane3t (hCapture 9) == [T, T, T, R .backed]
-- an "I am here" of B and of C stops it
#guard verdicts .machine b0 lane3t
  [challenge 361 1 101 2, challenge 362 1 101 3, here 365 2 102, here 366 3 103,
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10] ==
  [T, T, T, T, T, R .backed]
-- with the timer off nobody is removed by silence
#guard verdicts .machine b0 lane3 (hCapture 10) == [T, T, T, R .backed]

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

/-! ## 9. After the mend of 15 December 2026

Added with the statements of item 9. Nothing above this line was changed.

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

def old : Table := beforeMend .machine

/-- The same act, sent to part 77, which nothing else uses. -/
def atUnusedPart (a : Act) : Act := { a with place := .part 77 }

-- anIAmHereClosesTheKeyWindow (hole 1): the base has revoked B's key, and A's
-- "I am here" has moved the fixed path past that. B's voice, signed with the
-- old key, is sent to an unused part; a close then cites it.
def nowHere : Act := here 712 1 101 { base := 1 }
def closeWithB : List Act :=
  [voice 713 1 101 (close 711 (me 1) (some 100)) (some 100) (key := some 11)
     (stamp := { base := 1 }),
   close 711 (me 1) (some 100) [710, 713]]

#guard verdicts old bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB) ==
  [T, T, T, T]
#guard verdicts .machine bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB) ==
  [T, R .code, T, R .live]
-- on the fixed path it was refused before the mend too
#guard verdicts old bKey lane3s [nowHere, signedVoice] == [T, R .backed]
-- Not a statement: on the page's table a key is read at the voice's own stamp
-- (L1), so there no "I am here" closes the window.
#guard verdicts .page bKey lane3s [nowHere, signedVoice] == [T, T]

-- theFixedPathIsNotTheSendersChoice (hole 2): the set time is 10 and the fixed
-- path's clock is at 100. A's two challenges are stamped 0 and sent to an
-- unused part; her removal of B and C follows at once.
def removeAtOnce (send : Act → Act) : List Act :=
  [here 800 1 101 { time := 100 }, send (challenge 361 1 101 2), send (challenge 362 1 101 3),
   voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 0]

#guard verdicts old b0 lane3t (removeAtOnce atUnusedPart) == [T, T, T, T, T]
#guard verdicts .machine b0 lane3t (removeAtOnce atUnusedPart) ==
  [T, R .code, R .code, T, R .backed]
#guard verdicts .page b0 lane3t (removeAtOnce atUnusedPart) ==
  [T, R .code, R .code, T, R .backed]
-- on the fixed path the challenges start at 100
#guard verdicts .machine b0 lane3t (removeAtOnce id) == [T, T, T, T, R .backed]

-- Why the place is asked in `Backed` and not in the code's refuser: this act
-- met every hypothesis of `mustTake` before the mend. A refuser that turned it
-- away would have made `mustTake` false.
def strayHere : Act := atUnusedPart (here 714 1 101)
#guard liveWith old.stale strayHere lane3.started lane3.ended &&
  Backed strayHere lane3.started lane3.ended (judgingPoint old lane3 strayHere)
    (signInsFor old b0 lane3 strayHere) old && strayHere.level old lane3.started == 0
#guard !Backed strayHere lane3.started lane3.ended (judgingPoint .machine lane3 strayHere)
  (signInsFor .machine b0 lane3 strayHere) .machine

-- anEndSitsWhereWhatItEndsSits: D ends her right on part 5, from part 77
#guard verdicts old b0 lane3 [g1, endOf 715 (me 4) (.part 77) [301]] == [T, T]
#guard verdicts .machine b0 lane3 [g1, endOf 715 (me 4) (.part 77) [301]] == [T, R .code]
#guard verdicts .machine b0 lane3 [g1, endOf 715 (me 4) (.part 5) [301]] == [T, T]

/-- An act that starts a second row, in column `c` of the same part. -/
def twoRows (c : Nat) : Act :=
  { aRow with starts := aRow.starts ++
      [{ id := 502, kind := .row, holder := .person 1, payload := .body (.row (.value 9)),
         slot := some (1, c), src := some 101 }] }

-- anActAddsOneItemToASlot: two rows into one cell, and into two cells
#guard verdicts old b0 lane3 [twoRows 1] == [T]
#guard verdicts .machine b0 lane3 [twoRows 1] == [R .code]
#guard verdicts .machine b0 lane3 [twoRows 2] == [T]

/-- An owner act that starts two owner states: 800, which keeps T at 2, and 801,
which says `os`. -/
def twoStates (os : OwnerState) (v : List Id) (adds : List Seat := [])
    (first : OwnerState := os3 2) : Act :=
  let a := ownerAct 800 (me 1) 100 first v adds
  { a with starts := a.starts ++
      [{ id := 801, kind := .ownerState, holder := .person 1, payload := .body (.owners os),
         slot := some (0, 0), replaces := some 100 }] }

/-- A and B give it their voices. -/
def passTwo (act : List Id → Act) : List Act :=
  [voice 811 1 101 (act []) (some 100), voice 812 2 102 (act []) (some 100), act [811, 812]]

def stateAfter (t : Table) (h : List Act) : Option OwnerState :=
  (ownerState (run t b0 lane3 h).state.started).map (·.2)

-- tIsAtLeastOneInEveryOwnerState (hole 3): the second state sets T to 0, and D,
-- who owns nothing, closes the lane with no voice
def hZero : List Act := passTwo (twoStates (os3 0)) ++ [close 820 (me 4) (some 801) []]
#guard verdicts old b0 lane3 hZero == [T, T, T, T]
#guard (stateAfter old hZero).map (·.T) == some 0
#guard verdicts .machine b0 lane3 hZero == [T, T, R .code, R .live]
#guard (stateAfter .machine hZero).map (·.T) == some 2

-- everyOwnerStateMeetsLaw18: the second state gives A a weight that reaches T
def osA : OwnerState := ⟨[⟨101, 1, 2⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], 2, none, false⟩
#guard verdicts old b0 lane3 (passTwo (twoStates osA)) == [T, T, T]
#guard (stateAfter old (passTwo (twoStates osA))).map (fun os => os.family.wins [101]) == some true
#guard verdicts .machine b0 lane3 (passTwo (twoStates osA)) == [T, T, R .code]
-- said alone, the same state was refused before the mend too
#guard verdicts old b0 lane3 (passTwo (fun v => ownerAct 800 (me 1) 100 osA v)) == [T, T, R .code]

-- Every owner state is checked on its own account, and not only because a slot
-- takes one: in a state made by hand with a second slot (98, which no first
-- state has), an act puts one owner state in each, and the second sets T to 0
def twoSlots : State :=
  { lane3 with started := lane3.started ++
      [{ id := 98, kind := .ownerState, holder := .system, payload := .body (.owners (os3 2)),
         slot := some (9, 9), place := .fixed }] }
def oneInEach (v : List Id) : Act :=
  { id := 800, sender := me 1, place := .fixed,
    starts := [{ id := 800, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 2)), slot := some (9, 9), replaces := some 98 },
               { id := 801, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 0)), slot := some (0, 0), replaces := some 100 }],
    standsOn := 98 :: v }
def hInEach : List Act :=
  [voice 811 1 101 (oneInEach []) (some 98), voice 812 2 102 (oneInEach []) (some 98),
   oneInEach [811, 812]]
#guard verdicts old b0 twoSlots hInEach == [T, T, T]
#guard verdicts .machine b0 twoSlots hInEach == [T, T, R .code]

-- The same hole let law 16 be passed by: D has no key and joins a lane whose
-- second state turns signatures on
def osD (signatures : Bool) : OwnerState := ⟨threeOwners ++ [⟨104, 4, 1⟩], 2, none, signatures⟩
def hNoKey : List Act := passTwo (fun v => twoStates (osD true) v [⟨104, 4, 1⟩] (osD false))
#guard verdicts old b0 lane3 hNoKey == [T, T, T]
#guard verdicts .machine b0 lane3 hNoKey == [T, T, R .code]

-- everyOwnerActHasItsOwnState: an owner state in an empty slot names nothing
def freshSlot (v : List Id) : Act :=
  { id := 830, sender := me 1, place := .fixed,
    starts := [{ id := 830, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os3 3)), slot := some (9, 9) }],
    standsOn := 100 :: v }
#guard verdicts old b0 lane3 (passTwo freshSlot) == [T, T, T]
#guard verdicts .machine b0 lane3 (passTwo freshSlot) == [T, T, R .backed]
#guard oneOwnerSlot lane3 && oneOwnerSlot aBase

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
#guard verdicts .machine b0 lane3t (timedRemoval 0 10) == [T, T, T, T]
#guard verdicts .machine b0 lane3t (timedRemoval 0 1) == [T, T, T, R .backed]

-- aStampBehindCapturesALane: the true time is 100 throughout. The challenges
-- are stamped 0 on a quiet path. Stamped with the true time, or on a path that
-- an "I am here" has moved to 100, they start at 100 and the removal is refused.
#guard verdicts .machine b0 lane3t (timedRemoval 0 100) == [T, T, T, T]
#guard verdicts .machine b0 lane3t (timedRemoval 100 100) == [T, T, T, R .backed]
#guard verdicts .machine b0 lane3t (here 800 1 101 { time := 100 } :: timedRemoval 0 100) ==
  [T, T, T, T, R .backed]

-- silenceTakesTheSetTime: with true stamps the removal waits the set time
#guard verdicts .machine b0 lane3t (timedRemoval 100 109) == [T, T, T, R .backed]
#guard verdicts .machine b0 lane3t (timedRemoval 100 110) == [T, T, T, T]

end Machine.Pairs
