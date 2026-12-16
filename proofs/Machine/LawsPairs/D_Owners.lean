import Machine.LawsDefs
import Machine.Laws.D_Owners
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
-- edition 4 (D4), law 20: a voice is at level 0, whatever it is for
#guard levelAt Table.v3 lane3 {} (voice 351 1 101 (cl []) (some 100)) == 0 &&
  [cl [], raiseT 110 []].all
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
  -- edition 4 (D4), law 20: "A closed lane takes any voice"
  [voice 811 1 101 (addOwner 4 false []) (some 100)])).getLast? == some T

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

/-! ## Run 4: D's statements at reached lines (`Table.v5`, and `Table.v3`)

Every history runs at lane 5 beside a deploy that is `Deploy.ok`, by
`Whole.run`, so every line here is a reached line (`ok t h` is the Bool half
of `ReachedWhole`). Ids are written as the gate makes them under `Table.v5`
(`⟨act id, index⟩`), so one history serves both tables. The pairs above stay
for the older guards (`Table.v3`, hand-made `lane3`); the removal by silence
and the policy on the making of a lane keep their pairs there only. -/

namespace Machine.LawsPairs.D4

open Machine

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def dD : Deploy :=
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
/-- Person 1's ownership, the lane's "open", its first owner state. -/
def S : Id := mid (pers 1) 10 1
def LANE : Id := mid (pers 1) 10 0
def X0 : Id := mid (pers 1) 10 2

/-- A voice of `p` standing on `seat` for `target` under the state `x`. -/
def vc (p v : Nat) (seat : Id) (target : Act) (x : Id) : Act :=
  { id := aid (pers p) v, sender := pers p, place := .fixed,
    starts := [{ id := mid (pers p) v, kind := .voice, holder := .person p,
                 payload := .names (contentOf target) (some x), src := some seat, hangs := true }],
    standsOn := [seat] }
/-- Two owners, 1 and `q`, weight 1 each, T 2 (law 17: no one weight reaches T). -/
def os2 (q : Nat) : OwnerState := { seats := [⟨S, 1, 1⟩, ⟨mid (pers 1) 20 0, q, 1⟩], T := 2 }
/-- Owner 1's owner act that seats person `q`. -/
def addO (q : Nat) (voices : List Id) : Act :=
  let i := aid (pers 1) 20
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person q, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners (os2 q)), slot := some (0, 0), replaces := some X0 }],
    standsOn := X0 :: voices }
def S4 : Id := mid (pers 1) 20 0
def X1 : Id := mid (pers 1) 20 1
def V1 : Id := mid (pers 1) 19
/-- Lane 5 made by person 1, who seats person 4 on her voice. -/
def hO : List Act := [mk (pers 1) 10 1, vc 1 19 S (addO 4 []) X0, addO 4 [V1]]

/-- The owners set the silence timer (law 21), by T. -/
def setTimer (voices : List Id) : Act :=
  let i := aid (pers 1) 60
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { os2 4 with timer := some 5 }), slot := some (0, 0),
                 replaces := some X1 }],
    standsOn := X1 :: voices }
def chal (p v : Nat) (seat : Id) (q : Nat) : Act :=
  { id := aid (pers p) v, sender := pers p, place := .fixed,
    starts := [{ id := mid (pers p) v, kind := .challenge, holder := .person p,
                 payload := .body (.person q) }], standsOn := [seat] }
def here (p v : Nat) (seat : Id) : Act :=
  { id := aid (pers p) v, sender := pers p, place := .fixed,
    starts := [{ id := mid (pers p) v, kind := .here, holder := .person p, payload := .body .none }],
    standsOn := [seat] }
def endOf (s : Sender) (v : Nat) (pl : Place) (ends standsOn : List Id) : Act :=
  { id := aid s v, sender := s, place := pl, ends := ends, standsOn := standsOn }
/-- A close: it ends the lane's "open", by T (laws 17, 20). -/
def cl (v : Nat) (x : Id) (voices : List Id) : Act :=
  { id := aid (pers 1) v, sender := pers 1, place := .fixed, ends := [LANE], standsOn := x :: voices }
def row (s : Sender) (v : Nat) (src : Id) : Act :=
  { id := aid s v, sender := s, place := .part 5,
    starts := [{ id := mid s v, kind := .row, holder := s.who, payload := .body (.row (.value 1)),
                 slot := some (1, 1), src := some src }], standsOn := [src] }
def control (v : Nat) (k : Kind) (b : Body) : Act :=
  { id := aid (pers 1) v, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) v, kind := k, holder := .person 1, payload := .body b,
                 slot := some (0, 0) }], standsOn := [S] }
def giveTo (v : Nat) (to : Party) : Act :=
  { id := aid (pers 1) v, sender := pers 1, place := .part 5,
    starts := [{ id := mid (pers 1) v, kind := .given, holder := to,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S }],
    standsOn := [S] }

def wOf (t : Table) (h : List Act) : Whole := Whole.run t (Whole.begin dD [5]) (h.map (.lane 5))
def ok (t : Table) (h : List Act) : Bool :=
  dD.ok && Whole.pointsExist t (Whole.begin dD [5]) (h.map (.lane 5))
def lineOf (t : Table) (h : List Act) : Line := ((wOf t h).lanes.line 5).getD ⟨{}, []⟩
def vs (t : Table) (h : List Act) : List Verdict := (lineOf t h).verdicts
def tables : List Table := [Table.v3, Table.v5]
abbrev T := Verdict.taken
abbrev R := Verdict.refused

/-- The close, with both owners' voices. -/
def hClose : List Act :=
  hO ++ [vc 1 40 S (cl 41 X1 []) X1, vc 4 47 S4 (cl 41 X1 []) X1,
    cl 41 X1 [mid (pers 1) 40, mid (pers 4) 47]]

#guard dD.ok

-- aWellMadeStateStaysWellMade, everyWeightIsAtLeastOne, theOwnerStateSaysWhoOwns,
-- theBaseNeverCloses: the reached lines are well made, every weight is at
-- least 1, the owner state says who owns; the base is the base
#guard tables.all fun t =>
  [hO, hClose, hO ++ [chal 1 30 S 4]].all (fun h =>
    ok t h && (lineOf t h).state.wellMade && (lineOf t h).state.ownersAsSaid &&
      (ownerState (lineOf t h).state.started).all (fun y => y.2.seats.all (1 ≤ ·.weight))) &&
  isBase (wOf t hO).base.1.state.started && !unmade (wOf t hO).base.1.state.started

-- onlyAPersonIsAnOwner, anOwnerActIsJudgedByTheStateItLeaves,
-- theOwnerStateIsWhatTheActSays, anActThatTakesTPassesInOneWay: seating person
-- 4 on owner 1's voice is taken, and the owner state is what it said; with no
-- voice it is refused; seating person 6, who has not signed in, is refused
#guard tables.all fun t =>
  vs t hO == [T, T, T] &&
  (ownerState (lineOf t hO).state.started).map (·.2) == some (os2 4) &&
  vs t [mk (pers 1) 10 1, addO 4 []] == [T, R .backed] &&
  vs t [mk (pers 1) 10 1, vc 1 19 S (addO 6 []) X0, addO 6 [V1]] == [T, T, R .code]
-- the hypotheses hold together: the owner act as law 17 says it, voted as law
-- 53 says, its new owner signed in
#guard tables.all fun t =>
  let s := (lineOf t (hO.take 2)).state
  seatsAccount (Table.v5.idsOf (addO 4 [V1])) s.started s.ended (os2 4) &&
    (os2 4).meetsLaws17And18 && takesT s (addO 4 [V1])

-- onlyAnOwnerActChangesTheOwnerState: a challenge and an "I am here" leave
-- the owner state; the owner act changes it
#guard tables.all fun t =>
  ownerState (lineOf t (hO ++ [chal 1 30 S 4, here 4 34 S4])).state.started ==
    ownerState (lineOf t hO).state.started &&
  ownerState (lineOf t hO).state.started != ownerState (lineOf t (hO.take 2)).state.started

-- onlyAnOwnerChallengesAnother, anOwnerMayChallengeAnother,
-- aSecondChallengeChangesNothing: owner 1 challenges 4 (taken); person 5,
-- who owns nothing, is refused (law 59: S is not hers, answered as not there);
-- a second challenge of 1 against 4 is taken and changes nothing of 4's clock;
-- 1 challenging herself is refused
#guard tables.all fun t =>
  vs t (hO ++ [chal 1 30 S 4, chal 5 31 S 4, chal 1 32 S 4, chal 1 33 S 1]) ==
    [T, T, T, T, R .live, T, R .backed]
def sC (t : Table) : State := (lineOf t (hO ++ [chal 1 30 S 4])).state
def sCC (t : Table) : State := (lineOf t (hO ++ [chal 1 30 S 4, chal 1 32 S 4])).state
def sCH (t : Table) : State := (lineOf t (hO ++ [chal 1 30 S 4, here 4 34 S4])).state
def sCR (t : Table) : State := (lineOf t (hO ++ [chal 1 30 S 4, row (pers 4) 35 S4])).state
def stamps : List Stamp := [{}, { time := 100 }, { base := 3, time := 1000 }]
#guard tables.all fun t =>
  openChallenges t 4 (sC t).started != [] &&
  [none, some 0, some 5].all fun tm => stamps.all fun n =>
    timedOut t (sCC t).started (sCC t).sent tm n 4 == timedOut t (sC t).started (sC t).sent tm n 4

-- herAnswerStopsHerClock: her "I am here" stops her clock; an act on a part
-- changes nothing of it
#guard tables.all fun t =>
  [none, some 0, some 5].all fun tm => stamps.all fun n =>
    !timedOut t (sCH t).started (sCH t).sent tm n 4 &&
      timedOut t (sCR t).started (sCR t).sent tm n 4 == timedOut t (sC t).started (sC t).sent tm n 4

-- anIAmHereIsTakenWhileSheOwns: owners 4 and 1 are taken; person 5 is refused
#guard tables.all fun t =>
  vs t (hO ++ [here 4 34 S4, here 5 35 S4, here 1 36 S]) == [T, T, T, T, R .live, T]

-- aVoiceIsItsOwnersOwnAct, onlyItsOwnerTakesAVoiceBack, herVoiceIsTakenBack:
-- owner 1's voice is taken, person 5's on S is refused; 4 does not take back
-- 1's voice, 1 does
#guard tables.all fun t =>
  vs t (hO ++ [vc 5 39 S (cl 41 X1 []) X1]) == [T, T, T, R .live] &&
  vs t (hO ++ [vc 1 40 S (cl 41 X1 []) X1, endOf (pers 4) 42 .fixed [mid (pers 1) 40] [],
    endOf (pers 1) 43 .fixed [mid (pers 1) 40] []]) == [T, T, T, T, R .backed, T]

-- aVoiceIsUsedUpByTheActItLetsThrough: the close is taken on both voices; a
-- second close of the same content on the same voices is refused
#guard tables.all fun t =>
  contentOf (t.idsOf (cl 41 X1 [])) == contentOf (t.idsOf (cl 44 X1 [])) &&
  vs t (hClose ++ [cl 44 X1 [mid (pers 1) 40, mid (pers 4) 47]]) == [T, T, T, T, T, T, R .live]

-- aClosedLaneStaysClosed, whatAClosedLaneTakes: without voices the close is
-- refused; once closed, a row is refused (`close`) and an "I am here" taken;
-- the lane stays closed
#guard tables.all fun t =>
  vs t (hO ++ [cl 41 X1 []]) == [T, T, T, R .backed] &&
  vs t (hClose ++ [row (pers 1) 45 S, here 4 46 S4]) == [T, T, T, T, T, T, R .close, T] &&
  openOf (lineOf t hO).state == .open && openOf (lineOf t hClose).state == .closed &&
  openOf (lineOf t (hClose ++ [row (pers 1) 45 S, here 4 46 S4])).state == .closed

-- aClosedLaneStaysReadable: the close changes nobody's read
#guard tables.all fun t =>
  let h := hO ++ [row (pers 1) 45 S, vc 1 40 S (cl 41 X1 []) X1, vc 4 47 S4 (cl 41 X1 []) X1]
  let after := h ++ [cl 41 X1 [mid (pers 1) 40, mid (pers 4) 47]]
  (vs t after).getLast? == some T &&
    [1, 4, 5].all (fun p => ((lineOf t after).seenBy p).rows == ((lineOf t h).seenBy p).rows)

-- whatOnlyTakesAwayIsAtLevelZero: an "I am here", a challenge and the taking
-- back of a voice are at level 0; a row is not
#guard tables.all fun t =>
  let s := (lineOf t (hO ++ [vc 1 40 S (cl 41 X1 []) X1])).state
  [here 4 34 S4, chal 1 30 S 4, endOf (pers 1) 43 .fixed [mid (pers 1) 40] []].all
    (fun a => levelAt t s {} a == 0) && levelAt t s {} (row (pers 1) 45 S) != 0

-- noSetOfOwnersGainsByAShorterTimer: switching the timer on is taken on both
-- voices and refused on one
#guard tables.all fun t =>
  vs t (hO ++ [vc 1 61 S (setTimer []) X1, vc 4 62 S4 (setTimer []) X1,
    setTimer [mid (pers 1) 61, mid (pers 4) 62]]) == [T, T, T, T, T, T] &&
  vs t (hO ++ [vc 1 61 S (setTimer []) X1, setTimer [mid (pers 1) 61]]) == [T, T, T, T, R .backed]

-- aLimitAppliesOnlyToWritesAndGives: with part 5's limit at 0 a row is refused
-- `limit`, and an "I am here" is taken; with no limit the row is taken
#guard tables.all fun t =>
  vs t (hO ++ [control 52 .limit (.num 0), row (pers 1) 53 S, here 4 54 S4]) ==
    [T, T, T, T, R .limit, T] &&
  vs t (hO ++ [row (pers 1) 53 S]) == [T, T, T, T]

-- systemOwnsNothingAndWritesNoFact: a give to `:system` is refused, to person 4
-- taken
#guard tables.all fun t =>
  vs t (hO ++ [giveTo 50 .system, giveTo 51 (.person 4)]) == [T, T, T, R .backed, T]

-- aLaneIsMadeOnce, whoMayMakeALaneIsThePolicys, aPersonWhoHasSignedInMakesALane:
-- person 1, who has signed in, makes the lane; a second making is refused;
-- person 6, who has not signed in, is refused
#guard tables.all fun t =>
  vs t [mk (pers 1) 10 1] == [T] && openOf (lineOf t [mk (pers 1) 10 1]).state == .open &&
  vs t [mk (pers 1) 10 1, mk (pers 4) 11 4] == [T, R .backed] &&
  vs t [mk (pers 6) 11 6] == [R .code]

/-! ### The remend (run 4, stage 3): the breaker's three histories, now caught

Each is the history of `R4/sections/D_Owners-break.md`, under `Table.v5`. -/

-- aVoiceIsUsedUpByTheActItLetsThrough: person 4's row is refused under id 34;
-- her "I am here" under the same id is judged taken but answered `.used`, so
-- the line did not take it (the hypothesis fails). A fresh "I am here" is
-- taken by the line, and the same act after it is answered again, not taken
def h1R : List Act := hO ++ [row (pers 4) 34 S]
def b1R : BaseRecord := (wOf Table.v5 h1R).base.2
def bOR : BaseRecord := (wOf Table.v5 hO).base.2
#guard ok Table.v5 h1R && vs Table.v5 h1R == [T, T, T, R .live] &&
  judge Table.v5 b1R (lineOf Table.v5 h1R).state (here 4 34 S4) == .taken &&
  (lineOf Table.v5 h1R).answer Table.v5 b1R (here 4 34 S4) == .used
#guard (lineOf Table.v5 hO).answer Table.v5 bOR (here 4 36 S4) == .judged .taken &&
  ((lineOf Table.v5 hO).step Table.v5 bOR (here 4 36 S4)).answer Table.v5 bOR (here 4 36 S4) ==
    .again .taken

-- whatOnlyTakesAwayIsAtLevelZero: a voice for an act that starts and ends
-- nothing, and the end of an id not there, are at level 1 and are outside the
-- hypothesis (no end; no item found). A voice for the taking back of a voice,
-- an id that is there, is at level 0
def emptyCR : Content := { place := .fixed, starts := [], ends := [] }
def vEmptyR : Act :=
  { id := aid (pers 1) 70, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 70, kind := .voice, holder := .person 1,
                 payload := .names emptyCR none, src := some S, hangs := true }],
    standsOn := [S] }
def endsGhostR : Act := endOf (pers 1) 71 .fixed [mid (pers 1) 999] []
-- edition 4 (D4), law 20: a voice is at level 0
#guard vEmptyR.level Table.v5 [] == 0 && emptyCR.ends.isEmpty &&
  endsGhostR.level Table.v5 [] == 1 && (find ([] : List Item) (mid (pers 1) 999)).isNone
#guard
  let s := (lineOf Table.v5 (hO ++ [vc 1 40 S (cl 41 X1 []) X1])).state
  (find s.started (mid (pers 1) 40)).any (·.kind.endsFreely) &&
    levelAt Table.v5 s {} (vc 4 48 S4 (endOf (pers 1) 43 .fixed [mid (pers 1) 40] []) X1) == 0

-- aSecondChallengeChangesNothing: 4 gives a voice, 1 challenges 4, 4 takes her
-- voice back: her clock is stopped, so a timer of 0 has not run out at any of
-- the points tried (`stoppedBySent` does not read the point), and the
-- hypothesis fails. After 1's challenge alone it has run out (the hypothesis
-- holds; the guard above on `sCC` gives the conclusion)
def h3R : List Act := hO ++ [vc 4 70 S4 (cl 41 X1 []) X1, chal 1 30 S 4,
  endOf (pers 4) 72 .fixed [mid (pers 4) 70] []]
#guard ok Table.v5 h3R && (vs Table.v5 h3R).all (· == T) &&
  openChallenges Table.v5 4 (lineOf Table.v5 h3R).state.started != [] &&
  (stamps ++ [({ time := 1000000000 } : Stamp)]).all fun n =>
    !timedOut Table.v5 (lineOf Table.v5 h3R).state.started (lineOf Table.v5 h3R).state.sent
      (some 0) n 4
#guard timedOut Table.v5 (sC Table.v5).started (sC Table.v5).sent (some 0) { time := 1000 } 4

end Machine.LawsPairs.D4

/-! ### After neon (run 4, stage 4): neon's three histories, now caught

Each is the history of `R4/check-neon-3.md` (breaks 1, 4, 8), under
`Table.v5`, at a reached line of `ReachedExamples` (`d1`, lane 5). In each the
frozen core refuses the act, and the act fails the half the mend added, so a
core that took it (neon's mutants `judgeM_noT`, `judgeM_noB3`,
`judgeM_noC18`) breaks the statement. Beside each, the act the law lets
through is taken and meets that half. -/

namespace Machine.LawsPairs.DNeon

open Machine Machine.ReachedExamples

-- anOwnerActIsJudgedByTheStateItLeaves: owner 1 seats person 4 with T 1
-- (either owner reaches T alone) or T 99 (out of reach), on her own voice;
-- the core refuses both `.code`, and neither state meets laws 17 and 18
def s1 : Id := seatOf (pers 1) 10
def os1 : Id := ⟨.picked (.person 1) 0 10, 2⟩
def ownerActT (tv v : Nat) (on : List Id) : Act :=
  let i : ActId := .picked (.person 1) 0 v
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := ⟨i, 1⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨s1, 1, 1⟩, ⟨⟨i, 0⟩, 4, 1⟩], T := tv }),
                 slot := some (0, 0), replaces := some os1 }],
    standsOn := on }
def voteFor (v : Nat) (target : Act) : Act :=
  let i : ActId := .picked (.person 1) 0 v
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf target)) (some os1),
                 src := some s1, hangs := true }],
    standsOn := [s1] }
def hT (tv v : Nat) : List Arrival :=
  [.lane 5 (mk (pers 1) 10 1), .lane 5 (voteFor v (ownerActT tv (v + 1) []))]
def aT (tv v : Nat) : Act := ownerActT tv (v + 1) [os1, ⟨.picked (.person 1) 0 v, 0⟩]
#guard [(1, 50), (99, 60)].all fun (tv, v) =>
  ok Table.v5 (hT tv v) && allTaken (laneOf Table.v5 (hT tv v)) &&
    judge Table.v5 (wOf Table.v5 (hT tv v)).base.2 (laneOf Table.v5 (hT tv v)).state (aT tv v) ==
      .refused .code &&
    (statesOf (aT tv v)).any (fun os => !os.meetsLaws17And18)
-- with T 2 the same act is taken, and its state meets laws 17 and 18
#guard ok Table.v5 (hT 2 70) &&
  judge Table.v5 (wOf Table.v5 (hT 2 70)).base.2 (laneOf Table.v5 (hT 2 70)).state (aT 2 70) ==
    .taken &&
  (statesOf (aT 2 70)).all (·.meetsLaws17And18)

-- whoMayMakeALaneIsThePolicys: person 4 records agent 9 as hers, lends it her
-- right to make lanes, then ends "agent 9 is hers". The base's `makers` still
-- holds agent 9 for 4, `agents` no longer does, and the core refuses agent
-- 9's making `.policy`. Before the end, the making is taken and `agents`
-- holds (agent 9, 4)
def hersId : Id := ⟨.picked (.person 4) 0 670, 0⟩
def endHers : Act :=
  { id := .picked (.person 4) 0 675, sender := pers 4, place := .person 4, ends := [hersId] }
def hNoAgent : List Arrival := [.base giveMaker, .base hers, .base lendMaker, .base endHers]
def bNA : BaseRecord := (wOf Table.v5 hNoAgent).base.2
def lNA : Line := laneOf Table.v5 hNoAgent
def mkAg9 : Act := mk ag9 10 4 (base := 4)
#guard ok Table.v5 hNoAgent && allTaken (wOf Table.v5 hNoAgent).base.1 && lNA.state == {} &&
  ((policyFor bNA lNA.state mkAg9).makers.map (·.2)).contains (.agent ⟨4, 9⟩, 4) &&
  !(policyFor bNA lNA.state mkAg9).agents.contains (⟨4, 9⟩, 4) &&
  judge Table.v5 bNA lNA.state mkAg9 == .refused .policy
def hHas : List Arrival := [.base giveMaker, .base hers, .base lendMaker]
def bHas : BaseRecord := (wOf Table.v5 hHas).base.2
def mkAg9' : Act := mk ag9 10 4 (base := 3)
#guard ok Table.v5 hHas && (laneOf Table.v5 hHas).state == {} &&
  (policyFor bHas {} mkAg9').agents.contains (⟨4, 9⟩, 4) &&
  ((policyFor bHas {} mkAg9').makers.map (·.2)).contains (.agent ⟨4, 9⟩, 4) &&
  judge Table.v5 bHas {} mkAg9' == .taken

-- aVoiceIsItsOwnersOwnAct: owner 1 starts a voice and an "I am here" in one
-- act: the core refuses it `.backed`, and it starts more than its voice. Her
-- voice alone is taken
def hMade : List Arrival := [.lane 5 (mk (pers 1) 10 1)]
def bMade : BaseRecord := (wOf Table.v5 hMade).base.2
def lMade : Line := laneOf Table.v5 hMade
def emptyC : Content := { place := .fixed, starts := [], ends := [] }
def voiceAndHere : Act :=
  let i : ActId := .picked (.person 1) 0 70
  { id := i, sender := pers 1, place := .fixed,
    starts := [{ id := ⟨i, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names emptyC (some os1), src := some s1, hangs := true },
               { id := ⟨i, 1⟩, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [s1] }
def voiceAlone : Act := { voiceAndHere with starts := voiceAndHere.starts.take 1 }
#guard ok Table.v5 hMade && allTaken lMade &&
  judge Table.v5 bMade lMade.state voiceAndHere == .refused .backed &&
  voiceAndHere.starts.length != 1 &&
  judge Table.v5 bMade lMade.state voiceAlone == .taken &&
  voiceAlone.starts.length == 1 && voiceAlone.ends.isEmpty

end Machine.LawsPairs.DNeon

/-! ## Run 5: D's mended statements on edition 4's reached world

Every history here begins at the empty base (`Whole.empty`), with the base's
first acts sent by its first owner at deploy (`ReachedExamples.firstActs`, D1),
and lane 5 made at the base's newest point (4), under `Table.v5`. Checked
first with `lake env lean proofs/.lake/scratch/D_Owners/Try.lean`. -/

namespace Machine.LawsPairs.D5

open Machine Machine.Laws Machine.ReachedExamples

abbrev T := Verdict.taken
abbrev R := Verdict.refused

def wB (h : List Arrival) : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) h
def bl (h : List Arrival) : Line := (wB h).base.1

/-- Her seat at deploy, sent by person 2 with the deploy's outcome. -/
def seatedBy2 : Act := { seated1 with sender := { atDeploy (some 11) with who := .person 2 } }
/-- Her act at deploy seating person 4, who has not signed in and is not the
base's first owner. -/
def seated4 : Act :=
  { seated1 with
    starts := [{ id := seat1, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := state1, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 4, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

/-- A second sign-in way, by T, standing on `v`; `extra` adds starts. -/
def way8 (v : List Id) (extra : List Start := []) : Act :=
  { id := p1 8, sender := pers 1, place := .policy,
    starts := [{ id := ⟨p1 8, 0⟩, kind := .signInWay, holder := .person 1,
                 payload := .body (.num 8) }] ++ extra,
    standsOn := v }
/-- A voice of the act's own, started inside it. -/
def ownVoice : Start :=
  { id := ⟨p1 8, 1⟩, kind := .voice, holder := .person 1,
    payload := .names (contentOf (way7 [])) (some state1), src := some seat1, hangs := true }
/-- Owner 1's voice in the base for `target`, signed with her key. -/
def vote (v : Nat) (target : Act) : Act :=
  { id := p1 v, sender := { pers 1 with key := some 11 }, place := .fixed,
    starts := [{ id := ⟨p1 v, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf target) (some state1), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }

-- onlyAPersonIsAnOwner, onlyAnOwnerActChangesTheOwnerState: the hypotheses
-- hold together after her first key: the lock is open, she is the first
-- owner, she has not signed in, the base holds no owner state; her seat is
-- taken. Seating person 4 is refused, and so is her seat sent by person 2.
#guard let l := bl [.base firstKey1]
  l.state.deployOpen && l.state.firstOwner == some (.person 1) &&
    (ownerState l.state.started).isNone && l.state.line == .base &&
    !((wB [.base firstKey1]).base.2.getLast?.any (·.signedIn.contains 1))
#guard (bl [.base firstKey1, .base seated1]).verdicts == [T, T]
#guard (bl [.base firstKey1, .base seated4]).verdicts == [T, R .backed]
#guard (bl [.base firstKey1, .base seatedBy2]).verdicts == [T, R .code]

-- anActThatTakesTPassesInOneWay (K343): a second way by T on a voice is
-- taken; the same with a voice of its own started inside it is refused
#guard (bl (firstActs ++ [.base (vote 9 (way8 [⟨p1 9, 0⟩])), .base (way8 [⟨p1 9, 0⟩])])).verdicts ==
  [T, T, T, T, T, T, T, T]
#guard (bl (firstActs ++ [.base (vote 9 (way8 [⟨p1 9, 0⟩] [ownVoice])),
  .base (way8 [⟨p1 9, 0⟩] [ownVoice])])).verdicts == [T, T, T, T, T, T, T, R .code]
-- read with the ids the gate makes, the second way still takes T
#guard takesT (bl firstActs).state (Table.v5.idsOf (way8 [⟨p1 9, 0⟩]))

/-- Her seat at deploy with placeholder ids (77, 78); the seat names the made
id (stage 3's breaker, `R5/sections/D_Owners-break.md`, break 1). -/
def seatRaw : Act :=
  { seated1 with
    starts := [{ id := 77, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 78, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

-- anActThatTakesTPassesInOneWay (the breaker's history): `seatRaw` is taken
-- with no voice at a base with no owner state. Read as sent it would take T
-- (and so break the statement); read with the ids the gate makes it is the
-- base's first owner act, takes no T and ends nothing, so the statement as
-- mended asks nothing of it
#guard (bl [.base firstKey1, .base seatRaw]).verdicts == [T, T]
#guard let l := bl [.base firstKey1]
  takesT l.state seatRaw && !takesT l.state (Table.v5.idsOf seatRaw) &&
    seatRaw.ends.isEmpty && (ownerState l.state.started).isNone

-- aVoiceIsUsedUpByTheActItLetsThrough (K339): way 7 is taken on her voice,
-- which is cited and agrees to it (the hypotheses hold together); a later
-- act standing on that voice is refused, and on a fresh voice it is taken
#guard let l := bl (firstActs.take 3)
  (citedVoices (way7 [⟨p1 3, 0⟩]) l.state.started).any (fun v =>
    v.id == ⟨p1 3, 0⟩ && v.payload == .names (contentOf (Table.v5.idsOf (way7 [⟨p1 3, 0⟩]))) (some state1))
#guard (bl (firstActs ++ [.base (way8 [⟨p1 3, 0⟩])])).verdicts == [T, T, T, T, T, T, R .live]

-- theBaseNeverCloses: the empty base, the base after her first key, and the
-- base after the first acts all say they are the base and read as it; a lane
-- made at the base is refused
#guard [bl [], bl [.base firstKey1], bl firstActs].all (fun l =>
  l.state.line == .base && openOf l.state == .base && isBase l.state.started)
#guard (bl (firstActs ++ [.base (mk (pers 1) 10 1)])).verdicts == [T, T, T, T, T, T, R .backed]

-- onlyTheMakingOfALaneIsJudgedByThePolicy: read by the line, the empty base
-- is not a lane waiting to be made; an empty lane is
#guard !unmade [] .base && unmade [] .notSaid && unmade [] (.lane 5)

/-! ### Lane 5 -/

def p5 : Sender := { who := .person 1, verifier := 7 }
/-- Person 1 with the deploy's outcome. -/
def pD : Sender := { p5 with deploy := true }
def i0 : ActId := .picked (.person 1) 5 10
def Sx : Id := ⟨i0, 1⟩
def LANEx : Id := ⟨i0, 0⟩
def X0x : Id := ⟨i0, 2⟩
def stp : Stamp := { base := 4 }
def vcx (v : Nat) (target : Act) : Act :=
  { id := .picked (.person 1) 5 v, sender := p5, place := .fixed, stamp := stp,
    starts := [{ id := ⟨.picked (.person 1) 5 v, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf target) (some X0x), src := some Sx, hangs := true }],
    standsOn := [Sx] }
def clx : Act :=
  { id := .picked (.person 1) 5 41, sender := p5, place := .fixed, stamp := stp,
    ends := [LANEx], standsOn := [X0x, ⟨.picked (.person 1) 5 40, 0⟩] }
def herex (s : Sender := p5) : Act :=
  { id := .picked (.person 1) 5 51, sender := s, place := .fixed, stamp := stp,
    starts := [{ id := ⟨.picked (.person 1) 5 51, 0⟩, kind := .here, holder := .person 1,
                 payload := .body .none }], standsOn := [Sx] }
def rowx : Act := { wr5 p5 20 Sx with stamp := stp }
def rowy : Act := { wr5 p5 21 Sx with stamp := stp }
def narx : Act :=
  { id := .picked (.person 1) 5 60, sender := p5, place := .part 5, stamp := stp,
    starts := [{ id := ⟨.picked (.person 1) 5 60, 0⟩, kind := .narrowing, holder := .person 1,
                 payload := .body .none }] }
def mkx : Arrival := .lane 5 (mk5 p5 10 1 4)
def hOpen : List Arrival := [mkx, .lane 5 rowx]
def hClosed : List Arrival := hOpen ++ [.lane 5 (vcx 40 clx), .lane 5 clx]

-- whoMayMakeALaneIsThePolicys, aPersonWhoHasSignedInMakesALane: the empty
-- lane is `{ line := .lane 5 }`; her making act through way 7 is taken, the
-- same with the deploy's outcome is refused
#guard (laneE Table.v5 []).state == { line := .lane 5 }
#guard (laneE Table.v5 [mkx]).verdicts == [T]
#guard (laneE Table.v5 [.lane 5 (mk5 pD 10 1 4)]).verdicts == [R .backed]

-- anIAmHereIsTakenWhileSheOwns (and, by the same sign-in check,
-- herVoiceIsTakenBack, anOwnerMayChallengeAnother and `votedAsSaid`): her
-- "I am here" through way 7 is taken; with the deploy's outcome, refused
#guard (laneE Table.v5 (hOpen ++ [.lane 5 (herex)])).verdicts == [T, T, T]
#guard (laneE Table.v5 (hOpen ++ [.lane 5 (herex pD)])).verdicts == [T, T, R .backed]

-- whatAClosedLaneTakes (K341): at a reached closed lane, a voice for an
-- "I am here" and a voice for a row are taken (any voice); the row is refused
#guard okE Table.v5 hClosed && (laneE Table.v5 hClosed).verdicts == [T, T, T, T] &&
  openOf (laneE Table.v5 hClosed).state == .closed
#guard (laneE Table.v5 (hClosed ++ [.lane 5 (vcx 50 (herex)), .lane 5 (vcx 52 rowy),
  .lane 5 rowy])).verdicts == [T, T, T, T, T, T, R .close]

-- whatOnlyTakesAwayIsAtLevelZero: any voice and a narrowing are at level 0
-- (`Act.level` and `levelAt`); a row is not
#guard let s := (laneE Table.v5 hClosed).state
  [vcx 50 herex, vcx 52 rowy, narx, rowy].map
    (fun a => (a.level Table.v5 s.started, levelAt Table.v5 s stp a)) ==
    [(0, 0), (0, 0), (0, 0), (3, 3)]

-- aClosedLaneStaysReadable (K342): under `Table.v5`, person 1 reads the same
-- row before the close and after it; the close without its voice is refused
#guard ((laneE Table.v5 hOpen).seenBy 1).rows.length == 1 &&
  ((laneE Table.v5 (hOpen ++ [.lane 5 (vcx 40 clx)])).seenBy 1).rows ==
    ((laneE Table.v5 hClosed).seenBy 1).rows
#guard (laneE Table.v5 (hOpen ++ [.lane 5 clx])).verdicts == [T, T, R .live]

end Machine.LawsPairs.D5

/-! ## D after neon (run 5, stage 4): neon's histories (`check-neon-4.md`,
W12 to W18), each where the mended statement now reads it -/

namespace Machine.LawsPairs.D5n

open Machine Machine.Laws Machine.ReachedExamples

abbrev T := Verdict.taken
abbrev R := Verdict.refused

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def L5 : Id := ⟨.picked (.person 1) 5 10, 0⟩
def OS5 : Id := ⟨.picked (.person 1) 5 10, 2⟩
def wL5 : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 [5]) (firstActs ++ [.lane 5 (mk5 (pers 1) 10 1 4)])
def bL5 : BaseRecord := wL5.base.2
def lL5 : Line := (wL5.lanes.line 5).getD ⟨{}, []⟩

#guard lL5.verdicts == [T]

-- aVoiceIsUsedUpByTheActItLetsThrough (W12): at the base, A's voice lets way 7
-- through; after a door's act, way 7 again on the same voice, read at the
-- record the base then has (`Line.afterAt`, a point more for each act), is
-- refused. At the old record the statement reached no later act here.
def wB3 : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 []) [.base firstKey1, .base seated1, .base voiceFor7]
def lB3 : Line := wB3.base.1
def bB3 : BaseRecord := wB3.base.2
def wayA : Act := { way7 [⟨p1 3, 0⟩] with stamp := { base := bB3.length - 1 } }
def afterW : Line × BaseRecord := Line.afterAt bB3 lB3 [wayA, door 1 5]
def wayAgain : Act :=
  { way7 [⟨p1 3, 0⟩] with id := p1 44, sender := pers 1, stamp := { base := afterW.2.length - 1 } }

#guard lB3.verdicts == [T, T, T] && lB3.state.line == .base
#guard lB3.answer Table.v5 bB3 wayA == .judged T
#guard afterW.2.length == bB3.length + 2 && afterW.1.verdicts == [T, T, T, T, T]
#guard afterW.1.answer Table.v5 afterW.2 wayAgain == .judged (R .live)

-- onlyTheMakingOfALaneIsJudgedByThePolicy (W13): an "I am here" at lane 5 is
-- taken whatever the door's pace of making lanes, and (the arbiter, run 5)
-- whatever the longest chain of lends and the door's distances
def here1 : Act :=
  { id := .picked (.person 1) 5 70, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 70, 0⟩, kind := .here, holder := .person 1,
                 payload := .body .none }],
    standsOn := [S5] }
def bPace0 : BaseRecord := bL5.map (fun p => { p with lanesPace := some 0 })
def bLends0W13 : BaseRecord := bL5.map (fun p => { p with maxLends := some 0 })
def bDistW13 : BaseRecord := bL5.map (fun p => { p with distances := some (1000, 1000, 1000) })

#guard judge Table.v5 bL5 lL5.state here1 == T && judge Table.v5 bPace0 lL5.state here1 == T
#guard judge Table.v5 bLends0W13 lL5.state here1 == T && judge Table.v5 bDistW13 lL5.state here1 == T

-- the arbiter, run 5: a lend sent on the fixed path is judged alike whatever
-- the longest chain of lends (law 44 caps a chain of lends; none sits there)
def lendFixedW13 : Act :=
  { id := .picked (.person 1) 5 71, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 71, 0⟩, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

#guard judge Table.v5 bL5 lL5.state lendFixedW13 == judge Table.v5 bLends0W13 lL5.state lendFixedW13

-- whatOnlyTakesAwayIsAtLevelZero (W14): at a closed lane 5, a voice for a row
-- is at level 0 and is not refused in the close's name: taken
def closeAct : Act :=
  { id := .picked (.person 1) 5 71, sender := pers 1, place := .fixed, stamp := { base := 4 },
    ends := [L5], standsOn := [⟨.picked (.person 1) 5 72, 0⟩] }
def voiceClose : Act :=
  { id := .picked (.person 1) 5 72, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 72, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf closeAct) (some OS5), src := some S5, hangs := true }],
    standsOn := [S5] }
def lClosed : Line := [voiceClose, closeAct].foldl (Line.step Table.v5 bL5) lL5
def voiceInClosed : Act :=
  { id := .picked (.person 1) 5 73, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 73, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (wr5 (pers 1) 99 S5)) (some OS5),
                 src := some S5, hangs := true }],
    standsOn := [S5] }

#guard lClosed.verdicts == [T, T, T] && openOf lClosed.state == .closed
#guard judge Table.v5 bL5 lClosed.state voiceInClosed == T

-- whatAClosedLaneTakes (W15): at a closed lane 5, the ending of a row (not a
-- thing whose ending only takes away) is refused
def rowBeforeClose : Act := { wr5 (pers 1) 74 S5 with stamp := { base := 4 } }
def lClosedWithRow : Line :=
  [rowBeforeClose, voiceClose, closeAct].foldl (Line.step Table.v5 bL5) lL5
def endRowAct : Act :=
  { id := .picked (.person 1) 5 75, sender := pers 1, place := .part 5, stamp := { base := 4 },
    ends := [⟨.picked (.person 1) 5 74, 0⟩], standsOn := [S5] }

#guard lClosedWithRow.verdicts == [T, T, T, T] && openOf lClosedWithRow.state == .closed
#guard (find lClosedWithRow.state.started ⟨.picked (.person 1) 5 74, 0⟩).any
  (fun it => it.kind == .row && !it.kind.endsFreely)
#guard judge Table.v5 bL5 lClosedWithRow.state endRowAct == R .backed

-- herVoiceIsTakenBack, anIAmHereIsTakenWhileSheOwns,
-- anOwnerActIsJudgedByTheStateItLeaves (W17): in the base's deploy window (no
-- sign-in way ever held, her first key the base's first item), her taking back
-- of a voice, her "I am here" and her owner act, each with the deploy's
-- outcome, are taken
def wDeploy : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 []) [.base firstKey1, .base seated1, .base voiceFor7]
def bDep : BaseRecord := wDeploy.base.2
def lDep : Line := wDeploy.base.1
def takeBackDep : Act :=
  { id := p1 10, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := bDep.length - 1 }, ends := [⟨p1 3, 0⟩] }
def hereDep : Act :=
  { id := p1 11, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 11, 0⟩, kind := .here, holder := .person 1, payload := .body .none }],
    standsOn := [seat1] }
def oaDep (vs : List Id) : Act :=
  { id := p1 13, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 13, 0⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, timer := some 10,
                                             signatures := true }),
                 slot := some (0, 0), replaces := some state1 }],
    standsOn := state1 :: vs }
def voiceOADep : Act :=
  { id := p1 12, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := bDep.length - 1 },
    starts := [{ id := ⟨p1 12, 0⟩, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (oaDep [])) (some state1), src := some seat1,
                 hangs := true }],
    standsOn := [seat1] }
def lDepV : Line := lDep.step Table.v5 bDep voiceOADep

#guard lDep.verdicts == [T, T, T] && lDep.state.line == .base &&
  lDep.state.started.all (·.kind != .signInWay) &&
  lDep.state.started.head?.any (fun k => k.kind == .key && k.holder == .person 1)
#guard (bDep.at (bDep.length - 1)).ways.isEmpty
#guard judge Table.v5 bDep lDep.state takeBackDep == T
#guard judge Table.v5 bDep lDep.state hereDep == T
#guard lDepV.verdicts == [T, T, T, T] &&
  judge Table.v5 bDep lDepV.state (oaDep [⟨p1 12, 0⟩]) == T
-- and with the deploy's outcome from someone not the base's first owner: refused
#guard judge Table.v5 bDep lDep.state { hereDep with sender := { atDeploy (some 11) with who := .person 2 } } != T

-- aClosedLaneStaysReadable (W18): agent 9 of person 4, holding a lend of see on
-- part 5, reads the same row before the close and after it
def lendSeeAg : Act :=
  { id := .picked (.person 1) 5 90, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 90, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }
def rowForAg : Act := { wr5 (pers 1) 91 S5 with stamp := { base := 4 } }
def lBeforeClose : Line :=
  [lendSeeAg, rowForAg, voiceClose].foldl (Line.step Table.v5 bL5) lL5
def lAfterClose : Line := lBeforeClose.step Table.v5 bL5 closeAct

#guard lAfterClose.verdicts == List.replicate 5 T && openOf lAfterClose.state == .closed
#guard (lBeforeClose.seenByParty (.agent ⟨4, 9⟩)).rows.length == 1 &&
  (lAfterClose.seenByParty (.agent ⟨4, 9⟩)).rows ==
    (lBeforeClose.seenByParty (.agent ⟨4, 9⟩)).rows

end Machine.LawsPairs.D5n
