import Machine.Edition3Pairs
import Conform.Pairs

/-!
# Conform: the histories of `Edition3Pairs.lean` that are stated for `Table.v3`

`histories`: every history that a `#guard` of `Machine/Edition3Pairs.lean`
runs on `Table.v3` itself through `run` (by `verdicts`, `run`, `lineOf`,
`stateOf`, `maySee (stateOf …)`, `seenBy`, `bIsOut`, `x32Out`, `rB8Line` or
`world`), each with the base record and the first state it is run from. What
a line answers to an act after a history (`xAfter`, `(run …).answer`,
`(lineOf …).answer`) is the history with that act last; one act judged on a
state (`judge .v3 base s a`) is the history `(base, s, [a])`. A history is
named `e3-<def>`, then `e3-<def>-2`, … in the order the def runs them; a
history a def runs twice is listed once for it. A `run` whose base record was
read off the base's own line (`rKept.2`, `rUnkept.2`, `rB2Run.2`, `rB2Kept.2`)
is listed, with that record as its base.

`v5Histories`: the same, for the histories the guards run on `Table.v5`
(`verdicts .v5`, `stateOf5`, `rLine5`, `run .v5`), named `e3v5-<def>`, so the
harness can judge them under both tables.

Left out (`leftOut`): histories run on a variant of the table (`tCh`), the
base's own line (`runBase`, `base3`, `base5`, `rBv`, `x290After`, `rHandBase`;
so `k313` and `law60` under `.v5` too), which is not `run`; checks that run no
act (`contentOf`, `Policy.sameFor`, `takesT`, `standsOnHandOf`, `policyOf`,
`lineOf []`, `x32Out []`, `rBegun`); and the left-out section's
`#check_failure` items (`k270Red`, `k271bRed`) and `#guard !k309bRed`.
-/

namespace Conform.Edition3H

open Machine Machine.Pairs Machine.LawsPairs Machine.Edition3Pairs

def histories : List Conform.PairsV3.H := [
  -- K252
  ("e3-k252Red", b0, lane3, [x252Rule, x252WOnly, x252See, x252Row]),
  ("e3-k252Red-2", b0, lane3, [x252Rule, x252WOnly, x252Row]),
  ("e3-k252Twin", b0, lane3, [x252WOnly, x252See, x252Row]),
  -- K255
  ("e3-k255Red", x255Cap, lane3, [x255Give, x255Lend, x255Run, x255D]),
  ("e3-k255Red-2", x255Cap, x255St, [x255Run, x255D]),
  ("e3-k255Red-3", x255Cap, lane3, [x255Give, x255Lend, x255Run]),
  ("e3-k255Twin", x255CapAg, lane3, [x255Give, x255Lend, x255Run, x255D]),
  ("e3-k255Twin-2", x255CapAg, x255St, [x255Run, x255D]),
  -- K256 (its histories on `Table.v3`)
  ("e3-k256Guard", b0, lane3, hTwice),
  ("e3-k256Twin", b0, lane3, x256Add),
  -- K264
  ("e3-k264Guard", b0, lane3t, [challenge 360 1 101 2, row 501 (me 2) 5 102 1]),
  ("e3-k264Twin", b0, lane3t, [challenge 360 1 101 2, here 712 2 102]),
  ("e3-k264Twin-2", b0, lane3t, [challenge 360 1 101 2]),
  -- K265
  ("e3-k265Red", b0, lane3, [xGiveExactSee]),
  ("e3-k265Twin", b0, lane3, [g4]),
  ("e3-k265Twin-2", b0, lane3, [xGiveExactSee]),
  -- K267
  ("e3-k267Red", b0, lane3, x267Dead),
  ("e3-k267Twin", b0, lane3, [g1, g2, g3]),
  ("e3-k267Twin-2", b0, lane3, x267Dead),
  -- K268
  ("e3-k268Red", x255Cap, lane3, [x255Give, x255Lend, x255Run]),
  ("e3-k268Twin", x255CapAg, lane3, [x255Give, x255Lend, x255Run]),
  -- K270
  ("e3-k270Twin", b0, lane3,
    (List.range 20).map fun i => rowIn (Id.ofNat (600 + i)) (me 1) 5 101 (i + 2)),
  -- K271
  ("e3-k271Guard", b0, lane3, [aRow, x271Again]),
  ("e3-k271Twin", b0, lane3, [aRow, rowIn 600 (me 1) 5 101 2 4]),
  ("e3-k271Twin-2", b0, lane3, [aRow, aRow]),
  ("e3-k271bTwin", b0, lane3, [g1, up]),
  ("e3-k271bTwin-2", b0, lane3, [up]),
  -- K273
  ("e3-k273Red", b0, lane3, [limit2, install 330 7 5, release 332 (me 1) 101 7 5, install 331 8 5]),
  ("e3-k273Twin", b0, lane3, [limit2, install 330 7 5, install 331 8 5]),
  -- K276
  ("e3-k276Guard", b0, lane3, [x276Lend]),
  ("e3-k276Guard-2", b0, lane3, [x276Rel]),
  ("e3-k276Twin", b0, lane3, [install 330 7 5, release 332 (me 1) 101 7 5]),
  -- K277
  ("e3-k277Twin", b0, lane3, [limit2]),
  ("e3-k277bRed", b0, lane3, [g1, g2, x277Agent]),
  ("e3-k277bTwin", b0, lane3, [g1, g2, x277Agent]),
  -- K280
  ("e3-k280Red", b0, lane3, [x280Voice]),
  ("e3-k280Twin", b0, lane3, [voice 811 1 101 (cl []) (some 100), here 813 1 101]),
  -- K281
  ("e3-k281Red", b0, lane3,
    [g1, xNarrow 350 (me 1) 301 (.person 4) ⟨5, true, false, false⟩ [101],
     xNarrow 351 (me 4) 301 (.person 4) full [301], xActA]),
  ("e3-k281Twin", b0, lane3,
    [g1, xNarrow 351 (me 4) 301 (.person 4) ⟨5, false, true, false⟩ [301], xActA]),
  -- K282
  ("e3-k282Red", b0, lane3, [aRow, x252WOnly, row 503 (me 4) 5 305 2 (some 500)]),
  ("e3-k282Red-2", b0, lane3, [aRow, x252WOnly, row 503 (me 4) 5 305 2 (some 999)]),
  ("e3-k282Twin", b0, lane3, [aRow, g1, row 503 (me 4) 5 301 2 (some 500)]),
  -- K286
  ("e3-k286Red", b0, lane3, [x286r3, x286r7]),
  ("e3-k286Twin", b0, lane3, [rowIn 530 (me 1) 5 101 1, rowIn 531 (me 1) 5 101 2]),
  -- K287 (a state not reached)
  ("e3-k287Red", [{ pol0 with agents := [(9, 1)], maxLends := some 0 }], x287S, [x287L]),
  ("e3-k287Twin", [{ pol0 with agents := [(9, 1)], maxLends := some 1 }], x287S, [x287L]),
  -- K289
  ("e3-k289Red", [policyOf aBase3], aBase3, [x289Maker (.agent 9)]),
  ("e3-k289Twin", [policyOf aBase3], aBase3, [x289Maker (.person 1)]),
  -- K291
  ("e3-k291Red", b0, lane3, [x291Rel, x291Act]),
  ("e3-k291Twin", b0, lane3, [x291Rel, rowIn 530 (me 1) 5 101 2]),
  -- K293
  ("e3-k293aRed", b0, lane3, x293Lim ++ [x293Nar]),
  ("e3-k293aTwin", b0, lane3, x293Lim ++ [xActA]),
  ("e3-k293aTwin-2", b0, lane3, [g1, x293Nar]),
  ("e3-k293bRed", b0, aBase3, [x289Maker .system]),
  ("e3-k293bTwin", b0, aBase3, [x289Maker (.person 1)]),
  ("e3-k293cRed", b0, stateOf x293Closed, [x293VEnd]),
  ("e3-k293cTwin", b0, lane3, x293Closed),
  ("e3-k293cTwin-2", b0, lane3, [x293VEnd]),
  ("e3-k293dRed", x293BAg, aBase3, x293Hand ++ [x293LendHand]),
  ("e3-k293dTwin", x293BAg, aBase3, x293Hand),
  -- K294
  ("e3-k294Red", x294Base, {}, x294H ++ [lend 80 (agent 9) 77 (.person 3) full]),
  ("e3-k294Red-2", x294Base, {}, x294H ++ [endOf 81 (agent 9) (.part 5) [78] [77]]),
  ("e3-k294Twin", x294Base, {}, x294H),
  ("e3-k294Twin-2", x294Base, {}, x294H.take 3 ++ [lend 80 (agent 9) 77 (.person 3) full]),
  -- K295
  ("e3-k295Red", x294Base, {}, x295H ++ [x295Row 501 (some 500)]),
  ("e3-k295Twin", x294Base, {}, x295H),
  -- K305
  ("e3-k305Red", x305Base, x305S, [x305Up (.agent 1)]),
  ("e3-k305Twin", b0, lane3, [g1, g2, agentUp (.person 4)]),
  ("e3-k305Twin-2", x305Base, {}, [x305Make]),
  -- K306
  ("e3-k306Red", b0, lane3, xExfil ++ [xExfilAct]),
  ("e3-k306Twin", b0, lane3, xExfil.eraseIdx 3 ++ [xExfilAct]),
  -- K307
  ("e3-k307Red", b0, lane3, [g1, xNarrowToA, xActB]),
  ("e3-k307Twin", b0, lane3, [g1, xNarrowToA, xActA]),
  ("e3-k307bRed", x305Base, x305S, [x307Write []]),
  ("e3-k307bTwin", x305Base, x305S, [x307Write [777]]),
  -- K309
  ("e3-k309Red", x305Base, x305S, [x309Row777, x309On777]),
  ("e3-k309Twin", x305Base, x305S, [x309On777]),
  ("e3-k309bTwin", b0, x309Voices, [x309Timer [831, 832]]),
  -- K312
  ("e3-k312Red", [pol0], lane3s, [hereA, x312Key99]),
  ("e3-k312Twin", [pol0], lane3s, [hereA, hereA]),
  ("e3-k312Twin-2", [pol0], lane3s, [hereA, { hereA with starts := [] }]),
  -- ne32 (a state the machine starts from)
  ("e3-ne32Red", x32Base, x32S, [x32End]),
  ("e3-ne32Twin", x32Base, x32S, [x32Here]),
  -- Fifth pass, law 59
  ("e3-law59Red", b0, lane3, [x59GiveB, dRow]),
  ("e3-law59Red-2", b0, lane3, [x59GiveB, row 501 (me 4) 5 999 3]),
  ("e3-law59Red-3", b0, lane3, [x59GiveB, row 501 (me 4) 5 380 3]),
  ("e3-law59Twin", b0, lane3, [x59GiveB, g1, row 501 (me 4) 5 301 3]),
  -- read-fable-1, read-neon-1
  ("e3-readFable1Red", b0, lane3, [rJunk, aRow]),
  ("e3-readFable1Red-2", b0, lane3, [aRow]),
  ("e3-readFable1Red-3", b0, lane3, [rOutsider, here 712 1 101]),
  ("e3-readFable1Red-4", x305Base, {}, [rJunk, x305Make]),
  ("e3-readFable1Twin", b0, lane3, [aRow]),
  ("e3-readFable1Twin-2", b0, lane3, [aRow, rARow9]),
  -- read-neon-10
  ("e3-readNeon10Red", b0, lane3, [x286r3, x286r7, x286r7]),
  ("e3-readNeon10Twin", b0, lane3, [x286r3, x286r7]),
  ("e3-readNeon10Twin-2", b0, lane3, [x286r3, x286r3]),
  -- read-fable-3 (on the records the base's own line reached)
  ("e3-readFable3Red", rUnkept.2, {}, [rMake9 (rUnkept.2.length - 1)]),
  ("e3-readFable3Twin", rKept.2, {}, [rMake9 (rKept.2.length - 1)]),
  -- read-neon-2
  ("e3-readNeon2aRed", rB2Run.2, {},
    [(make 10 (agent 9) 4).atBasePoint rB2Run.2.length, rAgentRow rB2Run.2.length]),
  ("e3-readNeon2aTwin", rB2Kept.2, {},
    [(make 10 (agent 9) 4).atBasePoint rB2Kept.2.length, rAgentRow rB2Kept.2.length]),
  ("e3-readNeon2bTwin", [policyOf rB2bState], rB2bState, [x311Lend]),
  ("e3-readNeon2bRed", [policyOf rB2bState], rB2bState, [{ x311Lend with place := .part 5 }]),
  -- read-neon-4 (its history on `Table.v3`)
  ("e3-readNeon4Twin", b0, lane3, [voice 811 1 101 (cl []) (some 100)]),
  -- read-neon-6
  ("e3-readNeon6aRed", b0, lane3, [x252Rule, rProbeRule 344]),
  ("e3-readNeon6aRed-2", b0, lane3, [x252Rule, rProbeRule 999]),
  ("e3-readNeon6cRed", b0, lane3, [g1, rVoiceA, rRowOnVoice [301, 811]]),
  ("e3-readNeon6cRed-2", b0, lane3, [g1, rVoiceA, rRowOnVoice [811]]),
  ("e3-readNeon6cRed-3", b0, lane3, [g1, rVoiceA, rRowOnVoice [999]]),
  ("e3-readNeon6Twin", b0, lane3, [x252Rule, rProbeRule 344]),
  ("e3-readNeon6Twin-2", b0, lane3, [g1, rVoiceA, rRowOnVoice [301]]),
  -- read-neon-7
  ("e3-readNeon7Red", b0, lane3,
    [rGiveD0, rRel 0, rLendR1, rNarrowRel, rowIn 500 (me 1) 0 101 1 42, rExfilAct]),
  ("e3-readNeon7Red-2", b0, lane3,
    [rGiveD0, rRel (Covers.exact 0 (contentOf aRow).digest), rLendR1,
     rowIn 500 (me 1) 0 101 1 42, rExfilAct]),
  ("e3-readNeon7Twin", b0, lane3, [rGiveD0, rRel 0, rLendR1, rowIn 500 (me 1) 0 101 1 42, rExfilAct]),
  -- read-neon-8
  ("e3-readNeon8aRed", b0, rB8Lane rNoChallenge, [challenge 360 1 101 2, challenge 361 2 102 3]),
  ("e3-readNeon8Twin", b0, rB8Lane rNoChallenge, [challenge 360 1 101 2, challenge 361 2 102 3]),
  ("e3-readNeon8Twin-2", b0, rB8Lane FixedAct.all, [challenge 360 1 101 2, challenge 361 2 102 3]),
  -- read-neon-12
  ("e3-readNeon12Red", b0, stateOf ([g1] ++ x293Closed), [x293Nar]),
  ("e3-readNeon12Red-2", b0, stateOf x293Closed, [rVoiceEndMissing]),
  ("e3-readNeon12Red-3", b0, stateOf x293Closed, [rVoiceEmpty]),
  ("e3-readNeon12Twin", b0, stateOf [g1], [x293Nar]),
  ("e3-readNeon12Twin-2", b0, stateOf ([g1] ++ x293Closed),
    [voice 376 1 101 (endOf 377 (me 1) (.part 5) [301]) (some 100)]),
  -- read-neon-13
  ("e3-readNeon13Red", b0, lane3, [g1, rCrossNarrow 6]),
  ("e3-readNeon13Twin", b0, lane3, [g1, rCrossNarrow 5])
]

def v5Histories : List Conform.PairsV3.H := [
  -- Fifth pass, law 54
  ("e3v5-law54Red", b0, lane3, [aRow, x54B]),
  ("e3v5-law54bRed", b0, lane3, [aRow]),
  ("e3v5-law54bRed-2", b0, lane3, [aRow, aRow]),
  ("e3v5-law54Twin", b0, lane3, [aRow, aRow]),
  ("e3v5-law54Twin-2", b0, lane3, [aRow]),
  ("e3v5-law54Twin-3", b0, lane3, [aRow, rowIn 600 (me 2) 5 102 2 3]),
  -- read-neon-3 (its histories through `run`)
  ("e3v5-readNeon3Red", b0, lane3, [rGiveExact, rUseExact 999]),
  ("e3v5-readNeon3Twin", b0, lane3, [rGiveExact, rUseExact 501]),
  ("e3v5-readNeon3Twin-2", b0, lane3, [rGiveExact, rUseExact 502 2]),
  -- read-neon-4
  ("e3v5-readNeon4Red", b0, lane3, [voice 811 1 101 (cl []) (some 100)]),
  ("e3v5-readNeon4Twin", b0, lane3, [voice 811 1 101 (cl []) (some 100)]),
  ("e3v5-readNeon4Twin-2", b0, lane3,
    [voice 811 1 101 (cl []) (some 100), voice 811 1 101 (cl []) (some 100)])
]

def leftOut : List (String × String) := [
  ("k256Guard", "in part: hTwice on tCh, a variant of the table (challengesOwnership)"),
  ("k256Twin", "in part: x256Add on tCh, a variant of the table"),
  ("k263Red", "contentOf … digest: a check that runs no act"),
  ("k263Twin", "contentOf … digest: a check that runs no act"),
  ("k270Red", "#check_failure in the left-out section (C22): a term that does not elaborate"),
  ("k271bRed", "#check_failure in the left-out section (C21): a term that does not elaborate"),
  ("k275Red", "Policy.sameFor: a check that runs no act"),
  ("k275Twin", "Policy.sameFor: a check that runs no act"),
  ("k277Red", "hersToLearnAt on lineOf []: a read that runs no act"),
  ("k290Red", "x290After: runBase, the base's own line"),
  ("k290Twin", "x290After: runBase, the base's own line"),
  ("k296Red", "contentOf: a check that runs no act"),
  ("k296Twin", "contentOf: a check that runs no act"),
  ("k308Red", "takesT: a check that runs no act"),
  ("k308Twin", "takesT, and runBase on aBase3: the base's own line"),
  ("k309bRed", "#guard !k309bRed in the left-out section (row L1), on a state put in by hand"),
  ("k311Red", "standsOnHandOf and takesT on x311S, which runBase reached: no act run"),
  ("k311Twin", "base3: the base's own line; takesT: no act run"),
  ("k313Red", "runBase under Table.v5: the base's own line"),
  ("k313Twin", "base5 and runBase under Table.v5: the base's own line"),
  ("ne32Twin", "in part: x32Out [], a check of the first state that runs no act"),
  ("law60Red", "base5: runBase under Table.v5, the base's own line"),
  ("law60Twin", "base5: runBase under Table.v5, the base's own line"),
  ("readFable2Red", "rBv: runBase, the base's own line"),
  ("readFable2Twin", "rBv: runBase, the base's own line"),
  ("readFable3Red", "in part: rUnkept's verdicts and agents, runBase (the base's own line); " ++
    "its run on rUnkept.2 is e3-readFable3Red"),
  ("readNeon2aRed", "in part: what rB2Run.2's newest point holds, a read of runBase's record"),
  ("readNeon2aTwin", "in part: what rB2Kept.2's newest point holds, a read of runBase's record"),
  ("readNeon3Red", "in part: runBase under Table.v5 on aBase3, the base's own line"),
  ("readNeon3Twin", "in part: runBase under Table.v5 on aBase3, the base's own line"),
  ("readNeon6bRed", "rHandBase.1.answer: an answer of runBase's line, the base's own line"),
  ("readNeon6Twin", "in part: rHandBase.1.answer, the base's own line"),
  ("readNeon8bRed", "timedOut on rBegun true, a state put in by hand: no act run"),
  ("readNeon8Twin", "in part: timedOut on rBegun false, a state put in by hand: no act run"),
  ("readNeon9Red", "Policy.sameFor: a check that runs no act"),
  ("readNeon9Twin", "Policy.sameFor: a check that runs no act"),
  ("readNeon14Red", "policyOf a state put in by hand: no act run"),
  ("readNeon14Twin", "policyOf rKept.1.state: runBase, the base's own line"),
  ("readNeon15Red", "takesT on a state put in by hand: no act run"),
  ("readNeon15Twin", "takesT: a check that runs no act")
]

end Conform.Edition3H
