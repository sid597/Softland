import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## D. Owners -/

-- aWellMadeStateStaysWellMade: the first states are well made, and stay so
#guard lane3.wellMade && lane3t.wellMade && lane3s.wellMade && aBase3.wellMade &&
  ({} : State).wellMade
#guard (stateOf [g1, g2, g3, g4, endG, regive]).wellMade && (stateOf h27).wellMade
#guard (runBase .v3 aBase3 (passBase endWay)).1.state.wellMade
#guard (run .v3 b0 {} [make 10 (me 4) 4, row 20 (me 4) 5 11 1]).state.wellMade
-- an owner act that leaves C out and does not end her ownership, and a lend
-- that does not hang, are refused, so the state stays well made
#guard (stateOf (passTwo (fun v => ownerAct 800 (me 1) 100 os2 v))).wellMade
#guard (stateOf [g1, { g2 with starts := g2.starts.map (fun st =>
  { st with hangs := false }) }]).wellMade
-- a state with two slots of owner states is not; nor one that ends what it
-- never started; and the core as it was before the mend left the first kind
#guard !twoSlots.wellMade && !({ lane3 with ended := [7] } : State).wellMade
#guard !(run old b0 lane3 (passTwo freshSlot)).state.wellMade

-- onlyAPersonIsAnOwner: D has signed in and is added; person 5 has not; an
-- agent is no owner; and where the new state has signatures on, D, who has no
-- key, is not added
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 4 false)) == [T, T, T]
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 5 false)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  { addOwner 4 false v with starts := (addOwner 4 false v).starts.map (fun st =>
      if st.kind == .ownership then { st with holder := .agent 9 } else st) })) ==
  [T, T, R .backed]
#guard verdicts .v3 b0 lane3 (passTwo (addOwner 4 true)) == [T, T, R .code]
#guard verdicts .v3 [{ pol0 with keys := pol0.keys ++ [(4, 14)] }] lane3
  (passTwo (addOwner 4 true)) == [T, T, T]

/-- The owner act that turns signatures on and keeps the four owners. -/
def optIn (v : List Id) : Act := ownerAct 910 (me 1) 900 (osPlus 4 true) v

-- Not a statement: law 16 and a lane that opts in. D has no key and is an
-- owner of a lane without signatures. The lane then turns signatures on and
-- keeps her: taken. She can send no voice and no "I am here" there. The law's
-- sentence can be read to ask a key of every owner the lane keeps.
#guard verdicts .v3 b0 lane3
  (passTwo (addOwner 4 false) ++
    [voice 911 1 101 (optIn []) (some 900), voice 912 2 102 (optIn []) (some 900),
     optIn [911, 912], here 913 4 104]) == [T, T, T, T, T, T, R .backed]

-- everyWeightIsAtLeastOne: an owner state with a weight of 0 is refused
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  ownerAct 800 (me 1) 100 { seats := [⟨101, 1, 0⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := none, signatures := false } v)) ==
  [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  ownerAct 800 (me 1) 100 { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := 3, timer := none, signatures := false } v)) ==
  [T, T, T]

-- theOwnerStateSaysWhoOwns: an owner act whose state leaves C out and does
-- not end her ownership is refused; one that ends it is taken, and the state
-- then says who owns
#guard verdicts .v3 b0 lane3 (passTwo (fun v => ownerAct 800 (me 1) 100 os2 v)) ==
  [T, T, R .backed]
#guard (lineOf h27).verdicts.getLast? == some T && (stateOf h27).ownersAsSaid
#guard !({ lane3 with ended := [103] } : State).ownersAsSaid

-- onlyAnOwnerActChangesTheOwnerState: a challenge, an "I am here" and a give
-- leave it; an owner act replaces it
#guard ownerState (stateOf [challenge 361 1 101 2, here 365 2 102, g1]).started ==
  ownerState lane3.started
#guard ownerState (stateOf [v201, v202, raiseT 110 [201, 202]]).started !=
  ownerState lane3.started

-- anActThatTakesTPassesInOneWay: which acts take T
#guard takesT lane3 (cl []) && takesT lane3 (raiseT 110 []) && !takesT lane3 aRow &&
  !takesT lane3 (here 2 1 101) && !takesT {} (make 10 (me 4) 4)
#guard takesT (stateOf [g1, up]) (erase []) && !takesT (stateOf [g1, up])
  (endOf 402 (me 4) (.part 5) [401])
#guard takesT aBase3 (endWay []) && takesT aBase3 (handTo 660 (.person 4) .globalRule []) &&
  takesT aBase3 (revokeB []) && !takesT aBase3 dropKey
-- a close on two voices is taken; on one voice, on voices for another act, on
-- a voice that was taken back, and on a voice given under an owner state that
-- has been replaced, it is refused
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100),
  voice 352 2 102 (cl []) (some 100), cl [351, 352]] == [T, T, T]
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), cl [351]] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [v201, v202, cl [201, 202]] == [T, T, R .live]  -- run 4, last round: law 59, a voice it does not count is answered as not there; was R .backed
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100),
  voice 352 2 102 (cl []) (some 100), takeBack, cl [351, 352]] == [T, T, T, R .live]
#guard verdicts .v3 b0 lane3 (hSurvives true) == [T, T, T, T, T, R .backed]
-- the other acts that take T: another's bytes, a piece of the policy, a hand
#guard verdicts .v3 b0 lane3 (hErase true) == [T, T, T, T, T, T, T, T]
#guard verdicts .v3 b0 lane3 [g1, up, erase [101]] == [T, T, R .backed]
#guard base3 [handTo 660 (.person 4) .globalRule [101]] == [R .backed]
#guard base3 (passBase (handTo 660 (.person 4) .globalRule)) == [T, T, T]

-- aVoiceIsItsOwnersOwnAct: A's voice is taken. A voice that A sends in B's
-- name, a voice of A's from B's ownership, an agent's voice on a borrow from
-- A, and a voice under an owner state that is not the current one are refused
#guard verdicts .v3 b0 lane3 [voice 354 1 101 (cl []) (some 100)] == [T]
#guard verdicts .v3 b0 lane3
  [{ voice 354 1 101 (cl []) (some 100) with
     starts := (voice 354 2 101 (cl []) (some 100)).starts }] == [R .backed]
#guard verdicts .v3 b0 lane3 [voice 354 1 102 (cl []) (some 100)] == [R .live]  -- edition 3: law 59, was R .backed
#guard verdicts .v3 b0 lane3
  [{ voice 354 1 101 (cl []) (some 100) with
     starts := (voice 354 1 102 (cl []) (some 100)).starts }] == [R .backed]
#guard verdicts .v3 b0 lane3
  [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, lentVoice] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [voice 354 1 101 (cl []) (some 612)] == [R .backed]

-- onlyItsOwnerTakesAVoiceBack: A takes her voice back; B does not take it for
-- her
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), takeBack] == [T, T]
#guard verdicts .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100), endOf 353 (me 2) .fixed [351] [102]] == [T, R .backed]

/-- An owner act that gives A a weight of 3 and sets T to `t`. -/
def heavyA (t : Nat) (v : List Id) : Act :=
  ownerAct 800 (me 1) 100 { seats := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := t, timer := none, signatures := false } v

-- anOwnerActIsJudgedByTheStateItLeaves: with T at 4 no change passes without
-- A, and the act is taken: the code holds no rule on it. With T at 3 A reaches
-- it alone, and with T at 6 nobody reaches it: refused in the code's name. In
-- a closed lane it is refused by close.
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 4)) == [T, T, T]
#guard (Family.weighted [(101, 3), (102, 1), (103, 1)] 4).blockers.wins [101]
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 3)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3 (passTwo (heavyA 6)) == [T, T, R .code]
#guard verdicts .v3 b0 lane3t (hBefore offTimer ++ [offTimer [811, 812]]) ==
  [T, T, T, T, T, R .close]
-- laws 17 and 18, as the statement says them: the state with T at 4 meets
-- them, and those with T at 3 and at 6 do not
#guard [4, 3, 6].map (fun t =>
  ({ seats := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := t, timer := none, signatures := false } : OwnerState).meetsLaws17And18) ==
  [true, false, false]
-- its hypotheses hold of that act: it is live and backed where it is sent
#guard liveWith Table.v3.staleInLive (heavyA 4 [811, 812])
    (stateOf ((passTwo (heavyA 4)).take 2)).started
    (stateOf ((passTwo (heavyA 4)).take 2)).ended &&
  Backed (heavyA 4 [811, 812]) (stateOf ((passTwo (heavyA 4)).take 2)).started (stateOf ((passTwo (heavyA 4)).take 2)).sent
    (stateOf ((passTwo (heavyA 4)).take 2)).ended {} pol0.toSignIns .v3

-- aLimitAppliesOnlyToWritesAndGives: with a limit of 0 on part 5 a rule, a
-- setting of the limit and an "I am here" are taken; a row and a give are not
#guard verdicts .v3 b0 lane3
  [control 340 (me 1) 101 5 .limit (.num 0), ruleAt5, here 2 1 101, aRow, g1] ==
  [T, T, T, R .limit, R .limit]
-- (fourth pass, the break mended, law 19): with the base's cap at 0, a voice
-- that names a give is taken: it is on the fixed path. So is a voice for a close.
#guard verdicts .v3 [{ pol0 with cap := some 0 }] lane3
  [voice 811 1 101 g1 (some 100), voice 812 1 101 (cl []) (some 100)] == [T, T]

-- onlyTheMakingOfALaneIsJudgedByThePolicy: the base's owners narrowed who may
-- make a lane to person 3. D makes none. An owner act of a lane that is made
-- is not judged by that.
#guard verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy]
#guard verdicts .v3 bNarrow lane3 [v201, v202, raiseT 110 [201, 202]] == [T, T, T]

-- whatOnlyTakesAwayIsAtLevelZero: the ending of a permission, the erasing of
-- bytes, the taking back of a voice, the revoking of a key, the erasing of a
-- vault entry, the ending of a hand; an "I am here", a challenge, a voice for
-- an erase
#guard [endOf 382 (me 4) (.part 5) [301], endOf 402 (me 4) (.part 5) [401],
    here 2 1 101, challenge 361 1 101 2, voice 421 1 101 (erase []) (some 100)].all
  (fun a => levelAt .v3 (stateOf [g1, up]) {} a == 0)
#guard levelAt .v3 (stateOf [voice 351 1 101 (cl []) (some 100)]) {} takeBack == 0
#guard [dropKey, endOf 654 (me 4) (.person 4) [97]].all (fun a => levelAt .v3 aBase3 {} a == 0)
#guard levelAt .v3 (runBase .v3 aBase3 (passBase (handTo 660 (.person 4) .globalRule))).1.state {}
  (endOf 662 (me 4) .policy [660]) == 0
-- the close, an owner act, a voice for a close and the end of a sign-in way
-- are not
#guard [cl [], raiseT 110 [], voice 351 1 101 (cl []) (some 100)].all
  (fun a => levelAt .v3 lane3 {} a == 1)
#guard levelAt .v3 aBase3 {} (endWay []) == 1

/-- An act that would start an "open" in the base, signed by A. -/
def startOpen (v : List Id) : Act :=
  { id := own (me 1) 670, sender := me 1 7 (some 11), place := .fixed,
    starts := [{ id := 670, kind := .lane, holder := .person 1, payload := .body .none }],
    standsOn := v }

-- theBaseNeverCloses: not even by T does the base get an "open", so there is
-- nothing to close; a lane that is not made yet gets one
#guard base3 (passBase startOpen) == [T, T, R .backed]
#guard isBase (runBase .v3 aBase3 (passBase startOpen)).1.state.started
#guard base3 [close 671 (me 1 7 (some 11)) (some 100)] == [R .live]
#guard !isBase (run .v3 b0 {} [make 10 (me 4) 4]).state.started

-- aClosedLaneStaysClosed: after the close, and after everything a closed lane
-- still takes
#guard openOf (stateOf (hClosed.take 5)) == .open && openOf (stateOf hClosed) == .closed
#guard openOf (run .v3 b0 lane3t (hShut ++ hStill)).state == .closed
#guard openOf (stateOf (hClosed ++ [endOf 382 (me 4) (.part 5) [301]])) == .closed

-- whatAClosedLaneTakes: no row, no give, no limit; an "I am here", a
-- challenge, and the end of a permission
#guard verdicts .v3 b0 lane3t
  (hShut ++ [rowIn 380 (me 4) 5 301 2, g4, control 340 (me 1) 101 5 .limit (.num 9),
             here 2 1 101, challenge 361 1 101 2, endOf 382 (me 4) (.part 5) [301]]) ==
  [T, T, T, T, T, R .close, R .close, R .close, T, T, T]
-- an owner act by T is refused; a removal by silence is taken
#guard verdicts .v3 b0 lane3t (hBefore removeCByT ++ [removeCByT [811, 812]]) ==
  [T, T, T, T, T, R .close]
#guard (verdicts .v3 b0 lane3t (hShut ++ hStill)).getLast? == some T

/-- A gives D see on part 5, A writes a row there, and A and B close the
lane. -/
def hRead : List Act :=
  [g1, aRow, voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100),
   cl [351, 352]]

-- aClosedLaneStaysReadable: D reads the same row before the close and after
#guard (lineOf hRead).verdicts.getLast? == some T
#guard (((lineOf (hRead.take 4)).seenBy 4).rows.map (·.id)) == [500]
#guard ((lineOf hRead).seenBy 4).rows == ((lineOf (hRead.take 4)).seenBy 4).rows

/-- The state in which A has challenged B and C at time 0 and given her voice
to their removal. -/
def sSilent : State := (run .v3 b0 lane3t (hCapture 10 |>.take 3)).state

-- aRemovalBySilenceIsTaken: at time 10 the removal rests on silence, is live
-- and backed, and is taken; in a closed lane too. At time 9 their time has not
-- run out, and it is refused.
#guard silentIn sSilent { time := 10 } (removeBC [363] 10) &&
  (ownerState sSilent.started).any (fun x => x.2.meetsLaws17And18)
#guard liveWith Table.v3.staleInLive (removeBC [363] 10) sSilent.started sSilent.ended &&
  Backed (removeBC [363] 10) sSilent.started sSilent.sent sSilent.ended { time := 10 } pol0.toSignIns .v3
#guard judge .v3 b0 sSilent (removeBC [363] 10) == T
#guard verdicts .v3 b0 lane3t (hShut ++ hStill.drop 3) == [T, T, T, T, T, T, T, T, T]
#guard !silentIn sSilent { time := 9 } (removeBC [363] 9)
#guard judge .v3 b0 sSilent (removeBC [363] 9) == R .backed
-- what a removal by silence is, as the statements say it and as the core
-- checks it, agree on these acts
#guard [(9, removeBC [363] 9), (10, removeBC [363] 10), (10, cl [363]), (10, removeC [363])].all
  (fun x => silentIn sSilent { time := x.1 } x.2 ==
    restsOnSilence .v3 x.2 sSilent.started sSilent.sent { time := x.1 })

/-- A's removal of B and C, with another new state than law 21's. -/
def removeInto (os : OwnerState) (ends : List Id := [102, 103]) (v : List Id := [363]) : Act :=
  ownerAct 370 (me 1) 100 os v [] ends { time := 10 }

/-- The same history, with A's voice given to `act`. -/
def hSilentFor (act : Act) : List Act :=
  [challenge 361 1 101 2, challenge 362 1 101 3, voice 363 1 101 act (some 100), act]

-- aRemovalWithoutTheVoicesRestsOnSilence: a removal that also turns the timer
-- off, one that also raises A's weight, one that keeps T at 2, and one that
-- removes B alone while C's time has run out too, are refused
#guard verdicts .v3 b0 lane3t (hSilentFor (removeBC [363] 10)) == [T, T, T, T]
-- one that comes before their time has run out is refused
#guard verdicts .v3 b0 lane3t (hCapture 9) == [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto { seats := [⟨101, 1, 1⟩], T := 1, timer := none, signatures := false })) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto { seats := [⟨101, 1, 2⟩], T := 1, timer := some 10, signatures := false })) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto { seats := [⟨101, 1, 1⟩], T := 2, timer := some 10, signatures := false })) ==
  [T, T, T, R .backed]
#guard verdicts .v3 b0 lane3t
  (hSilentFor (removeInto { seats := [⟨101, 1, 1⟩, ⟨103, 3, 1⟩], T := 2, timer := some 10, signatures := false } [102])) ==
  [T, T, T, R .backed]

-- onlyAnOwnerChallengesAnother: A challenges B. D, who owns nothing,
-- challenges nobody; A does not challenge herself, nor D, who is no owner.
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 2] == [T]
#guard verdicts .v3 b0 lane3 [g1, challenge 361 4 301 2] == [T, R .backed]
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 1] == [R .backed]
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 4] == [R .backed]

-- aSecondChallengeChangesNothing: A challenges B at time 0. C's challenge of
-- B at time 5 changes nothing: B's time runs out at 10, as before.
#guard [9, 10, 14, 15].map (bIsOut [challenge 361 1 101 2]) == [false, true, true, true]
#guard [9, 10, 14, 15].map
  (bIsOut [challenge 361 1 101 2, challenge 369 3 103 2 { time := 5 }]) ==
  [false, true, true, true]
#guard openChallenges .v3 2 (run .v3 b0 lane3t [challenge 361 1 101 2]).state.started != []
-- with no challenge open, C's is the first, and her time runs from it
#guard [9, 10, 14, 15].map (bIsOut [challenge 369 3 103 2 { time := 5 }]) ==
  [false, false, false, true]

-- herAnswerStopsHerClock: B's "I am here", and B's voice, stop it. Where
-- signatures are on, her "I am here" with no signature is refused, and does
-- not.
#guard bIsOut [challenge 361 1 101 2, here 365 2 102] 100 == false
#guard bIsOut [challenge 361 1 101 2, voice 367 2 102 (cl []) (some 100)] 100 == false
#guard verdicts .v3 b0 lane3s [challenge 361 1 101 2 {} (some 11), here 365 2 102] ==
  [T, R .backed]
#guard timedOut .v3
  (run .v3 b0 lane3s [challenge 361 1 101 2 {} (some 11), here 365 2 102]).state.started (run .v3 b0 lane3s [challenge 361 1 101 2 {} (some 11), here 365 2 102]).state.sent
  (some 10) { time := 100 } 2

-- anIAmHereIsTakenWhileSheOwns: in a closed lane whose part has a limit of 0
-- and a rule; with the timer on or off; signed where signatures are on
#guard (verdicts .v3 b0 lane3 (hClosed ++ [here 2 2 102])).getLast? == some T
#guard verdicts .v3 b0 lane3t [here 2 2 102] == [T] && verdicts .v3 b0 lane3 [here 2 2 102] == [T]
#guard verdicts .v3 b0 lane3s [here 2 2 102 {} 7 (some 12)] == [T]
-- not without a signature there, not through a way that is not live, not once
-- her ownership is ended, and not for someone who owns nothing
#guard verdicts .v3 b0 lane3s [here 2 2 102] == [R .backed]
#guard verdicts .v3 b0 lane3 [here 2 2 102 {} 9] == [R .backed]
#guard (verdicts .v3 b0 lane3 (h27 ++ [here 2 3 103])).getLast? == some (R .live)
#guard verdicts .v3 b0 lane3 [g1, here 2 4 301] == [T, R .backed]

/-- An owner act that only sets the timer to `n`. -/
def setTimer (n : Nat) (v : List Id) : Act :=
  ownerAct 372 (me 1) 100 { seats := threeOwners, T := 2, timer := some n, signatures := false } v

-- noSetOfOwnersGainsByAShorterTimer: A alone does not shorten the timer; A and
-- B do. Nor does A shorten it inside a removal by silence.
#guard verdicts .v3 b0 lane3t [voice 811 1 101 (setTimer 1 []) (some 100), setTimer 1 [811]] ==
  [T, R .backed]
#guard verdicts .v3 b0 lane3t (passTwo (setTimer 1)) == [T, T, T]
#guard verdicts .v3 b0 lane3t (hSilentFor (removeInto { seats := [⟨101, 1, 1⟩], T := 1, timer := some 1, signatures := false })) ==
  [T, T, T, R .backed]

/-- A lends write on part 5 to `:system`. -/
def lendSys : Act := lend 320 (me 1) 101 .system ⟨5, false, true, false⟩

/-- A row sent under `:system`, standing on that lend. -/
def sysRow : Act :=
  { id := .picked .system 0 1, sender := { who := .system }, place := .part 5,
    starts := [{ id := 500, kind := .row, holder := .system, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some 320 }],
    standsOn := [320] }

-- systemOwnsNothingAndWritesNoFact: nobody gives `:system` a right, and no
-- owner act makes it an owner
#guard verdicts .v3 b0 lane3 [give 320 (me 1) 101 .system ⟨5, false, true, false⟩] == [R .backed]
#guard verdicts .v3 b0 lane3 (passTwo (fun v =>
  { addOwner 4 false v with starts := (addOwner 4 false v).starts.map (fun st =>
      if st.kind == .ownership then { st with holder := .system } else st) })) ==
  [T, T, R .backed]
-- (fourth pass, the break mended, law 23): a lend to `:system` is refused,
-- and so is the row on it
#guard verdicts .v3 b0 lane3 [lendSys, sysRow] == [R .backed, R .live]
#guard (find (stateOf [lendSys]).started 320).map (·.holder) == none

-- whoMayMakeALaneIsThePolicys: a person who has signed in makes a lane; where
-- the base's owners narrowed it, only one who holds the right
#guard verdicts .v3 b0 {} [make 10 (me 4) 4] == [T]
#guard verdicts .v3 bNarrow {} [make 10 (me 3) 3] == [T]
#guard verdicts .v3 bNarrow {} [make 10 (me 4) 4] == [R .policy]
#guard verdicts .v3 b0 {} [make 10 (me 5) 5] == [R .code]

/-- The act that makes a lane with its timer set. -/
def makeTimed (id : Id) (s : Sender) (owner : Nat) (timer : Option Nat) : Act :=
  { id := own s id, sender := s, place := .fixed,
    starts := [{ id := id, kind := .lane, holder := .person owner, payload := .body .none },
               { id := Id.ofNat ((match id.act with | .picked _ _ v => v | _ => 0) + 1),
                 kind := .ownership, holder := .person owner,
                 payload := .body .none },
               { id := Id.ofNat ((match id.act with | .picked _ _ v => v | _ => 0) + 2),
                 kind := .ownerState, holder := .person owner,
                 payload := .body (.owners { seats := [⟨Id.ofNat ((match id.act with | .picked _ _ v => v | _ => 0) + 1), owner, 1⟩], T := 1, timer := timer, signatures := false }),
                 slot := some (0, 0) }] }

-- aPersonWhoHasSignedInMakesALane: with the timer off or on; not through a
-- way that is not live
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4) 4 none] == [T]
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4) 4 (some 5)] == [T]
#guard verdicts .v3 b0 {} [makeTimed 10 (me 4 9) 4 none] == [R .backed]
#guard (ownerState (run .v3 b0 {} [makeTimed 10 (me 4) 4 (some 5)]).state.started).map
  (fun x => x.2.timer) == some (some 5)

-- aLaneIsMadeOnce: the second making act is refused, and the lane is open
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, make 20 (me 3) 3] == [T, R .backed]
-- nor does a second making act take the lane over by ending the first owner's
-- ownership
#guard verdicts .v3 b0 {} [make 10 (me 4) 4, { make 20 (me 3) 3 with ends := [11] }] ==
  [T, R .backed]
#guard openOf (run .v3 b0 {} [make 10 (me 4) 4]).state == .open
#guard unmade ({} : State).started && !unmade (run .v3 b0 {} [make 10 (me 4) 4]).state.started

/-! ### Run 3, stage 2: the pairs of the mended and new statements -/

-- theOwnerStateIsWhatTheActSays: the state after the owner act is the one it said
#guard (ownerState (stateOf (passTwo (heavyA 4))).started).map (·.2) ==
  some { seats := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := 4, timer := none, signatures := false }

-- onlyAnOwnerActChangesTheOwnerState: the owner act that changes it takes T and
-- stands on the state it replaces; a challenge and an "I am here" leave it
#guard takesT lane3 (raiseT 110 []) && (raiseT 110 [201, 202]).standsOn.contains 100
#guard verdicts .v3 b0 lane3 [challenge 361 1 101 2, here 365 2 102] == [T, T] &&
  ownerState (stateOf [challenge 361 1 101 2, here 365 2 102]).started == ownerState lane3.started

-- aVoiceIsUsedUpByTheActItLetsThrough: the owner act is taken; the same content
-- sent again by B under another id, on the same voices, is not. Nor a second close.
#guard (verdicts .v3 b0 lane3 (passTwo (heavyA 4))).getLast? == some T
#guard (verdicts .v3 b0 lane3 (passTwo (heavyA 4) ++
  [{ heavyA 4 [811, 812] with id := own (me 2) 801, sender := me 2 }])).getLast? != some T
#guard (verdicts .v3 b0 lane3 (hRead ++
  [{ cl [351, 352] with id := own (me 2) 359, sender := me 2 }])).getLast? != some T

-- aVoiceIsItsOwnersOwnAct: a voice under a replaced owner state is kept (law 53:
-- a dead voice is kept, not refused); a voice under an id that is no owner state
-- is refused (above)
#guard (verdicts .v3 b0 lane3 [v201, v202, raiseT 110 [201, 202],
  voice 354 1 101 (cl []) (some 100)]).getLast? == some T

-- herVoiceIsTakenBack: A takes her voice back in a closed lane with a limit of 0
-- and a rule
#guard (verdicts .v3 b0 lane3 ([voice 360 1 101 (erase []) (some 100)] ++ hClosed ++
  [endOf 364 (me 1) .fixed [360]])).getLast? == some T

-- anOwnerMayChallengeAnother: in a closed lane with a limit of 0 and a rule
#guard (verdicts .v3 b0 lane3 (hClosed ++ [challenge 361 1 101 2])).getLast? == some T

-- herAnswerStopsHerClock: B's own challenge stops her clock; her row on a part
-- is taken and does not
#guard bIsOut [challenge 361 1 101 2, challenge 366 2 102 1] 100 == false
#guard verdicts .v3 b0 lane3t [challenge 361 1 101 2, row 380 (me 2) 5 102 1] == [T, T] &&
  bIsOut [challenge 361 1 101 2, row 380 (me 2) 5 102 1] 100 == true

-- whatAClosedLaneTakes: in a closed lane the owners switch the timer on by T
-- (law 20, Q15); a voice for adding an owner is refused by close
#guard (verdicts .v3 b0 lane3 (hClosed ++ passTwo (setTimer 5))).drop 6 == [T, T, T]
#guard (verdicts .v3 b0 lane3 (hClosed ++
  [voice 811 1 101 (addOwner 4 false []) (some 100)])).getLast? == some (R .close)

-- onlyTheMakingOfALaneIsJudgedByThePolicy: a cap of 0 and a global rule that
-- refuses every row move no verdict on the fixed path
#guard verdicts .v3 [{ pol0 with cap := some 0, globalRules := [.rowsAtMost 0] }] lane3
    [voice 811 1 101 g1 (some 100), here 2 1 101, voice 812 2 102 (cl []) (some 100)] ==
  verdicts .v3 b0 lane3
    [voice 811 1 101 g1 (some 100), here 2 1 101, voice 812 2 102 (cl []) (some 100)]

-- systemOwnsNothingAndWritesNoFact: no hand of the policy for `:system`
#guard (base3 (passBase (handTo 660 .system .globalRule))).getLast? != some T

-- whoMayMakeALaneIsThePolicys: the making act starts one owner state of one seat
#guard (statesOf (make 10 (me 4) 4)).map (·.seats.length) == [1]

/-- A making act with the owner state `os`, whose one seat is ownership 11. -/
def makeWith (s : Sender) (os : OwnerState) : Act :=
  { id := own s 10, sender := s, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := s.who, payload := .body .none },
               { id := 11, kind := .ownership, holder := s.who, payload := .body .none },
               { id := 12, kind := .ownerState, holder := s.who,
                 payload := .body (.owners os), slot := some (0, 0) }] }

/-- A first owner state with a weight of 2, T of 2, the timer on, signatures
on, and voices that can be lent. -/
def osM : OwnerState :=
  { seats := [⟨11, 4, 2⟩], T := 2, timer := some 3, signatures := true, voiceLent := true }

-- aPersonWhoHasSignedInMakesALane: with other settings, signed with her key;
-- unsigned it is refused
#guard verdicts .v3 [{ pol0 with keys := pol0.keys ++ [(4, 14)] }] {}
  [makeWith (me 4 7 (some 14)) osM] == [T]
#guard verdicts .v3 [{ pol0 with keys := pol0.keys ++ [(4, 14)] }] {}
  [makeWith (me 4) osM] != [T]

-- anOwnerActIsJudgedByTheStateItLeaves: parts of its hypotheses hold of
-- `heavyA 4`: it states the whole change, and its voices win
#guard seatsAccount (heavyA 4 [811, 812]) (stateOf ((passTwo (heavyA 4)).take 2)).started
    (stateOf ((passTwo (heavyA 4)).take 2)).ended
    { seats := [⟨101, 1, 3⟩, ⟨102, 2, 1⟩, ⟨103, 3, 1⟩], T := 4, timer := none, signatures := false } &&
  (ownerState lane3.started).any (fun x => x.2.family.wins
    (votersOf (heavyA 4 [811, 812]) (stateOf ((passTwo (heavyA 4)).take 2)).started))

-- aVoiceIsItsOwnersOwnAct, of a reached state: lane3 is well begun with one
-- "open", so a run from it is reached; A's voice there is taken, held by A,
-- hanging on her ownership 101, under the owner state 100
#guard lane3.wellBegun && (lane3.started.filter (fun it => it.kind == .lane)).length ≤ 1
#guard verdicts .v3 b0 lane3 [g1, voice 354 1 101 (cl []) (some 100)] == [T, T] &&
  (find (stateOf [g1, voice 354 1 101 (cl []) (some 100)]).started 354).any (fun it =>
    it.holder == .person 1 && it.src == some 101 && it.hangs &&
    it.payload == .names (contentOf (cl [])) (some 100))

-- After neon (stage 2). anOwnerActAsSaid asks one owner-state start: an owner
-- act with a second, empty one is refused, and is outside the statement
def twoStateStarts (v : List Id) : Act :=
  { heavyA 4 v with starts := (heavyA 4 v).starts ++
    [{ id := 801, kind := .ownerState, holder := .person 1, payload := .body .none,
       slot := some (0, 1) }] }
#guard (verdicts .v3 b0 lane3 (passTwo twoStateStarts)).getLast? != some T
#guard ((heavyA 4 []).starts.filter (fun st => st.kind == .ownerState)).length == 1

/-- The timer-on act with a voice of its own beside it. -/
def timerOnWithVoice (v : List Id) : Act :=
  { setTimer 5 v with starts := (setTimer 5 v).starts ++
    [{ id := 830, kind := .voice, holder := .person 1,
       payload := .names (contentOf (cl [])) (some 100), src := some 101, hangs := true }] }
-- whatAClosedLaneTakes: an act that switches the timer on and also starts a
-- voice of its own is not taken in a closed lane
#guard (verdicts .v3 b0 lane3 (hClosed ++ passTwo timerOnWithVoice)).getLast? != some T
-- herAnswerStopsHerClock, of a reached state: lane3t is well begun with one "open"
#guard lane3t.wellBegun && (lane3t.started.filter (fun it => it.kind == .lane)).length ≤ 1

end Machine.LawsPairs
