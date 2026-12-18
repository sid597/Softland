import Machine.Edition4Pairs
import Conform.Pairs

/-!
# Conform: the histories of `Edition4Pairs.lean`

`histories`: every history that a `#guard` of `Machine/Edition4Pairs.lean`
(namespaces `Machine.Edition4Pairs`, `AfterRead.Fable`, `AfterRead.Neon`) runs
on `Table.v3` itself through `run` (by `verdicts`, `run`, `seenBy`,
`seenByParty`, `record`, or a read of the state it reaches), each with the
base record and the first state it is run from. What a line answers to an act
after a history (`Line.step`) is the history with that act last. A history is
named `e4-<def>`, then `e4-<def>-2`, … in the order the def runs them; a
history a def runs twice is listed once for it.

`v5Histories`: the same, for the histories the guards run on `Table.v5`
(`verdicts .v5`, `run .v5`, `Line.step .v5`), named `e4v5-<def>`. A `run`
whose base record was read off the base's own line (`AfterRead.Neon.bReached`)
is listed with that record as its base.

`baseHistories`: the histories the guards run on the base's own line through
`runBase` from a state whose `line` is `.base` (`emptyBase`, `{ line := .base }`,
`AfterRead.Neon.base2`), written `(e4b-<def>, [], s, h)`. Every such guard
runs them under `Table.v5` (`rb`, `rbv`, `runBase .v5`); the file writes each
id as the gate makes it, so that the two tables read the same ids, and the
harness runs them through `runBase .v3`.

Left out (`leftOut`): `runBase` from a state whose line is not `.base`
(`State.base3` leaves it `.notSaid`: `oldWithWay`, `m5Base`); checks that run
no act (`inBase`, `contentOf`, `startBacked`, `openOf`, `takesT`); a clock put
in by hand (`timedOut` at time 20); and `#guard !readNeon13TakesTRed`.

`grep -c '#guard'` counts 79 lines in `Edition4Pairs.lean`; one is the doc
comment of read-neon-13 ("kept as `#guard !`"), so there are 78 guards.
-/

namespace Conform.Edition4H

open Machine Machine.Pairs Machine.LawsPairs Machine.Edition4Pairs

def histories : List Conform.PairsV3.H := [
  -- K318
  ("e4-k318Red", bAg, lane3, [g1, k318Lend, k318Up (.person 1)]),
  ("e4-k318Red-2", bAg, lane3, [g1, k318Lend, k318Up (.person 4)]),
  ("e4-k318Twin", bAg4, lane3,
    [g1, lend 302 (me 4) 301 (.agent ⟨4, 9⟩) ⟨5, false, true, false⟩,
     upload 520 521 (agent ⟨4, 9⟩) 5 302 (.person 4)]),
  -- K341
  ("e4-k341Red", b0, lane3, closeH ++ [voice 813 1 101 k341Row (some 100)]),
  ("e4-k341Twin", b0, lane3, closeH ++ [k341Row]),
  ("e4-k341Twin-2", b0, lane3, closeH ++ [voice 813 1 101 (here 814 1 101) (some 100)]),
  -- K321
  ("e4-k321Red", b0, lane3, [g1] ++ closeH ++ [k321Nar]),
  ("e4-k321Twin", b0, lane3, [g1, k321Nar]),
  ("e4-k321Twin-2", b0, lane3,
    [g1] ++ closeH ++ [give 310 (me 4) 301 (.person 2) ⟨5, true, false, false⟩]),
  -- K348
  ("e4-k348Red", b0, lane3, [k348With]),
  ("e4-k348Twin", b0, lane3, [k348Row]),
  -- Line 7
  ("e4-line7Red", b0, lane3, [g1, give 310 (me 4) 301 .everyone ⟨5, true, false, false⟩]),
  ("e4-line7Red-2", b0, lane3, [give 310 (me 1) 101 .everyone ⟨5, true, false, false⟩]),
  ("e4-line7Twin", b0, lane3, [g1, give 310 (me 4) 301 (.person 2) ⟨5, true, false, false⟩]),
  -- K334
  ("e4-k334Red", b0, lane3,
    [limit2, k334Give 301, k334End 311 301, k334Give 302, k334End 312 302, k334Give 303]),
  ("e4-k334Twin", b0, lane3, [limit2, k334Give 301, k334Give 302, k334Give 303]),
  -- K338
  ("e4-k338Red", b0, lane3, [k338W, k338S, k338R1, k338End]),
  ("e4-k338Twin", b0, lane3, [k338W, k338R1, k338End]),
  -- K340
  ("e4-k340Red", b0, lane3, [g1, k340Lim, upload 520 521 (me 4) 5 301]),
  ("e4-k340Twin", b0, lane3, [g1, k340Lim, rowIn 520 (me 4) 5 301 1, rowIn 522 (me 4) 5 301 2]),
  -- D12 (m5RLine)
  ("e4-d12Red", b0, lane3, [g1, m5LendR, m5Cause, m5React]),
  ("e4-d12Twin", b0, lane3, [g1, m5LendR, m5Cause, m5React]),
  -- D14 (m5After, m5Hers; a state the machine starts from)
  ("e4-d14Red", b0, m5VlLane, [challenge 360 2 102 1, m5AgentVoice]),
  ("e4-d14Twin", b0, m5VlLane, [challenge 360 2 102 1, here 361 1 101]),
  -- read-fable-3 (hidden, missing)
  ("e4-readFable3Red", b0, lane3,
    [AfterRead.Fable.r1, voice 811 1 101 (AfterRead.Fable.hidEnd 501 []) (some 100),
     AfterRead.Fable.hidEnd 501 [811]]),
  ("e4-readFable3Red-2", b0, lane3,
    [AfterRead.Fable.r1, voice 811 1 101 (AfterRead.Fable.hidEnd 777 []) (some 100),
     AfterRead.Fable.hidEnd 777 [811]]),
  ("e4-readFable3Twin", b0, lane3, [AfterRead.Fable.r1, AfterRead.Fable.hidEnd 501 []]),
  ("e4-readFable3Twin-2", b0, lane3, [AfterRead.Fable.r1, AfterRead.Fable.hidEnd 777 []]),
  -- read-fable-4 (lEv [], lEv [limit2])
  ("e4-readFable4Red", b0, lane3,
    [AfterRead.Fable.gEv, AfterRead.Fable.cause1, AfterRead.Fable.reactEv 1 530 2,
     AfterRead.Fable.reactEv 2 531 3, AfterRead.Fable.reactEv 3 532 4]),
  ("e4-readFable4Red-2", b0, lane3,
    [limit2, AfterRead.Fable.gEv, AfterRead.Fable.cause1, AfterRead.Fable.reactEv 1 530 2,
     AfterRead.Fable.reactEv 2 531 3, AfterRead.Fable.reactEv 3 532 4]),
  ("e4-readFable4Twin", b0, lane3, [AfterRead.Fable.gEv, row 521 (me 2) 5 310 1])
]

def baseHistories : List Conform.PairsV3.H := [
  -- Road (b) (`rb`, `rbv`: `runBase .v5 emptyBase`)
  ("e4b-roadB1Red", [], emptyBase, first2),
  ("e4b-roadB3Red", [], emptyBase, first2 ++ [keyAct (dep 2) 2 95 21]),
  ("e4b-roadB3bRed", [], emptyBase, first2 ++
    [{ wayAct { who := .agent ⟨1, 9⟩, deploy := true } [] with
        starts := [{ id := mk { who := .agent ⟨1, 9⟩ } 665, kind := .signInWay,
                     holder := .agent ⟨1, 9⟩, payload := .body (.num 7) }] }]),
  ("e4b-roadB4Red", [], emptyBase, withWay ++ [keyAct (dep 1 (some 11)) 1 93 12]),
  ("e4b-roadB4Red-2", [], emptyBase, wayGone ++ [keyAct (dep 1 (some 11)) 1 93 12]),
  ("e4b-roadB4Red-3", [], emptyBase, wayGone),
  ("e4b-roadB4Twin", [], emptyBase, withWay),
  ("e4b-roadB4Twin-2", [], emptyBase, withWay ++ [keyAct (me 1 7 (some 11)) 1 93 12]),
  ("e4b-roadB5Guard", [], emptyBase, [seatAct { who := .system }]),
  ("e4b-roadB5Guard-2", [], emptyBase, [keyAct { who := .system } 1 91 11]),
  ("e4b-roadB5Red", [], emptyBase, [seatAct { who := .system, deploy := true }]),
  ("e4b-roadB5Red-2", [], emptyBase, first2),
  ("e4b-roadB5Twin", [], emptyBase, first2),
  -- read-neon-1, read-neon-2 (`runBase .v5 base2`)
  ("e4b-readNeon5_d9_handHijack", [], AfterRead.Neon.base2,
    [AfterRead.Neon.d9V1, AfterRead.Neon.d9V2, AfterRead.Neon.d9Steal]),
  ("e4b-readNeon5_d9_recipientLockedOut", [], AfterRead.Neon.base2,
    [AfterRead.Neon.d9HV1, AfterRead.Neon.d9HV2, AfterRead.Neon.d9Hand4By4]),
  ("e4b-readNeon12Twin", [], AfterRead.Neon.base2,
    [AfterRead.Neon.d9HV1, AfterRead.Neon.d9HV2,
     AfterRead.Neon.handTo (AfterRead.Neon.me 2) 514 (.person 4) .cap
       [AfterRead.Neon.mid (.person 1) 0 511, AfterRead.Neon.mid (.person 2) 0 512]]),
  -- read-neon-4 (the base's line that `bReached` is read off)
  ("e4b-readNeon5_d11_nonInterference", [], ({ line := .base } : State),
    [AfterRead.Neon.fk1, AfterRead.Neon.s1, AfterRead.Neon.vw7,
     AfterRead.Neon.w7 [⟨AfterRead.Neon.p1 3, 0⟩], AfterRead.Neon.door 1 5,
     AfterRead.Neon.door 2 6, AfterRead.Neon.door 4 7]),
  ("e4b-readNeon4Twin", [], ({ line := .base } : State),
    [AfterRead.Neon.fk1, AfterRead.Neon.s1, AfterRead.Neon.vw7,
     AfterRead.Neon.w7 [⟨AfterRead.Neon.p1 3, 0⟩], AfterRead.Neon.door 1 5,
     AfterRead.Neon.door 2 6, AfterRead.Neon.door 4 7]),
  -- read-neon-11 (`runBase .v5 base2`)
  ("e4b-readNeon5_d13_deadAndUnrelatedVoiceLeak", [], AfterRead.Neon.base2,
    [AfterRead.Neon.d13HV1, AfterRead.Neon.d13HV2, AfterRead.Neon.d13Hand4,
     AfterRead.Neon.d13UnrelV, AfterRead.Neon.d13Probe]),
  ("e4b-readNeon5_d13_deadAndUnrelatedVoiceLeak-2", [], AfterRead.Neon.base2,
    [AfterRead.Neon.d13UnrelV, AfterRead.Neon.d13Probe])
]

def v5Histories : List Conform.PairsV3.H := [
  -- Road (b), 2
  ("e4v5-roadB2Red", [({} : Policy)], lane3, [{ rowIn 520 (me 1) 5 101 1 with sender := dep 1 }]),
  ("e4v5-roadB2Twin", b0, lane3, [rowIn 520 (me 1) 5 101 1]),
  -- A cover of one exact act is used up
  ("e4v5-coverUsedRed", b0, lane3, [xCover, coverRow 501, coverRow 502]),
  ("e4v5-coverUsedTwin", b0, lane3, [xCover, coverRow 501]),
  ("e4v5-coverUsedTwin-2", b0, lane3,
    [gW, coverRow 501 (mk (me 1) 301), coverRow 502 (mk (me 1) 301)]),
  -- read-fable-1
  ("e4v5-readFable1LendRed", AfterRead.Fable.bAg4, lane3,
    [AfterRead.Fable.coverAg AfterRead.Fable.exactAg, AfterRead.Fable.lendAg AfterRead.Fable.exactAg,
     AfterRead.Fable.agRow 501]),
  ("e4v5-readFable1LendTwin", AfterRead.Fable.bAg4, lane3,
    [AfterRead.Fable.coverAg AfterRead.Fable.partW, AfterRead.Fable.lendAg AfterRead.Fable.partW,
     AfterRead.Fable.agRow 501]),
  ("e4v5-readFable1LendTwin-2", AfterRead.Fable.bAg4, lane3,
    [AfterRead.Fable.coverAg AfterRead.Fable.partW, AfterRead.Fable.lendAg AfterRead.Fable.partW]),
  ("e4v5-readFable1GiveRed", b0, lane3,
    [AfterRead.Fable.coverAg (AfterRead.Fable.exact4 true), AfterRead.Fable.giveOn,
     AfterRead.Fable.coverRow 501]),
  ("e4v5-readFable1GiveTwin", b0, lane3,
    [AfterRead.Fable.coverAg (AfterRead.Fable.exact4 true), AfterRead.Fable.coverRow 501]),
  ("e4v5-readFable1GiveTwin-2", b0, lane3,
    [AfterRead.Fable.coverAg (AfterRead.Fable.exact4 true), AfterRead.Fable.coverRow 501,
     AfterRead.Fable.coverRow 502]),
  -- read-fable-2
  ("e4v5-readFable2Red", b0, lane3, [AfterRead.Fable.rowHeld .system]),
  ("e4v5-readFable2Red-2", b0, lane3, [AfterRead.Fable.rowHeld (.person 9)]),
  ("e4v5-readFable2Red-3", b0, lane3,
    [AfterRead.Fable.coverAg (AfterRead.Fable.exact4 false), AfterRead.Fable.coverRowSys]),
  ("e4v5-readFable2Twin", b0, lane3, [AfterRead.Fable.rowHeld (.person 1)]),
  ("e4v5-readFable2Twin-2", b0, lane3, [AfterRead.Fable.rowHeld .everyone]),
  -- read-neon-2 (its run on a lane)
  ("e4v5-readNeon5_d9_recipientLockedOut", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d9OaV1, AfterRead.Neon.d9OaV2,
     AfterRead.Neon.d9Add4 (AfterRead.Neon.me 4) 523 AfterRead.Neon.d9OaVs]),
  -- read-neon-3
  ("e4v5-readNeon5_d9_k347RowHolder", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d9Row9]),
  ("e4v5-readNeon5_d9_k347RowHolder-2", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d9RowSys]),
  ("e4v5-readNeon3Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.rowAct (AfterRead.Neon.me 1) 5 532 5 3 101 1]),
  -- read-neon-4 (on the record the base's own line reached)
  ("e4v5-readNeon5_d11_nonInterference", AfterRead.Neon.bReached, ({ line := .lane 5 } : State),
    [AfterRead.Neon.mkLane5, AfterRead.Neon.niGive4, AfterRead.Neon.niGive2,
     AfterRead.Neon.niLim1, AfterRead.Neon.niP4R1, AfterRead.Neon.niP4R2]),
  ("e4v5-readNeon5_d11_nonInterference-2", AfterRead.Neon.bReached, ({ line := .lane 5 } : State),
    [AfterRead.Neon.mkLane5, AfterRead.Neon.niGive4, AfterRead.Neon.niGive2,
     AfterRead.Neon.niLim1, AfterRead.Neon.niP4R1, AfterRead.Neon.niP2Hid, AfterRead.Neon.niP4R2]),
  ("e4v5-readNeon4Twin", AfterRead.Neon.bReached, ({ line := .lane 5 } : State),
    [AfterRead.Neon.mkLane5, AfterRead.Neon.niGive4, AfterRead.Neon.niGive2,
     AfterRead.Neon.niLim1, AfterRead.Neon.niP4R1, AfterRead.Neon.niP4R2]),
  -- read-neon-5
  ("e4v5-readNeon5_d11_unlimitedCellWrites", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d11Give4, AfterRead.Neon.d11Lim2,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 601 5 1 AfterRead.Neon.d11G4Id 1,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 602 5 1 AfterRead.Neon.d11G4Id 2,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 603 5 1 AfterRead.Neon.d11G4Id 3]),
  ("e4v5-readNeon5Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d11Give4, AfterRead.Neon.d11Lim2,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 601 5 1 AfterRead.Neon.d11G4Id 1,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 602 5 2 AfterRead.Neon.d11G4Id 2]),
  -- read-neon-6
  ("e4v5-readNeon5_d6_agentGiveFromEveryone", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll, AfterRead.Neon.d6AgGive]),
  ("e4v5-readNeon5_d6_giverFromEveryoneCannotEnd", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll, AfterRead.Neon.d6P4Give]),
  ("e4v5-readNeon5_d6_giverFromEveryoneCannotEnd-2", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll, AfterRead.Neon.d6P4Give, AfterRead.Neon.d6P4End]),
  ("e4v5-readNeon6Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll, AfterRead.Neon.d6P4Give]),
  -- read-neon-7
  ("e4v5-readNeon5_d6_agentWritesOnEveryone", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveW,
     AfterRead.Neon.rowAct (AfterRead.Neon.ag 4 9) 5 551 5 1 AfterRead.Neon.d6WId 1]),
  ("e4v5-readNeon5_d6_reactionLimitDodge", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveW, AfterRead.Neon.d6Give4, AfterRead.Neon.d6LendRx,
     AfterRead.Neon.d6Lim1, AfterRead.Neon.d6Cause3, AfterRead.Neon.d6RxDodge]),
  ("e4v5-readNeon5_d6_reactionSharedPool", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveW, AfterRead.Neon.d6Lim1, AfterRead.Neon.d6Cause3,
     AfterRead.Neon.d6Rx1, AfterRead.Neon.d6Rx2]),
  ("e4v5-readNeon7Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveW,
     AfterRead.Neon.rowAct (AfterRead.Neon.me 4) 5 556 5 1 AfterRead.Neon.d6WId 1]),
  -- read-neon-8
  ("e4v5-readNeon5_d6_cannotNarrowEveryone", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll, AfterRead.Neon.d6Nar]),
  ("e4v5-readNeon8Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d6GiveAll,
     AfterRead.Neon.endAct (AfterRead.Neon.me 1) 5 561 (.part 5) [AfterRead.Neon.d6AllId] [101]]),
  -- read-neon-9
  ("e4v5-readNeon5_d7_lendAndNarrowKillExactCover", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d7GiveForAg, AfterRead.Neon.d7LendAg,
     AfterRead.Neon.d7Row (AfterRead.Neon.ag 4 9) 572 AfterRead.Neon.d7LendId]),
  ("e4v5-readNeon5_d7_lendAndNarrowKillExactCover-2", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d7GiveSelf, AfterRead.Neon.d7NarSelf,
     AfterRead.Neon.d7Row (AfterRead.Neon.me 4) 574 AfterRead.Neon.d7ExId]),
  ("e4v5-readNeon9Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d7GiveSelf, AfterRead.Neon.d7Row (AfterRead.Neon.me 4) 574 AfterRead.Neon.d7ExId,
     AfterRead.Neon.d7Row (AfterRead.Neon.me 4) 575 AfterRead.Neon.d7ExId]),
  -- read-neon-10
  ("e4v5-readNeon5_d7_narrowedParentNotEnded", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d7GiveP, AfterRead.Neon.d7L1, AfterRead.Neon.d7NarP,
     AfterRead.Neon.d7Row (AfterRead.Neon.ag 4 9) 584 AfterRead.Neon.d7L1Id]),
  ("e4v5-readNeon10Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d7GiveP, AfterRead.Neon.d7L1, AfterRead.Neon.d7NarP,
     AfterRead.Neon.d7Row (AfterRead.Neon.ag 4 9) 584 AfterRead.Neon.d7L1Id]),
  -- read-neon-11
  ("e4v5-readNeon5_d13_voiceLeaksHiddenItems", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d13Upload, AfterRead.Neon.d13OneVoice,
     AfterRead.Neon.d13EndHold [AfterRead.Neon.d13V1Id]]),
  ("e4v5-readNeon5_d13_voiceLeaksHiddenItems-2", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d13OneVoice, AfterRead.Neon.d13EndHold [AfterRead.Neon.d13V1Id]]),
  ("e4v5-readNeon5_d13_deadAndUnrelatedVoiceLeak", AfterRead.Neon.b0, AfterRead.Neon.d13Base1,
    [AfterRead.Neon.d13Upload, AfterRead.Neon.d13OneVoice, AfterRead.Neon.d13VOs1,
     AfterRead.Neon.d13Os1, AfterRead.Neon.d13EndHold [AfterRead.Neon.d13V1Id]]),
  ("e4v5-readNeon5_d13_deadAndUnrelatedVoiceLeak-2", AfterRead.Neon.b0, AfterRead.Neon.d13Base1,
    [AfterRead.Neon.d13OneVoice, AfterRead.Neon.d13VOs1, AfterRead.Neon.d13Os1,
     AfterRead.Neon.d13EndHold [AfterRead.Neon.d13V1Id]]),
  ("e4v5-readNeon11Twin", AfterRead.Neon.b0, AfterRead.Neon.lane3,
    [AfterRead.Neon.d13Upload, AfterRead.Neon.d13EndHold []])
]

def leftOut : List (String × String) := [
  ("roadB0Red", "inBase on emptyBase: a check that runs no act"),
  ("roadB0Twin", "inBase on oldStart and lane3: a check that runs no act"),
  ("roadB1Twin", "runBase .v5 from oldWithWay: State.base3 leaves line .notSaid, not the base's line"),
  ("roadB3Twin", "runBase .v5 from oldWithWay: State.base3 leaves line .notSaid, not the base's line"),
  ("k348Red", "in part: contentOf k348With == contentOf k348Row, a check that runs no act; " ++
    "its run is e4-k348Red"),
  ("d7VoiceRed", "runBase .v5 from m5Base: State.base3 leaves line .notSaid, not the base's line"),
  ("d7VoiceTwin", "runBase .v5 from m5Base: State.base3 leaves line .notSaid, not the base's line"),
  ("d10Red", "runBase .v5 from m5Base: State.base3 leaves line .notSaid, not the base's line"),
  ("d10Twin", "runBase .v5 from m5Base: State.base3 leaves line .notSaid, not the base's line"),
  ("d14Red", "in part: timedOut at time 20, a clock put in by hand on the state reached; " ++
    "its run is e4-d14Red"),
  ("d14Twin", "in part: timedOut at time 20, a clock put in by hand on the state reached; " ++
    "its run is e4-d14Twin"),
  ("readNeon5_d1d2_makingAndOpenOf", "startBacked and openOf on states put in by hand: no act run"),
  ("readNeon12LineTwin", "openOf: a check that runs no act"),
  ("readNeon13TakesTRed", "#guard ! (left to the next edition, R5/next-edition.md), and takesT: " ++
    "a check that runs no act")
]

end Conform.Edition4H
