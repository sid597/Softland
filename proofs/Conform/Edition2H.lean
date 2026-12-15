import Machine.Edition2Pairs
import Conform.Pairs

/-!
# Conform: the histories of `Edition2Pairs.lean` that are stated for `Table.v3`

Every history that a `#guard` of `Machine/Edition2Pairs.lean` runs on
`Table.v3` itself through `run` (by `verdicts`, `run`, `replies`, `stateOf`,
`live`, `maySee (stateOf …)` or `bIsOut`), each with the base record and the
first state it is run from. A history is named `g-<def>`, then `g-<def>-2`, …
in the order the def runs them; a history a def runs twice is listed once for
it. `f027Twin` is `f005Twin`, and its histories are listed under its own name
too.

Left out (`leftOut`): histories run on a variant of the table (`f016Max`,
`f019Loose`, `tGive`), the base's own line (`base3`, `runBase`, `f019Base`,
`f023Points`), which is not `run`, and checks that run no history
(`readLayers`, `f122Cause`).
-/

namespace Conform.Edition2H

open Machine Machine.Pairs Machine.LawsPairs Machine.Edition2Pairs

def histories : List Conform.PairsV3.H := [
  -- F001
  ("g-f001Red", b0, lane3, [install 330 7 5, relA, fromAfar]),
  ("g-f001Twin", b0, lane3, hReact ++ [fired]),
  ("g-f001Twin-2", b0, lane3,
    hTwoParts ++ [release 332 (me 1) 101 7 5, react 543 7 aRow 6 331 1 [332]]),
  -- F002
  ("g-f002Red", b0, lane3t, f002H []),
  ("g-f002Twin", b0, lane3t, f002H [challenge 362 1 101 2]),
  ("g-f002Twin-2", b0, lane3t, f002Stays),
  -- F003
  ("g-f003Red", b0, lane3t, f003H ++ [f003Stale]),
  ("g-f003Red-2", b0, lane3t,
    f003H ++ [f003Stale, voice 831 1 101 (f003Close []) (some 110), f003Close [822, 831]]),
  ("g-f003Twin", b0, lane3t,
    f003H ++ [voice 822 2 102 (f003Close []) (some 110),
              voice 831 1 101 (f003Close []) (some 110), f003Close [822, 831]]),
  ("g-f003Twin-2", b0, lane3t, f003H ++ [voice 822 2 102 (f003Close []) (some 110)]),
  ("g-f003Twin-3", b0, lane3t, f003H),
  -- F004
  ("g-f004Guard", b0, {}, [make 10 (me 1) 1 true]),
  ("g-f004Guard-2", f004Base, {}, [make 10 { agent 9 with key := some 11 } 1 true]),
  ("g-f004Twin", b0, {}, [make 10 (me 1 7 (some 11)) 1 true]),
  ("g-f004Twin-2", f004Base, {}, [make 10 (agent 9) 1]),
  -- F005
  ("g-f005Red", b0, lane3, [limit2, f005LendW] ++ f005Four ++ [rowIn 600 (me 1) 5 101 9]),
  ("g-f005Red-2", b0, lane3, [limit2, f005LendW] ++ f005Four),
  ("g-f005Twin", b0, lane3, [limit2, f005GiveW] ++ f005Four ++ [rowIn 600 (me 1) 5 101 9]),
  ("g-f005Twin-2", b0, lane3, [limit2, f005GiveW] ++ f005Four),
  -- F006
  ("g-f006Red", b0, lane3, [f006LendSys, f006SysRow]),
  ("g-f006Twin", b0, lane3,
    [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, rowIn 500 (agent 9) 5 320 1]),
  -- F007 and F013
  ("g-f007Red", f007Cap0, lane3, [f007Voice]),
  ("g-f007Twin", f007Cap0, lane3, [g1]),
  ("g-f007Twin-2", f007Cap0, lane3, [voice 812 1 101 (cl []) (some 100)]),
  ("g-f007Twin-3", b0, lane3, [f007Voice]),
  ("g-f013Red", f007Cap0, lane3, [f007Voice]),
  ("g-f013Red-2", b0, lane3, [f007Voice]),
  ("g-f013Red-3", b0, lane3, [control 340 (me 1) 101 5 .limit (.num 0), f007Voice]),
  ("g-f013Twin", bNarrow, {}, [make 10 (me 4) 4]),
  ("g-f013Twin-2", bNarrow, {}, [make 10 (me 3) 3]),
  -- F009
  ("g-f009Red", b0, lane3, [g1, g2]),
  ("g-f009Twin", b0, lane3, [g1, g5, endOf 310 (me 4) (.part 5) [306] [301]]),
  ("g-f009Twin-2", b0, lane3,
    [g1, g5, endOf 309 (me 1) (.part 5) [301] [101], endOf 310 (me 4) (.part 5) [306]]),
  -- F010
  ("g-f010Red", b0, lane3, [f010GiveD6, aRow, f010Probe [500]]),
  ("g-f010Red-2", b0, lane3, [f010GiveD6, f010Probe [500]]),
  ("g-f010Red-3", b0, lane3,
    [f010GiveD6, f010Probe [], { rowIn 503 (me 4) 6 373 2 with standsOn := [373, 502] }]),
  ("g-f010Twin", b0, lane3, [f010GiveD6, aRow, f010Probe []]),
  ("g-f010Twin-2", b0, lane3, [f010GiveD6, f010Probe []]),
  -- F011
  ("g-f011Red", f011Cap2, lane3,
    [f011Give, f011Lend, rowIn 501 (me 5) 5 373 1, rowIn 502 (me 4) 5 372 2]),
  ("g-f011Red-2", f011Cap2, lane3,
    [f011Give, f011Lend] ++ [1, 2, 3].map (fun c => rowIn (Id.ofNat (500 + c)) (me 5) 5 373 c)),
  ("g-f011Twin", f011Cap2, lane3, [f011Give, f011Lend, rowIn 502 (me 4) 5 372 2]),
  ("g-f011Twin-2", f011Cap2, lane3,
    [f011Give, f011Lend, rowIn 502 (me 4) 5 372 2, rowIn 503 (me 4) 5 372 3]),
  -- F014
  ("g-f014Red", b0, lane3, [f014Give, f014Lend]),
  ("g-f014Twin", b0, lane3, [g1, g2]),
  ("g-f014RedOwn", f014Own, lane3, [f014Give, f014Lend]),
  ("g-f014RedOwn-2", [{ pol0 with agents := [(9, 3)] }], lane3, [f014Give, f014Lend]),
  -- F015
  ("g-f015Guard", b0, lane3,
    [g1, lend 316 (me 4) 301 (.agent 9) ⟨5, true, true, false⟩, release 334 (agent 9) 316 7 5]),
  ("g-f015Guard-2", b0, lane3,
    [{ relA with starts := relA.starts.map (fun st => { st with holder := .agent 9 }) }]),
  ("g-f015Twin", b0, lane3, [relA]),
  -- F016
  ("g-f016Twin", b0, lane3, hChain ++ [second, f016Third]),
  -- F017
  ("g-f017Red", b0, lane3, [g1, g5, endOf 310 (me 4) (.part 5) [306]]),
  ("g-f017Red-2", b0, lane3, [g1, g2, g3, endOf 310 (me 4) (.part 5) [303]]),
  ("g-f017Red-3", b0, lane3, [g1, g5, f010GiveD6, endOf 310 (me 4) (.part 5) [306] [373]]),
  ("g-f017Red-4", b0, lane3, [g1, g2, g3, f010GiveD6, endOf 310 (me 4) (.part 5) [303] [373]]),
  ("g-f017Twin", b0, lane3, [g1, g5, endOf 310 (me 4) (.part 5) [306] [301]]),
  ("g-f017Twin-2", b0, lane3, [g1, g2, g3, endOf 310 (me 4) (.part 5) [303] [301]]),
  ("g-f017Twin-3", b0, lane3, [dRow]),
  -- F019 (its one history on `Table.v3`)
  ("g-f019Twin", b0, lane3, [g1]),
  -- F020
  ("g-f020Red", b0, lane3t, [f020Ch, challenge 361 2 102 3]),
  ("g-f020Red-2", b0, lane3t,
    [voice 822 2 102 (cl []) (some 100), f020Ch, endOf 362 (me 2) .fixed [822] [102]]),
  ("g-f020Red-3", b0, lane3t,
    [f020Ch, voice 811 1 101 (f020Keep []) (some 100),
     voice 813 3 103 (f020Keep []) (some 100), f020Keep [811, 813]]),
  ("g-f020Red-4", b0, lane3t,
    [f020Ch, voice 811 1 101 (f003Close []) (some 100),
     voice 813 3 103 (f003Close []) (some 100), close 351 (me 2) none [811, 813]]),
  ("g-f020Twin", b0, lane3t, [f020Ch]),
  ("g-f020Twin-2", b0, lane3t, [f020Ch, rowIn 502 (me 2) 5 102 2]),
  ("g-f020Twin-3", b0, lane3t, [f020Ch, challenge 361 2 102 2]),
  ("g-f020Twin-4", b0, lane3t, [f020Ch, here 713 2 102]),
  -- F021
  ("g-f021Red", f021Base, {}, [make 10 (agent 9) 4, f021Row 9 [77] 0]),
  ("g-f021Red-2", f021Base, {}, [make 10 (agent 9) 4, f021Row 8 [77] 0]),
  ("g-f021Red-3", f021Base ++ [pol0], {}, [make 10 (agent 9) 4, f021Row 9 [77] 1]),
  ("g-f021Twin", bAgent, {}, [make 10 (agent 9) 4, rowIn 500 (me 4) 5 11 1]),
  ("g-f021Twin-2", bAgent, {}, [make 10 (agent 9) 4, f021Row 9 [] 0]),
  ("g-f021Twin-3", bAgent, {}, [make 10 (agent 9) 4]),
  -- F022
  ("g-f022Guard", b0, lane3, [f022Row 500 .hide, f022Row 501 .inherit]),
  ("g-f022Twin", b0, lane3, [f022Row 500 (.value 3)]),
  -- F024
  ("g-f024Red", b0, lane3t, f024H ++ [f003Close [821, 822]]),
  ("g-f024Red-2", b0, lane3t, f024H ++ [challenge 360 1 101 2, challenge 361 2 102 3]),
  ("g-f024Red-3", b0, lane3t, f024H ++ [endOf 362 (me 1) .fixed [821] [101]]),
  ("g-f024Red-4", b0, lane3t, f024H ++ [f024LendA, f024Lent 120]),
  ("g-f024Twin", b0, lane3t,
    [voice 821 1 101 (f003Close []) (some 100), voice 822 2 102 (f003Close []) (some 100),
     voice 811 1 101 (f003Keep []) (some 100), voice 813 3 103 (f003Keep []) (some 100),
     f003Keep [811, 813], f003Close [821, 822]]),
  ("g-f024Twin-2", b0, lane3t,
    [voice 821 1 101 (f003Close []) (some 100), endOf 362 (me 1) .fixed [821] [101]]),
  ("g-f024Twin-3", b0, lane3t, [f024LendA, f024Lent 100]),
  -- F025
  ("g-f025Red", b0, lane3, [f025Give, f025Exact]),
  ("g-f025Red-2", b0, lane3, [f025Give, rowIn 503 (me 4) 5 372 3]),
  ("g-f025Twin", b0, lane3,
    [give 372 (me 1) 101 (.person 4) ⟨5, false, true, false⟩, rowIn 502 (me 4) 5 372 2,
     rowIn 503 (me 4) 5 372 3]),
  -- F026
  ("g-f026Red", b0, lane3, [g1, f026Lend, f026Narrow]),
  ("g-f026Red-2", b0, lane3, [g1, f026Lend, f026Narrow, rowIn 502 (agent 9) 5 302 2]),
  ("g-f026Red-3", b0, lane3, [g1, f026Lend, f026Narrow, rowIn 503 (me 4) 5 301 3]),
  ("g-f026Red-4", b0, lane3, [g1, f026Lend, f026NarrowBy (me 5) []]),
  ("g-f026Red-5", b0, lane3, [g1, f026Lend, f026NarrowBy (agent 9) [302]]),
  ("g-f026Twin", b0, lane3, [g1, f026Lend, rowIn 502 (agent 9) 5 302 2]),
  ("g-f026Twin-2", b0, lane3, [g1, f026Lend]),
  ("g-f026Twin-3", b0, lane3, [g1, f026Lend, endOf 310 (me 1) (.part 5) [301] [101]]),
  -- F027
  ("g-f027Red", f014Own, lane3, f027H ++ [rowIn 600 (me 1) 5 101 9]),
  ("g-f027Red-2", f014Own, lane3, f027H),
  ("g-f027Twin", b0, lane3, [limit2, f005GiveW] ++ f005Four ++ [rowIn 600 (me 1) 5 101 9]),
  ("g-f027Twin-2", b0, lane3, [limit2, f005GiveW] ++ f005Four),
  -- F028
  ("g-f028Guard", b0, lane3, f028H ++ [close 351 (me 4) none [841, 842]]),
  ("g-f028Guard-2", b0, lane3,
    f028H ++ [close 351 (me 4) none [841, 842], close 352 (me 1) none [841, 842]]),
  ("g-f028Twin", b0, lane3, [voice 841 1 101 (cl []) (some 100), close 351 (me 4) none [841]]),
  -- F030
  ("g-f030Red", b0, lane3, f030Shut ++ f030Pass f030TimerOn),
  ("g-f030Twin", b0, lane3, f030Pass f030TimerOn),
  ("g-f030Twin-2", b0, lane3, f030Shut ++ f030Pass (raiseT 110)),
  ("g-f030Twin-3", b0, lane3, f030Shut ++ f030Pass f030TimerAndT),
  ("g-f030Twin-4", b0, lane3, f030Shut ++ f030Pass f030TimerAndSigns),
  ("g-f030Twin-5", b0, lane3t, f030Shut ++ f030Pass f030TimerOff),
  -- F110
  ("g-f110Red", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 6) 500]),
  ("g-f110Red-2", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 6) 999]),
  ("g-f110Red-3", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 6) 374]),
  ("g-f110Red-4", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 5) 500]),
  ("g-f110Red-5", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 5) 999]),
  ("g-f110Red-6", b0, lane3, [f010GiveD6, aRow, f110Hidden, f110End (.part 5) 374]),
  ("g-f110Twin", b0, lane3, [f010GiveD6, endOf 510 (me 4) (.part 6) [373] [373]]),
  -- F111
  ("g-f111Red", b0, lane3, [f010GiveD6, aRow, f111Probe]),
  ("g-f111Red-2", b0, lane3, [f010GiveD6, f111Probe]),
  ("g-f111Twin", b0, lane3, [f010GiveD6, aRow, rowIn 502 (me 4) 6 373 1]),
  ("g-f111Twin-2", b0, lane3, [f010GiveD6, rowIn 502 (me 4) 6 373 1]),
  ("g-f111Twin-3", b0, lane3, hReact ++ [fired]),
  ("g-f111Twin-4", b0, lane3, [install 330 7 5, fired]),
  -- F122
  ("g-f122Red", b0, lane3, [install 330 7 5, relA, f122Fired 0 540, f122Fired 2 541]),
  ("g-f122Twin", b0, lane3, [aRow, aRow, aRow']),
  ("g-f122Twin-2", b0, lane3, hReact ++ [fired, fired, { fired with ends := [330] }])
]

def leftOut : List (String × String) := [
  ("f008Red", "base3: the base's own line (runBase on aBase3), not run"),
  ("f008Twin", "base3: the base's own line"),
  ("f012Red", "base3: the base's own line"),
  ("f012Twin", "base3: the base's own line"),
  ("f014RedSet", "runBase and base3: the base's own line"),
  ("f008RedBorrow", "base3: the base's own line"),
  ("f016Guard", "run on f016Max 1, a variant of the table (maxCauses := 1)"),
  ("f018Red", "base3: the base's own line"),
  ("f018Twin", "base3: the base's own line"),
  ("f019Red", "f019Base on f019Loose: a variant of the table, and runBase"),
  ("f019Twin", "in part: runBase and base3 (the base's own line), and [g1] on tGive; " ++
    "its [g1] on Table.v3 is g-f019Twin"),
  ("f022Guard", "in part: readLayers, a check that runs no history"),
  ("f023Red", "f023Points: the base's own line (runBase)"),
  ("f023Twin", "f023Points and runBase: the base's own line"),
  ("f029Red", "base3: the base's own line"),
  ("f029Twin", "base3: the base's own line"),
  ("f122Red", "in part: f122Cause 0 != f122Cause 2, a check that runs no history")
]

end Conform.Edition2H
