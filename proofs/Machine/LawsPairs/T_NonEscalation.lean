import Machine.LawsDefs
import Machine.Laws.T_NonEscalation
import Machine.Reached
import Machine.NextAct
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
  -- run 4 (K308, K311): T's own `takesTHere` and `standsOnPieceOf` gave way to
  -- LawsDefs' `takesT` and `standsOnHandOf`
  !takesT l.state agSetGlobalRule && standsOnHandOf l.state agSetGlobalRule .globalRule)
#guard (verdicts .v3 b3Ag aBase3
  (hHand ++ [lendHand, endOf 664 (me 4) .policy [660], agSetGlobalRule])).getLast? != some T

end Machine.LawsPairs

/-! ## Run 4: pairs on reached lines (rule 4, K314)

Every history below starts where a deploy leaves the machine (`tD`, which is
`Deploy.ok` and holds nothing for an agent) and runs at lane 5, each act
finding its base point (`Whole.pointsExist`): each line it reaches is a
`ReachedLane`, `ok h` is the Bool half of `ReachedWhole`, and the next act is
`nextActAt`'s at a lane. Run under `Table.v5`, ids as it makes them. Person 1
makes the lane and owns it (seat `S`), alone, with T = 1. -/

namespace Machine.LawsPairs.T4

open Machine Machine.Laws

def pers (n : Nat) : Sender := { who := .person n, verifier := 7 }
def tD : Deploy :=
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
def L : Id := mid (pers 1) 10 0
def OS : Id := mid (pers 1) 10 2
def give (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }
/-- The close of lane 5 (law 17: closing takes T), citing the voices `vs`. -/
def shut (vs : List Id) : Act :=
  { id := aid (pers 1) 70, sender := pers 1, place := .fixed, ends := [L], standsOn := OS :: vs }
/-- Person 1's voice for `target`, under the current owner state. -/
def vote (target : Act) : Act :=
  { id := aid (pers 1) 60, sender := pers 1, place := .fixed,
    starts := [{ id := mid (pers 1) 60, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf target)) (some OS), src := some S,
                 hangs := true }], standsOn := [S] }
def V : Id := mid (pers 1) 60
def wOf (h : List Act) : Whole := Whole.run Table.v5 (Whole.begin tD [5]) (h.map (.lane 5))
def ok (h : List Act) : Bool :=
  tD.ok && Whole.pointsExist Table.v5 (Whole.begin tD [5]) (h.map (.lane 5))
def lineOf (h : List Act) : Line := ((wOf h).lanes.line 5).getD ⟨{}, []⟩
def vs (h : List Act) : List Verdict := (lineOf h).verdicts
def h0 : List Act := [mk (pers 1) 10 1]

-- the hypotheses hold together on a reached line: the deploy is ok, the lane
-- is reached, its owner state is at law 53's defaults, and the close takes T
#guard tD.ok && ok h0 && voicesAtTheirDefaults (lineOf h0).state &&
  takesT (lineOf h0).state (shut []) && !standsOnHandOf (lineOf h0).state (shut []) .globalRule
-- part 1: the close on the owner's own voice is taken; with no voice, refused
#guard ok (h0 ++ [vote (shut [V]), shut [V]]) &&
  vs (h0 ++ [vote (shut [V]), shut [V]]) == [.taken, .taken, .taken]
#guard ok (h0 ++ [shut []]) && vs (h0 ++ [shut []]) == [.taken, .refused .backed]
-- part 4: the owner gives person 4 all of part 5 (taken); person 4, holding
-- nothing, gives from the owner's seat (refused, law 59: not hers is not there)
#guard ok (h0 ++ [give (pers 1) 20 S (.person 4) ⟨5, true, true, true⟩]) &&
  vs (h0 ++ [give (pers 1) 20 S (.person 4) ⟨5, true, true, true⟩]) == [.taken, .taken]
#guard vs (h0 ++ [give (pers 4) 20 S (.person 5) ⟨5, true, true, true⟩]) ==
  [.taken, .refused .live]

/-! Run 4, stage 4, after neon (break 9): part 4 asks the right to give of a
lend to anyone but herself and her own agents as the base keeps them, a
stored reaction among them (law 24). The owner gives person 4 see and write
of part 5, with the right to give or without it; person 4 lends see and write
to the stored reaction 7. With it, taken; without it, refused. `passOk` is
part 4's clause on the right to give, as a Bool. -/
def lendT (s : Sender) (v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := aid s v, sender := s, place := .part r.part,
    starts := [{ id := mid s v, kind := .lent, holder := to, payload := .body (.right r),
                 src := some src, hangs := true }], standsOn := [src] }
def bT (h : List Act) : BaseRecord := (wOf h).base.2
def passOk (b : BaseRecord) (s : State) (a : Act) : Bool :=
  a.starts.all (fun st => !(st.kind == .lent || st.kind == .given) ||
    st.holder == a.sender.who || toHerOwnAgent b s a st ||
    s.started.any (fun it => st.src == some it.id &&
      (rightNow s.started it a.place).any (·.give)))
def hGv (g : Bool) : List Act := h0 ++ [give (pers 1) 20 S (.person 4) ⟨5, true, true, g⟩]
def toR7 : Act := lendT (pers 4) 30 (mid (pers 1) 20) (.reaction 7) ⟨5, true, true, false⟩

#guard ok (hGv true ++ [toR7]) && vs (hGv true ++ [toR7]) == [.taken, .taken, .taken] &&
  passOk (bT (hGv true)) (lineOf (hGv true)).state toR7
#guard ok (hGv false ++ [toR7]) &&
  (lineOf (hGv false)).answer Table.v5 (bT (hGv false)) toR7 == .judged (.refused .backed) &&
  !passOk (bT (hGv false)) (lineOf (hGv false)).state toR7

end Machine.LawsPairs.T4

/-! ## Run 4, stage 3, the second mend: a lend of a right to make lanes

The breaker's history (`BreakT.nonEscalation_false`): at `Reached.lean`'s base
after `giveMaker` and `hers`, person 4 lends her maker right to her agent 9
(`lendMaker`, law 55), and the base takes it. Part 4 now reads such a lend
through `lendsHerMakerRight`: it holds of that lend, and fails for a lend to
an agent made from person 5 and for a lend sent by person 5, both refused. -/

namespace Machine.LawsPairs.T5

open Machine Machine.Laws Machine.ReachedExamples

def hTa : List Arrival := [.base giveMaker, .base hers]
def wTa : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hTa
def lTa : Line := wTa.base.1
def bTa : BaseRecord := wTa.base.2
def aTa : Act := { lendMaker with stamp := { base := bTa.length } }
def aOther : Act := { aTa with starts := aTa.starts.map (fun s => { s with holder := .agent ⟨5, 9⟩ }) }
def aNot : Act := { aTa with sender := { aTa.sender with who := .person 5 } }
def makerOk (b : BaseRecord) (s : State) (a : Act) : Bool :=
  a.starts.all (fun st => !(st.kind == .lent && st.payload == .body .none) ||
    lendsHerMakerRight b s a st)

#guard d1.ok && Whole.pointsExist Table.v5 (Whole.begin d1 [5]) hTa &&
  lTa.answer Table.v5 bTa aTa == .judged .taken && voicesAtTheirDefaults lTa.state &&
  aTa.starts.any (fun st => st.kind == .lent && st.payload == .body .none) &&
  makerOk bTa lTa.state aTa
#guard lTa.answer Table.v5 bTa aOther == .judged (.refused .backed) && !makerOk bTa lTa.state aOther
#guard lTa.answer Table.v5 bTa aNot == .judged (.refused .code) && !makerOk bTa lTa.state aNot

/-! Run 4, stage 4, after neon (break 9): without `hers`, the base keeps agent
⟨4, 9⟩ for nobody, and the same lend is a lend to someone else's agent
(law 60): refused, and `lendsHerMakerRight` fails, though the agent's id is
made from person 4. -/
def hTn : List Arrival := [.base giveMaker]
def wTn : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hTn
def bTn : BaseRecord := wTn.base.2
def aTn : Act := { lendMaker with stamp := { base := bTn.length } }

#guard Whole.pointsExist Table.v5 (Whole.begin d1 [5]) hTn &&
  (policyFor bTn wTn.base.1.state aTn).agents == [] &&
  wTn.base.1.answer Table.v5 bTn aTn == .judged (.refused .backed) &&
  !makerOk bTn wTn.base.1.state aTn

end Machine.LawsPairs.T5

/-! ## Run 5: pairs on the core's fourth edition (K337, laws 24 and 53 at the
sixth pass)

From the empty machine and the base's first acts (`ReachedExamples.firstActs`,
road (b)), lane 5 is made at the base's newest point (4). Part 1, said again
(K337): person 1's owner act whose one start is sent under an id other than
the one the gate makes (`⟨lid 1 999, 0⟩`, run 4's history), on her voice for
the act as the record keeps it: taken; with no voice, or starting a voice of
its own, refused. Part 4 (law 24, D6): the owner gives to everyone, taken; a
person who holds a right with give gives to everyone, refused; a person gives
another from a give to everyone, taken with give and refused without. -/

namespace Machine.LawsPairs.T6

open Machine Machine.Laws Machine.ReachedExamples

def lid (p v : Nat) : ActId := .picked (.person p) 5 v
def lmid (p v : Nat) (i : Nat := 0) : Id := ⟨lid p v, i⟩
def S : Id := lmid 1 10 1
def OS : Id := lmid 1 10 2
def V : Id := lmid 1 60

def ownerAct (vs : List Id) : Act :=
  { id := lid 1 75, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := lmid 1 999 0, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨S, 1, 1⟩], T := 1, timer := some 5 }),
                 slot := some (0, 0), replaces := some OS }],
    standsOn := OS :: vs }

def vote (target : Act) : Act :=
  { id := lid 1 60, sender := pers 1, place := .fixed, stamp := { base := 4 },
    starts := [{ id := lmid 1 60, kind := .voice, holder := .person 1,
                 payload := .names (contentOf (Table.v5.idsOf target)) (some OS), src := some S,
                 hangs := true }], standsOn := [S] }

def withVoice : Act := { ownerAct [V] with starts := (ownerAct [V]).starts ++
  [{ id := lmid 1 75 1, kind := .voice, holder := .person 1,
     payload := .names (contentOf (Table.v5.idsOf (ownerAct []))) (some OS), src := some S,
     hangs := true }] }

def giveT (p v : Nat) (src : Id) (to : Party) (r : Right) : Act :=
  { id := lid p v, sender := pers p, place := .part r.part, stamp := { base := 4 },
    starts := [{ id := lmid p v, kind := .given, holder := to, payload := .body (.right r),
                 src := some src }], standsOn := [src] }

def run (h : List Act) : Line := laneE Table.v5 (h.map (.lane 5))
def ok (h : List Act) : Bool := okE Table.v5 (h.map (.lane 5))
def bOf (h : List Act) : BaseRecord := (wE Table.v5 (h.map (.lane 5))).base.2
def vs (h : List Act) : List Verdict := (run h).verdicts

def h0 : List Act := [mk5 (pers 1) 10 1 4]
def hV : List Act := h0 ++ [vote (ownerAct [V])]

/-- Part 1's first clause as restated, on the voices: each names the content
of the act as the record keeps it. -/
def namesKept (s : State) (a : Act) : Bool :=
  (citedVoices a s.started).all (fun v =>
    match v.payload with
    | .names c _ => c == contentOf (Table.v5.idsOf a)
    | _ => false)

-- the hypotheses hold together on a reached lane: reached, the next act at a
-- base point that exists, law 53's defaults, the act takes T and is taken
#guard ok hV && (judgingPoint Table.v5 (run hV).state (ownerAct [V])).base < (bOf hV).length &&
  voicesAtTheirDefaults (run hV).state && takesT (run hV).state (Table.v5.idsOf (ownerAct [V])) &&
  (run hV).answer Table.v5 (bOf hV) (ownerAct [V]) == .judged .taken
-- part 1 (K337): taken on her voice for the act as kept; the voice names the
-- kept content, not the content as sent (run 4's `_false`), and the act
-- starts no voice
#guard ok (hV ++ [ownerAct [V]]) && vs (hV ++ [ownerAct [V]]) == [.taken, .taken, .taken] &&
  namesKept (run hV).state (ownerAct [V]) &&
  (citedVoices (ownerAct [V]) (run hV).state.started).all (fun v =>
    match v.payload with
    | .names c _ => c != contentOf (ownerAct [V])
    | _ => false) &&
  (ownerAct [V]).starts.all (fun st => st.kind != .voice)
-- refused with no voice, and refused when it starts a voice of its own
#guard ok (h0 ++ [ownerAct []]) && vs (h0 ++ [ownerAct []]) == [.taken, .refused .backed]
#guard vs (h0 ++ [vote withVoice, withVoice]) == [.taken, .taken, .refused .backed] &&
  !withVoice.starts.all (fun st => st.kind != .voice)

-- part 4 (law 24, D6): only an owner gives to everyone, from her ownership
def gE (r : Right) : Act := giveT 1 20 S .everyone r
def eid : Id := lmid 1 20
#guard ok (h0 ++ [gE ⟨5, true, false, true⟩]) &&
  vs (h0 ++ [gE ⟨5, true, false, true⟩]) == [.taken, .taken] &&
  (run h0).state.started.any (fun it => it.id == S && it.kind == .ownership &&
    it.holder == .person 1)
#guard vs (h0 ++ [giveT 1 21 S (.person 4) ⟨5, true, false, true⟩,
    giveT 4 30 (lmid 1 21) .everyone ⟨5, true, false, true⟩]) ==
  [.taken, .taken, .refused .backed]
-- a person gives another from a give to everyone: the source is held by her
-- (`Item.heldBy`), not as its holder; with give taken, without it refused
def hE (g : Bool) : List Act := h0 ++ [gE ⟨5, true, false, g⟩]
def g49 : Act := giveT 4 31 eid (.person 9) ⟨5, true, false, false⟩
#guard ok (hE true ++ [g49]) && vs (hE true ++ [g49]) == [.taken, .taken, .taken] &&
  (run (hE true)).state.started.any (fun it => it.id == eid &&
    it.heldBy (.person 4) && it.holder != .person 4)
#guard vs (hE false ++ [g49]) == [.taken, .taken, .refused .backed]

end Machine.LawsPairs.T6

/-! ## Run 5, the second mend: part 1 reads `takesT` of the act as kept

The breaker's history (`Break5T.nonEscalation_false`, checked in Lean): the base
after `firstKey1`, and the first owner's seat act at deploy with its two starts
sent under ids other than the ones the gate makes, its owner state naming the
seat by the made id (`seat1`). The judge takes it with no voice (laws 16, 23);
as sent it took T, so part 1 asked voices that no line holds. Read as kept, it
takes no T and is outside part 1: the history no longer breaks the statement.
An owner act after the seat still takes T as kept (`T6` above). -/

namespace Machine.LawsPairs.T7

open Machine Machine.Laws Machine.ReachedExamples

def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) [.base firstKey1]
def l1 : Line := w1.base.1
def b1 : BaseRecord := w1.base.2

def seatRaw : Act :=
  { id := p1 2, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := b1.length - 1 },
    starts := [{ id := ⟨p1 2, 7⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨p1 2, 8⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

-- the hypotheses hold: reached, at its base point, law 53's defaults (no owner
-- state), and the act is taken
#guard Whole.pointsExist Table.v5 (Whole.empty Table.v5 [5]) [.base firstKey1] &&
  voicesAtTheirDefaults l1.state && (ownerState l1.state.started).isNone &&
  l1.answer Table.v5 b1 seatRaw == .judged .taken
-- as sent it took T (the break); as kept it does not, so part 1 asks nothing
#guard takesT l1.state seatRaw && !takesT l1.state (Table.v5.idsOf seatRaw)
-- the act as `seated1` sends it, ids as made, stamped at its point, reads the
-- same both ways
def seatMade : Act := { seated1 with stamp := { base := b1.length - 1 } }
#guard l1.answer Table.v5 b1 seatMade == .judged .taken && !takesT l1.state seatMade &&
  !takesT l1.state (Table.v5.idsOf seatMade)

end Machine.LawsPairs.T7

/-! ### Run 5, stage 4, after neon: W11 (neon's histories,
`proofs/.lake/scratch/neon-4/WeakTD.lean`), at lane 5 after the base's first
acts. Part 4's two new clauses, each as a `Bool` of a start and the item it
comes from, fail on neon's acts; the core refuses both. -/

namespace Machine.LawsPairs.T8N

open Machine Machine.Laws

def S5 : Id := ⟨.picked (.person 1) 5 10, 1⟩
def P1 := ReachedExamples.pers 1
def P4 := ReachedExamples.pers 4
def mkLane5 : Act := ReachedExamples.mk5 P1 10 1 4
def wL5 : Whole :=
  Whole.run Table.v5 (Whole.empty Table.v5 [5]) (ReachedExamples.firstActs ++ [.lane 5 mkLane5])
def bL5 : BaseRecord := wL5.base.2
def lL5 : Line := (wL5.lanes.line 5).getD ⟨{}, []⟩
#guard lL5.verdicts == [.taken]

/-- Part 4's new clauses, for every start a give or a lend of a right, with
the item it comes from: a give comes from what does not hang, whose right now
carries the right to give; what goes to everyone comes from her ownership. -/
def newClauses (s : State) (a : Act) : Bool :=
  a.starts.all (fun st =>
    (st.kind != .given && st.kind != .lent) ||
    st.src.all (fun g => (find s.started g).all (fun it =>
      (st.kind != .given ||
        (!it.hangs && (rightNow s.started it a.place).any (·.give))) &&
      (st.holder != .everyone || (it.kind == .ownership && it.holder == a.sender.who)))))

-- (a) owner 1 lends person 4 see and write on part 5, no right to give;
-- person 4 gives it to herself, `hangs = false`
def lendNoGive4 : Act :=
  { id := .picked (.person 1) 5 20, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 20, 0⟩, kind := .lent, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some S5, hangs := true }],
    standsOn := [S5] }
def srcL : Id := ⟨.picked (.person 1) 5 20, 0⟩
def p4SelfGiveFromLend : Act :=
  { id := .picked (.person 4) 5 21, sender := P4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 21, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some srcL,
                 hangs := false }],
    standsOn := [srcL] }
def lAfterLend : Line := lL5.step Table.v5 bL5 lendNoGive4
#guard lAfterLend.verdicts == [.taken, .taken]
#guard lAfterLend.answer Table.v5 bL5 p4SelfGiveFromLend == .judged (.refused .backed)
#guard !newClauses lAfterLend.state p4SelfGiveFromLend

-- (b) owner 1 gives person 4 see, write and give on part 5; person 4, no
-- owner, lends see on part 5 to everyone
def giveFull4 : Act :=
  { id := .picked (.person 1) 5 25, sender := P1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 1) 5 25, 0⟩, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨5, true, true, true⟩), src := some S5 }],
    standsOn := [S5] }
def srcG : Id := ⟨.picked (.person 1) 5 25, 0⟩
def p4LendEveryone : Act :=
  { id := .picked (.person 4) 5 26, sender := P4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 26, 0⟩, kind := .lent, holder := .everyone,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some srcG,
                 hangs := true }],
    standsOn := [srcG] }
def lAfterGive4 : Line := lL5.step Table.v5 bL5 giveFull4
#guard lAfterGive4.verdicts == [.taken, .taken]
#guard lAfterGive4.answer Table.v5 bL5 p4LendEveryone == .judged (.refused .backed)
#guard !newClauses lAfterGive4.state p4LendEveryone

-- the clauses hold of what the core takes: owner 1's give to person 4, and
-- person 4's give to person 6 from the give that carries the right to give
def p4GivesOn : Act :=
  { id := .picked (.person 4) 5 27, sender := P4, place := .part 5, stamp := { base := 4 },
    starts := [{ id := ⟨.picked (.person 4) 5 27, 0⟩, kind := .given, holder := .person 6,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some srcG }],
    standsOn := [srcG] }
#guard newClauses lL5.state giveFull4
#guard lAfterGive4.answer Table.v5 bL5 p4GivesOn == .judged .taken
#guard newClauses lAfterGive4.state p4GivesOn

end Machine.LawsPairs.T8N
