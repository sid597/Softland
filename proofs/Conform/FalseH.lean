import Machine.Pairs
import Machine.LawsPairs.Fixtures
import Conform.Pairs

/-!
# Conform: the counterexamples of run 3's 39 `_false` theorems, as histories

Each `<Name>_false : ¬ Machine.Laws.<Name>` of run 3 (main tree,
`proofs/Machine/Proofs/Laws/*_Proofs*.lean`; the list is line 36 of
`run-3/lawscheck-report.md`) instantiates its statement at a base, a state and
acts. Here each is written as a `Conform.PairsV3.H` judged on `Table.v3`: the
base, the first state, then the acts, the act the statement judges last.

The fixtures that the proofs define in their own files are copied below, each
section under its own namespace, as run 3 wrote them against edition 2's core
(the worktree's `Machine/Core.lean`, `Machine/Pairs.lean` and
`Machine/LawsDefs.lean` are the same files as run 3's). Where a proof starts
from `stateOf h` or `(run … s h).state`, the history starts from the first
state and runs `h` first. A statement that compares two states, or the same
act with one id dropped, gives two histories, `-a` and `-b`.

`leftOut` names the statements whose counterexample is not such a history.
-/

namespace Conform.FalseH

open Machine Machine.Pairs Machine.LawsPairs

/-! ## A -/
namespace A
/-- `hereA` sent again under another key. -/
def hereA99 : Act := { hereA with sender := { hereA.sender with key := some 99 } }
end A

/-! ## B -/
namespace B
def sysVault (way : Nat) : Act :=
  { id := .picked .system 0 900, sender := ⟨.system, way, 0, none, false⟩, place := .person 5,
    starts := [{ id := 900, kind := .vault, holder := .person 5, payload := .body (.num 1) }] }
/-- The base's line after the owners pass `endWay`: its base and its state. -/
def wayLine := runBase .v3 aBase3 (passBase endWay)
def wayBase : BaseRecord := wayLine.2
def wayState : State := wayLine.1.state

def wOnly := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def ruleRows := control 344 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
def sW2 := stateOf [ruleRows, wOnly]
def itSee : Item :=
  { id := 777, kind := .given, holder := .person 4,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
def sW2See : State := { sW2 with started := sW2.started ++ [itSee] }
def a572 := rowIn 572 (me 4) 5 305 1 3

def relB : Item :=
  { id := 777, kind := .release, holder := .person 2,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 2 }
def sRel : State := { stateOf [g1] with started := (stateOf [g1]).started ++ [relB] }
def actRel := { rowIn 530 (me 1) 5 101 2 with standsOn := [101, 777] }

def relA := release 333 (me 1) 101 7 5
def rowA := rowIn 502 (me 1) 5 101 2

def r3 : Act := { rowIn 530 (me 1) 5 101 1 with id := .picked (.person 1) 3 530 }
def r7 : Act := { rowIn 531 (me 1) 5 101 2 with id := .picked (.person 1) 7 531 }
end B

/-! ## C -/
namespace C
def cyOS : Item :=
  { id := 10, kind := .ownerState, holder := .agent 7,
    payload := .body (.owners { seats := [{ id := 11, person := 1, weight := 1 }], T := 1 }),
    slot := some (0, 0), place := .fixed }
def cyX : Item :=
  { id := 20, kind := .lent, holder := .agent 7,
    payload := .body (.right { covers := .part 0, see := true, write := true, give := true }),
    hangs := true, src := some 20, place := .part 0 }
def cyIt : Item :=
  { id := 99, kind := .rule, holder := .system, payload := .body (.rule (.rowsAtMost 5)),
    slot := some (0, 0), place := .part 0 }
def cyS : State := { started := [cyOS, cyX] }
def cySIt : State := { cyS with started := cyS.started ++ [cyIt] }
def cyPol : Policy := { ways := [5], maxLends := some 4, makers := [(20, .agent 7, 1)] }
def cyA : Act :=
  { id := .picked (.agent 7) 0 0, sender := { who := .agent 7, verifier := 5 },
    place := .part 0, standsOn := [20],
    starts := [{ id := 40, kind := .lent, holder := .agent 7,
                 payload := .body (.right { covers := .part 0, see := true }),
                 src := some 20, hangs := true }] }
end C

/-! ## D -/
namespace D1
def nar : Act :=
  { id := own (me 4) 380, sender := me 4, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨5, true, false, false⟩), src := some 301 }] }
def hLim : List Act := [g1, control 340 (me 1) 101 5 .limit (.num 0)]
def bAg : BaseRecord := [{ pol0 with agents := [(9, 4)] }]
def lendHand : Act :=
  { id := own (me 4) 662, sender := me 4, place := .policy,
    starts := [{ id := 662, kind := .lent, holder := .agent 9,
                 payload := .body (.piece .globalRule), src := some 660, hangs := true }],
    standsOn := [660] }
def hHand : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [lendHand]
end D1

namespace D2
def sm : Start := { id := 641, kind := .maker, holder := .system, payload := .body .none }
def sysMaker : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1, starts := [sm], standsOn := [101] }
def sysS : Sender := { who := .system }
def sysMake (s : Sender) : Act :=
  { id := own s 10, sender := s, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 12, kind := .ownerState, holder := s.who,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def polSys (who : Party) : BaseRecord := [{ pol0 with makers := [(900, who, 4)] }]
def closeHist : List Act :=
  [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100), cl [351, 352]]
def endState : Act := endOf 372 (me 1) .fixed [100]
def vEnd : Act := voice 371 1 101 endState (some 100)
end D2

namespace D4
def agS : Sender := { (me 1) with who := .agent 7 }
def mkA : Act :=
  { id := own agS 10, sender := agS, place := .fixed,
    starts := [{ id := 10, kind := .lane, holder := .person 4, payload := .body .none },
               { id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
               { id := 12, kind := .ownerState, holder := agS.who,
                 payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def polA : BaseRecord := [{ pol0 with makers := [(5, .agent 7, 4)], signedIn := [4] }]
def made : State := (run .v3 polA {} [mkA]).state
def own5 : Item :=
  { id := 5, kind := .ownership, holder := .agent 7, payload := .body .none, place := .fixed }
def sX : State := { made with started := made.started ++ [own5], ended := [5] }
def chA : Act :=
  { id := own agS 20, sender := agS, place := .fixed,
    starts := [{ id := 20, kind := .challenge, holder := agS.who, payload := .body (.person 4) }],
    standsOn := [5] }
end D4

namespace HerAnswer
def own1 : Item := { id := 1, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed }
def os2 : OwnerState := { seats := [⟨1, 1, 1⟩], T := 1 }
def st2 : Item := { id := 2, kind := .ownerState, holder := .system, payload := .body (.owners os2), slot := some (0,0), place := .fixed }
def laneIt : Item := { id := 3, kind := .lane, holder := .system, payload := .body .none, place := .fixed }
def lent4 : Item := { id := 4, kind := .lent, holder := .agent 9, payload := .body .none, place := .fixed, src := some 1, hangs := true }
def ch5 : Item := { id := 5, kind := .challenge, holder := .person 2, payload := .body (.person 1), place := .fixed }
def st : State := { started := [own1, st2, laneIt, lent4, ch5] }
def base : BaseRecord := [{ ways := [0], signedIn := [1, 2] }]
def act : Act := { id := .picked (.person 1) 0 0, sender := { who := .person 1 }, place := .fixed, ends := [4], standsOn := [1] }
end HerAnswer

namespace SecondChallenge
def L : State := State.lane [⟨1, 1, 1⟩, ⟨2, 2, 1⟩] 0 3 4 none false
def sCh : Start := { id := 5, kind := .challenge, holder := .person 2, payload := .body (.person 1) }
def chq : Act := { id := .picked (.person 2) 0 0, sender := { who := .person 2 }, place := .fixed, starts := [sCh], standsOn := [2] }
def osN : OwnerState := { seats := [⟨10, 1, 1⟩, ⟨2, 2, 1⟩], T := 2 }
def sO : Start := { id := 10, kind := .ownership, holder := .person 1, payload := .body .none }
def sS : Start := { id := 11, kind := .ownerState, holder := .person 2, payload := .body (.owners osN), slot := some (0,0), replaces := some 3 }
def oa : Act := { id := .picked (.person 2) 0 1, sender := { who := .person 2 }, place := .fixed, starts := [sO, sS], ends := [1], standsOn := [3] }
def B : BaseRecord := [{ ways := [0], signedIn := [1, 2] }]
end SecondChallenge

namespace D6
def er (v : List Id) : Act := endOf 420 (agent 9) (.part 5) [401] (100 :: v)
def g2f : Act := lend 302 (me 4) 301 (.agent 9) full
def hist : List Act :=
  [g1, g2f, up, voice 421 1 101 (er []) (some 100), voice 422 2 102 (er []) (some 100),
   endOf 430 (me 1) .fixed [421]]
def s0 : State :=
  { lane3 with started := lane3.started.map (fun it =>
      if it.kind == .ownerState then { it with holder := .agent 9 } else it) }
def bs : BaseRecord := [{ pol0 with makers := [(421, .agent 9, 1)] }]
end D6

/-! ## E -/
namespace E
def full5 : Right := ⟨5, true, true, true⟩
def hDead : List Act := [g1, g2, g3, endOf 311 (me 4) (.part 5) [302] [301]]
def eActA : Act := rowIn 501 (me 4) 5 301 1 1
def eNarrowToA : Act :=
  { id := own (me 1) 380, sender := me 1, place := .part 5,
    starts := [{ id := 380, kind := .narrowing, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf eActA), true, true, false⟩),
                 src := some 301 }],
    standsOn := [101] }
def eGiveExactSee : Act :=
  { id := own (me 1) 381, sender := me 1, place := .part 5,
    starts := [{ id := 381, kind := .given, holder := .person 4,
                 payload := .body (.right ⟨Covers.act (contentOf eActA), true, false, false⟩),
                 src := some 101 }],
    standsOn := [101] }
def eDraftBase : BaseRecord := [{ ways := [7], signedIn := [1], makers := [(777, .agent 1, 1)] }]
def eAgentMakes : Act :=
  { id := .picked (.agent 1) 0 1, sender := { who := .agent 1, verifier := 7 }, place := .fixed,
    starts := [{ id := 1, kind := .lane, holder := .system, payload := .body .none },
               { id := 2, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 3, kind := .ownerState, holder := .agent 1,
                 payload := .body (.owners { seats := [⟨2, 1, 1⟩], T := 1 }),
                 slot := some (0, 0) }] }
def eDraftWrite (on : List Id) : Act :=
  { id := .picked (.agent 1) 0 9, sender := { who := .agent 1, verifier := 7 }, place := .part 0,
    starts := [{ id := 990, kind := .row, holder := .agent 1,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 777 }],
    standsOn := on }
def agentMaker1 : Act :=
  { id := own (me 1) 641, sender := me 1, place := .person 1,
    starts := [{ id := 641, kind := .maker, holder := .agent 9, payload := .body .none }],
    standsOn := [101] }
def dBase : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)] }]
def hD : List Act := [make 10 (agent 9) 4, lend 77 (me 4) 11 (.agent 9) full5,
  lend 78 (agent 9) 77 (.person 3) full5, endOf 79 (me 4) (.part 5) [77] [11]]
def aL : Act := lend 80 (agent 9) 77 (.person 3) full5
def aE : Act := endOf 81 (agent 9) (.part 5) [78] [77]
end E

/-! ## F -/
namespace F
def hS : List Act :=
  [voice 811 1 101 (cl []) (some 100) (some 11), voice 812 2 102 (cl []) (some 100) (some 12)]
def aS : Act := { cl [811, 812] with sender := {who := .system}, id := own {who := .system} 350 }

def dropA : Act := { endOf 701 (me 1 7 (some 11)) (.person 1) [91] with id := own (me 1) 701 }
def h2 : List Act :=
  [dropA, voice 684 2 102 (revokeB []) (some 100) (some 12),
   voice 683 3 103 (revokeB []) (some 100) (some 13)]
def L2 := runBase .v3 aBase3 h2
def a2 : Act := (revokeB [684, 683]).atBasePoint L2.2.length

def lendHand : Act :=
  { id := own (me 4) 671, sender := me 4, place := .policy,
    starts := [{ id := 671, kind := .lent, holder := .agent 9, payload := .body (.piece .globalRule),
                 src := some 660, hangs := true }],
    standsOn := [660] }
def agentIsHers (id : Id) (p : Nat) (n : AgentId) (s : Sender := me p) (at_ : Nat := p) : Act :=
  { id := own s id, sender := s, place := .person at_,
    starts := [{ id := id, kind := .agentOf, holder := .agent n, payload := .body .none }] }
def h3 : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [agentIsHers 670 4 9]
def L3 := runBase .v3 aBase3 h3
def a3 : Act := lendHand.atBasePoint L3.2.length
def L4 := runBase .v3 aBase3 (h3 ++ [lendHand])
def a4 : Act := (setRule 672 (Pairs.agent 9) [671]).atBasePoint L4.2.length

def vItem (i : Id) : Item :=
  { id := i, kind := .voice, holder := .person 1,
    payload := .names (contentOf (raiseT 110 [])) (some 100), src := some 101, hangs := true,
    place := .fixed }
def xG : Item :=
  { id := 557, kind := .given, holder := .person 2,
    payload := .body (.right ⟨0, true, false, false⟩), src := some 556, place := .part 0 }
def sX : State := { aBase3 with started := aBase3.started ++ [vItem 555, vItem 556, xG] }
def aX : Act :=
  { endOf 701 (me 1 7 (some 11)) (.part 0) [557] with id := own (me 1) 701, standsOn := [555, 556] }
def aXDropped : Act := { aX with standsOn := aX.standsOn.filter (· ≠ 556) }
def bX : BaseRecord := [policyOf sX]
end F

/-! ## G -/
namespace G
def gBase : BaseRecord := [{ pol0 with makers := [(77, .agent 9, 4)] }]
def gRow (id : Id) (r : Option Id) : Act :=
  { id := own (agent 9) id, sender := agent 9, place := .part 5,
    starts := [{ id := id, kind := .row, holder := .agent 9,
                 payload := .body (.row (.value 1)), slot := some (1, 1), src := some 77,
                 replaces := r }],
    standsOn := [77] }
def hG : List Act :=
  [make 10 (agent 9) 4, control 20 (me 4) 11 5 .rule (.rule (.stale .never)), gRow 500 none]
def aG : Act := gRow 501 (some 500)
end G

/-! ## H -/
namespace H
def relHist : List Act := [limit2, install 330 7 5, release 332 (me 1) 101 7 5]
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
end H

/-! ## I -/
namespace I
def hist1 : List Act := [g1, g2, lend 304 (me 1) 101 (.agent 9) full]
def rowC : Start :=
  { id := 410, kind := .row, holder := .agent 9,
    payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some 302 }
def holdC (p : Nat) : Start :=
  { id := 411, kind := .hold, holder := .person p, payload := .body .none, src := some 410 }
def agentUp2 (p : Nat) : Act :=
  { id := own (agent 9) 410, sender := agent 9, place := .part 5,
    starts := [rowC, holdC p], standsOn := [304, 302] }
end I

namespace I2
def g2f : Act := lend 302 (me 4) 301 (.agent 9) full
def er (v : List Id) : Act := endOf 420 (agent 9) (.part 5) [401] (100 :: v)
def hist : List Act :=
  [g1, g2f, up, voice 421 1 101 (er []) (some 100), voice 422 2 102 (er []) (some 100)]
def s0 : State := stateOf hist
/-- `s0` made a draft lane with A's voice 421 ended: hand-made, no history
reaches it from `lane3`. -/
def s : State :=
  { s0 with
    started := s0.started.map (fun it =>
      if it.kind == .ownerState then { it with holder := .agent 9 } else it),
    ended := 421 :: s0.ended }
def bs : BaseRecord := [{ pol0 with makers := [(421, .agent 9, 1)] }]
end I2

/-! ## T -/
namespace T
def agHand : Item :=
  { id := 660, kind := .hand, holder := .agent 9, payload := .body (.piece .globalRule),
    place := .policy }
/-- `aBase3` with that hand: a begun state no history reaches. -/
def agBase : State := { aBase3 with started := aBase3.started ++ [agHand] }
def agSet : Act :=
  { id := own (agent 9) 663, sender := agent 9, place := .policy,
    starts := [{ id := 663, kind := .globalRule, holder := .agent 9,
                 payload := .body (.rule (.valueAtMost 5)), slot := some (0, 0) }],
    standsOn := [660] }
def b3Ag : BaseRecord := [{ policyOf aBase3 with agents := [(9, 4)] }]
end T

/-! ## U -/
namespace U
def uCap2 : BaseRecord := [{ ways := [7], cap := some 2 }]
def uGive4 : Act := give 301 (me 1) 101 (.person 4) ⟨5, false, true, true⟩
def uLend9 : Act := lend 302 (me 4) 301 (.agent 9) ⟨5, false, true, false⟩
def uRunRow : Act := rowIn 501 (agent 9) 5 302 1 1
def uDRow : Act := rowIn 502 (me 4) 5 301 2 1
def uState : State := (run .v3 uCap2 lane3 [uGive4, uLend9]).state
end U

/-! ## The histories -/

def histories : List Conform.PairsV3.H := [
  -- A
  ("f-aResendChangesNothing", [pol0], lane3s, [hereA, A.hereA99]),
  -- B
  ("f-anActStandsOnlyOnRightsSheHolds", b0, B.sRel, [B.actRel]),
  ("f-aTakenWriteIsWithinTheLimitInForce", bCap, lane3, [B.relA, B.rowA]),
  ("f-aVerdictReadsHerStandingOnlyFromTheIdsItNames-a", b0, B.sW2, [B.a572]),
  ("f-aVerdictReadsHerStandingOnlyFromTheIdsItNames-b", b0, B.sW2See, [B.a572]),
  ("f-anActComesThroughALiveSignInWay", B.wayBase, B.wayState, [B.sysVault 99]),
  ("f-anIdIsMadeForItsLane", b0, lane3, [B.r3, B.r7]),
  -- C
  ("f-aStoredRuleCanOnlyRefuse-a", [C.cyPol], C.cyS, [C.cyA]),
  ("f-aStoredRuleCanOnlyRefuse-b", [C.cyPol], C.cySIt, [C.cyA]),
  -- D
  ("f-herAnswerStopsHerClock", HerAnswer.base, HerAnswer.st, [HerAnswer.act]),
  ("f-aSecondChallengeChangesNothing", SecondChallenge.B, SecondChallenge.L,
    [SecondChallenge.chq, SecondChallenge.oa]),
  ("f-aWellMadeStateStaysWellMade", D1.bAg, aBase3, D1.hHand),
  ("f-aLimitAppliesOnlyToWritesAndGives", b0, lane3, D1.hLim ++ [D1.nar]),
  ("f-anActThatTakesTPassesInOneWay", D6.bs, D6.s0, D6.hist ++ [D6.er [421, 422]]),
  ("f-whoMayMakeALaneIsThePolicys", D2.polSys .system, {}, [D2.sysMake D2.sysS]),
  ("f-aVoiceIsUsedUpByTheActItLetsThrough", b0, lane3,
    [voice 351 1 101 (cl []) (some 100), voice 352 2 102 (cl []) (some 100)]),
  ("f-onlyAnOwnerChallengesAnother", D4.polA, D4.sX, [D4.chA]),
  ("f-whatAClosedLaneTakes", b0, lane3, D2.closeHist ++ [D2.vEnd]),
  ("f-systemOwnsNothingAndWritesNoFact", b0, aBase3, [D2.sysMaker]),
  -- E
  ("f-aPermissionIsEndedByOneOfFour", E.dBase, {}, E.hD ++ [E.aE]),
  ("f-passingARightToAPersonNeedsTheRightToGive", E.dBase, {}, E.hD ++ [E.aL]),
  ("f-whoMaySee", b0, lane3, [E.eGiveExactSee]),
  ("f-agentsRunsAndReactionsOnlyBorrow", [policyOf aBase3], aBase3, [E.agentMaker1]),
  ("f-aPermissionIsSeenByTheSameFour", b0, lane3, E.hDead),
  ("f-aNarrowingKeepsTheIdAndCapsWhatWasLent", b0, lane3, [g1, E.eNarrowToA]),
  ("f-aWriteNeedsTheRightToWrite", E.eDraftBase, {}, [E.eAgentMakes, E.eDraftWrite []]),
  -- F
  ("f-everyKindSitsWhereTheTableSays", F.L3.2, F.L3.1.state, [F.a3]),
  ("f-anOwnerCountsOnce-a", F.bX, F.sX, [F.aX]),
  ("f-anOwnerCountsOnce-b", F.bX, F.sX, [F.aXDropped]),
  ("f-anActOnHerKeysIsSigned", F.L2.2, F.L2.1.state, [F.a2]),
  ("f-everyActOnTheFixedPathIsSigned", b0, lane3s, F.hS ++ [F.aS]),
  ("f-noRightReachesThePolicyOrAPersonsRecord", F.L4.2, F.L4.1.state, [F.a4]),
  -- G
  ("f-replacesNamesARowOfItsCellAndNeedsSee", G.gBase, {}, G.hG ++ [G.aG]),
  -- H
  ("f-oneCountAppliesToEveryParty", b0, lane3, H.relHist ++ [install 331 8 5]),
  ("f-storedCodeWritesOnlyWhereItsCauseSat", b0, lane3, H.hExfil ++ [H.exfilAct]),
  -- I
  ("f-aHoldIsMadeOnlyByUploading", b0, lane3, I.hist1 ++ [I.agentUp2 1]),
  ("f-bytesAndAVaultEntryAreErasedByTheirPersonOrByT", I2.bs, I2.s, [I2.er [421, 422]]),
  -- T
  ("f-nonEscalation", T.b3Ag, T.agBase, [T.agSet]),
  -- U
  ("f-nonInterference-a", U.uCap2, U.uState, [U.uDRow]),
  ("f-nonInterference-b", U.uCap2, U.uState, [U.uRunRow, U.uDRow]),
  ("f-nonInterferenceForNamesNotHidden-a", U.uCap2, U.uState, [U.uDRow]),
  ("f-nonInterferenceForNamesNotHidden-b", U.uCap2, U.uState, [U.uRunRow, U.uDRow])
]

def leftOut : List (String × String) := [
  ("aChainOfLendsHasAMaximum",
    "judged on a table variant (v3WithMaxChain 0), not Table.v3"),
  ("anAgentIsOnePersonsAgent",
    "the break is on the base's own line (runBase aBase3 twoClaims), not run")
]

end Conform.FalseH
