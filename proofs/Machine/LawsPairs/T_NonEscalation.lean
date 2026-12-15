import Machine.LawsDefs
import Machine.Laws.T_NonEscalation
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs Machine.Laws

/-! ## Non-escalation -/

-- nonEscalation, the first part: the first states begin well
#guard lane3.wellBegun && lane3t.wellBegun && aBase3.wellBegun && ({} : State).wellBegun
#guard !(stateOf [v201]).wellBegun
-- a close, a removal by silence and a change to the base's policy are taken,
-- each on voices that their owners sent
#guard (lineOf (hClosed.take 5)).answer .v3 b0 (cl [351, 352]) == .judged T &&
  backed (lineOf (hClosed.take 5)) {} (cl [351, 352])
#guard backed (run .v3 b0 lane3t ((hCapture 10).take 3)) { time := 10 } (removeBC [363] 10)
#guard backed (runBase .v3 aBase3 ((passBase (setRule 602 (me 1))).take 2)).1 {}
  (setRule 602 (me 1) [681, 682])
-- A alone gets none of them taken: not with her own voice twice, not with a
-- voice in B's name, not through an agent she lends to
#guard !backed (lineOf [voice 351 1 101 (cl []) (some 100)]) {} (cl [351])
#guard verdicts .v3 b0 lane3
  [voice 351 1 101 (cl []) (some 100),
   { voice 352 1 101 (cl []) (some 100) with
     starts := (voice 352 2 101 (cl []) (some 100)).starts },
   lend 320 (me 1) 101 (.agent 9) ⟨5, true, true, true⟩,
   { voice 353 1 101 (cl []) (some 100) with
     id := own (agent 9) 353, sender := agent 9, standsOn := [320] },
   { cl [351] with id := own (agent 9) 355, sender := agent 9 }] ==
  [T, R .backed, T, R .backed, R .backed]
-- nor with B's voice for another act, nor by a removal before B's and C's
-- time has run out
#guard verdicts .v3 b0 lane3 [voice 351 1 101 (cl []) (some 100), v202, cl [351, 202]] ==
  [T, T, R .live]  -- run 4, last round: law 59, a voice it does not count is answered as not there; was R .backed
#guard !backed (lineOf [voice 351 1 101 (cl []) (some 100), v202]) {} (cl [351, 202])
#guard verdicts .v3 b0 lane3t (hCapture 9) == [T, T, T, R .backed]
#guard !backed (run .v3 b0 lane3t ((hCapture 9).take 3)) { time := 9 } (removeBC [363] 9)
-- the second part: nobody adds a key for another person
#guard base3 [addKey 650 4 44] == [T]
#guard base3 [{ addKey 650 4 44 with sender := me 1, id := own (me 1) 650 }] == [R .backed]
#guard base3 [revokeB [101]] == [R .backed]
-- the third part: A challenges B at time 0. Whatever A, C and D do after it,
-- an owner act of A and C among it, B's time has still run out at time 10;
-- only B's own "I am here" stops it.
#guard bIsOut [challenge 361 1 101 2] 10
#guard bIsOut
  ([challenge 361 1 101 2, here 366 3 103, challenge 369 3 103 2 { time := 5 }, g1,
    rowIn 520 (me 4) 5 301 1,
    voice 811 1 101 (ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [])
      (some 100),
    voice 812 3 103 (ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [])
      (some 100),
    ownerAct 110 (me 1) 100 (os3 3 |> fun os => { os with timer := some 10 }) [811, 812]]) 10
#guard !bIsOut [challenge 361 1 101 2, here 365 2 102] 10
-- ... nor after an act of hers that is not on the fixed path (a row she
-- writes in a part, taken) or that is refused (a close with no voices)
#guard verdicts .v3 b0 lane3t [challenge 361 1 101 2, rowIn 521 (me 2) 5 102 1] == [T, T]
#guard bIsOut [challenge 361 1 101 2, rowIn 521 (me 2) 5 102 1] 10
#guard (verdicts .v3 b0 lane3t
  [challenge 361 1 101 2, { cl [] with id := own (me 2) 370, sender := me 2 }]).getLast? != some T
#guard bIsOut [challenge 361 1 101 2, { cl [] with id := own (me 2) 370, sender := me 2 }] 10

-- the first part, its content: a close on A's and B's voices is taken; the
-- same close carrying one more start that names a content (a voice that
-- nobody gave) has the same content, and is refused
def smuggled : Act :=
  { cl [351, 352] with
    starts := (cl [351, 352]).starts ++ (voice 353 1 101 (cl []) (some 100)).starts }
#guard contentOf smuggled != contentOf (cl [351, 352])  -- edition 3: law 53 (C16, a voice start is content), was ==
#guard (cl [351, 352]).starts.all (fun st => (bodyOf st).isSome) &&
  !smuggled.starts.all (fun st => (bodyOf st).isSome)
#guard (lineOf (hClosed.take 5)).answer .v3 b0 smuggled != .judged T

-- the first part, its signatures: in the base and in a lane with signatures
-- on, a voice is taken signed and refused unsigned
#guard verdicts .v3 bKey lane3s [signedVoice] == [T]
#guard verdicts .v3 bKey lane3s
  [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)] == [R .backed]
#guard (base3 [voice 681 1 101 (setRule 602 (me 1) []) (some 100)]).getLast? != some T

-- the second part: an agent adds no key for itself
def agentsKey : Act :=
  { addKey 650 4 44 with
    sender := agent 9, id := own (agent 9) 650,
    starts := (addKey 650 4 44).starts.map (fun st => { st with holder := (agent 9).who }) }
#guard (base3 [agentsKey]).getLast? != some T

-- the third part: the owners hand the global rules to D, who changes one
-- alone while the hand stands, and not once she has ended it; a hand to an
-- agent is refused
#guard base3 (passBase (handTo 660 (.person 4) .globalRule) ++ [setRule 661 (me 4) [660]]) ==
  [T, T, T, T]
#guard base3 (passBase (handTo 660 (.person 4) .globalRule) ++
  [endOf 662 (me 4) .policy [660], setRule 661 (me 4) [660]]) == [T, T, T, T, R .live]
#guard (base3 (passBase (handTo 660 (.agent 9) .globalRule))).getLast? != some T

-- the fourth part: A gives D see and the right to give on part 5, and no
-- write. D passes on see and give, to C or as a lend to an agent; she does
-- not pass on write
def gGive : Act := give 304 (me 1) 101 (.person 4) ⟨5, true, false, true⟩
#guard verdicts .v3 b0 lane3 [gGive, give 306 (me 4) 304 (.person 3) ⟨5, true, false, true⟩] ==
  [T, T]
#guard (verdicts .v3 b0 lane3 [gGive, give 306 (me 4) 304 (.person 3) ⟨5, true, true, true⟩]).getLast?
  != some T
#guard verdicts .v3 b0 lane3 [gGive, lend 307 (me 4) 304 (.agent 9) ⟨5, true, false, false⟩] ==
  [T, T]
#guard (verdicts .v3 b0 lane3 [gGive, lend 307 (me 4) 304 (.agent 9) ⟨5, true, true, false⟩]).getLast?
  != some T

/-! ## After the break -/

-- law 53's defaults are the statement's hypothesis: a lane whose owner state
-- lends voices is outside it (there agent 9's voice in A's name is taken)
def lentOn (s : State) : State := { s with started := s.started.map (fun it =>
  match it.payload with
  | .body (.owners os) => { it with payload := .body (.owners { os with voiceLent := true }) }
  | _ => it) }
#guard voicesAtTheirDefaults lane3 && voicesAtTheirDefaults lane3t && voicesAtTheirDefaults aBase3
#guard (lentOn lane3).wellBegun && !voicesAtTheirDefaults (lentOn lane3)
-- part 5 is of acts that start no owner state: the removal by silence starts
-- one (it is taken, and B, now without a seat, is not "out")
#guard (removeBC [363] 10).starts.any (·.kind == .ownerState)
#guard (rowIn 521 (me 2) 5 102 1).starts.all (·.kind != .ownerState)
-- part 4: D holding see with no right to give passes nothing to C; D holding
-- see+give passes nothing from a give A has ended
def gSee : Act := give 304 (me 1) 101 (.person 4) ⟨5, true, false, false⟩
#guard (verdicts .v3 b0 lane3 [gSee, give 306 (me 4) 304 (.person 3) ⟨5, true, false, false⟩]).getLast?
  != some T
#guard (verdicts .v3 b0 lane3 [gSee, lend 307 (me 4) 304 (.person 3) ⟨5, true, false, false⟩]).getLast?
  != some T
#guard (verdicts .v3 b0 lane3
  [gGive, endOf 308 (me 1) (.part 5) [304] [101], give 306 (me 4) 304 (.person 3) ⟨5, true, false, true⟩]).getLast?
  != some T

/-! ## After neon -/

-- a lent hand (law 22), on a line beside the base `b3Ag` (agent 9 is D's):
-- the owners hand D the global rules; D lends the hand
-- to her own agent 9, which changes a rule on it with no voice. Taken, and it
-- takes no T as `takesTHere` reads it (it does as LawsDefs' `takesT` reads
-- it). Once D has ended her hand, the lend falls with it and the agent's
-- change is refused.
def b3Ag : BaseRecord := [{ policyOf aBase3 with agents := [(9, 4)] }]
def handTo4 (vs : List Id) : Act :=
  { id := own (me 1) 660, sender := me 1 7 (some 11), place := .policy,
    starts := [{ id := 660, kind := .hand, holder := .person 4, payload := .body (.piece .globalRule) }],
    standsOn := vs }
def hHand : List Act :=
  [voice 811 1 101 (handTo4 []) (some 100) (some 11),
   voice 812 2 102 (handTo4 []) (some 100) (some 12), handTo4 [811, 812]]
def lendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
def agSetGlobalRule : Act :=
  { id := own (agent 9) 663, sender := agent 9, place := .policy,
    starts := [{ id := 663, kind := .globalRule, holder := .agent 9,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := [662] }
#guard verdicts .v3 b3Ag aBase3 (hHand ++ [lendHand, agSetGlobalRule]) == [T, T, T, T, T]
#guard (let l := run .v3 b3Ag aBase3 (hHand ++ [lendHand])
  -- edition 3: law 22 with K259 (C2, K311): `takesT` reads a lent hand as its hand (was `takesT`)
  !takesT l.state agSetGlobalRule && !takesTHere l.state agSetGlobalRule &&
    standsOnPieceOf l.state agSetGlobalRule .globalRule)
#guard (verdicts .v3 b3Ag aBase3
  (hHand ++ [lendHand, endOf 664 (me 4) .policy [660], agSetGlobalRule])).getLast? != some T

end Machine.LawsPairs
