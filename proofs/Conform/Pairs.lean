import Machine.Pairs
import Conform.Text

/-!
# Conform: the histories of `Pairs.lean` that are stated for `Table.v3`

Every history that `Machine/Pairs.lean` runs on `Table.v3` itself through
`run` (by `verdicts`, `lineOf`, `stateOf`, `replies`, `step`, `verdictAfter`,
`answerAfter`, `World.run` or `Store.run`), each with the base record and the
first state it is run from. Left out: histories run on a variant of the table
(`{ Table.v3 with … }`, `tHeld`, `tBlind`, `firstAgain`, `tGive`, `noTakeBack`,
`v3WithMaxCauses`, `old`), histories on `Table.page`, and the base's own line
(`base3`, `runBase`), which is not `run`. The names are this file's.
-/

namespace Conform.PairsV3

open Machine Machine.Pairs

/-- A history: its name, the base, the first state, the acts. -/
abbrev H := String × BaseRecord × State × List Act

def onLane3 (n : String) (h : List Act) : H := (n, b0, lane3, h)
def onLane3t (n : String) (h : List Act) : H := (n, b0, lane3t, h)
def onNothing (n : String) (base : BaseRecord) (h : List Act) : H := (n, base, {}, h)

def staleRuns : List H :=
  [Stale.latest, .notReplaced, .allLive, .never].flatMap (fun m =>
    [onLane3 s!"stale-{Conform.staleText m}-r3-501" (staleRule m :: [r1, r2, r3 501]),
     onLane3 s!"stale-{Conform.staleText m}-r3-502" (staleRule m :: [r1, r2, r3 502])])

def histories : List H := [
  -- 1. Shape
  onLane3 "aRow" [aRow],
  onLane3 "dRow" [dRow],
  onLane3 "dRow-dRow" [dRow, dRow],
  onLane3 "aRow-dRow" [aRow, dRow],
  onLane3 "owner-ends-301" [g1, g2, endOf 310 (me 2) (.part 5) [301] [102]],
  onLane3 "agent-ends-301" [g1, g2, endOf 309 (agent 9) (.part 5) [301] [302]],
  onLane3 "upload" [g1, up],
  onLane3 "upload-refused" [up],
  onLane3 "upload-twice" [g1, up, up],
  onLane3 "upload-erased" [g1, up, endOf 402 (me 4) (.part 5) [401]],
  onLane3 "agent-upload-root" [g1, g2, agentUp (.person 4), endOf 412 (me 4) (.part 5) [411]],
  onLane3 "agent-upload-agent" [g1, g2, agentUp (.agent 9)],
  onLane3 "store-lane-2" [dRow, aRow],
  onLane3 "raiseT-twice" [v201, v202, raiseT 110 [201, 202], raiseT 111 [201, 202]],
  onLane3 "raiseT-one-voice" [v201, raiseT 110 [201]],
  onLane3 "id-starts-once" [aRow, { aRow with id := own (me 1) 601 }],
  onLane3 "end-twice" [g1, endOf 320 (me 4) (.part 5) [301], endOf 321 (me 4) (.part 5) [301]],
  -- 3. Grounding
  onLane3 "g1-g4" [g1, g2, g3, g4],
  onLane3 "g1-g4-endG" [g1, g2, g3, g4, endG],
  onLane3 "g1-g4-endG-regive" [g1, g2, g3, g4, endG, regive],
  onLane3 "h27" h27,
  onLane3 "h27-one-voice" (h27.take 4 ++ [removeC [331]]),
  onLane3 "no-start-exceeds" [g1, g4, give 306 (me 4) 304 (.person 3) ⟨5, true, true, false⟩,
    give 307 (me 4) 301 (.person 3) ⟨5, true, false, false⟩],
  onLane3 "lend-wider" [g1, g2, lend 306 (agent 9) 302 (.agent 10) full],
  onLane3 "no-give-under-a-lend" [g1, g2, give 307 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩,
    lend 308 (agent 9) 302 (.person 3) ⟨5, false, true, false⟩],
  onLane3 "nothing-lent-ends-its-source" [g1, g2, g3, endOf 309 (agent 9) (.part 5) [301] [302],
    endOf 311 (me 4) (.part 5) [303], endOf 312 (me 4) (.part 5) [301]],
  onLane3 "release" [g1, relD],
  onLane3 "release-not-hanging" [g1, { relD with starts := relD.starts.map (fun st =>
    { st with hangs := false }) }],
  onLane3 "release-ended-by-holder" [g1, relD, endOf 315 (me 4) (.part 5) [314]],
  onLane3 "release-ended-by-owner" [g1, relD, endOf 315 (me 3) (.part 5) [314] [103]],
  onLane3 "release-not-ended-by-agent" [g1, relD, endOf 315 (agent 9) (.part 5) [314]],
  onLane3 "self-give" [g1, selfGive],
  onLane3 "self-give-endG" [g1, selfGive, endG],
  onLane3 "self-lend" [g1, lend 317 (me 4) 301 (.person 4) full],
  onLane3 "own-agent" [g4, lend 318 (me 4) 304 (.agent 9) ⟨5, true, false, false⟩,
    lend 319 (me 4) 304 (.agent 10) ⟨5, true, false, false⟩,
    lend 320 (me 4) 304 (.person 3) ⟨5, true, false, false⟩],
  onLane3 "chain-g1-g3" [g1, g2, g3],
  ("chain-policy-1", [{ pol0 with maxLends := some 1 }], lane3, [g1, g2, g3]),
  onLane3 "g1" [g1],
  onLane3 "g1-endG-regive" [g1, endG, regive],
  onLane3 "g1-g2" [g1, g2],
  onLane3 "g1-g2-endG-regive" [g1, g2, endG, regive],
  onLane3 "g1-relD-endG-regive" [g1, relD, endG, regive],
  onLane3 "g5" [g1, g2, g3, g5],
  onLane3 "g5-endG" [g1, g5, endG],
  onLane3 "g5-endG-end" [g1, g5, endG, endOf 313 (me 4) (.part 5) [306]],
  onLane3 "g5-end" [g1, g5, endOf 313 (me 4) (.part 5) [306]],
  -- 4. Floor
  onLane3 "closed-mustTake" (hClosed ++ [row 380 (me 4) 5 301 1,
    endOf 381 (me 4 9) (.part 5) [301], endOf 382 (me 4) (.part 5) [301]]),
  onLane3 "limit-0" [g1, control 340 (me 1) 101 5 .limit (.num 0), row 380 (me 4) 5 301 1],
  onLane3 "rule-rmax-0" [g1, control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 0)),
    row 380 (me 4) 5 301 1],
  onLane3 "idle" [idle],
  onLane3 "held-g4" (hHeld ++ [g4]),
  onLane3 "held-end" (hHeld ++ [eHeld]),
  onLane3 "held-end-g4" (hHeld ++ [eHeld, g4]),
  onLane3t "clock" hClock,
  onLane3t "clock-remove-5" (hClock ++ [removeBC [363] 5]),
  onLane3t "clock-end" (hClock ++ [eClock]),
  onLane3t "clock-end-remove-5" (hClock ++ [eClock, removeBC [363] 5]),
  ("blind-row", b2, lane3, hBlind ++ [blindRow]),
  ("blind-end-row", b2, lane3, hBlind ++ [eBlind, blindRow]),
  ("drop-rec0", rec0, lane2, hDrop ++ [removeB [363] 10]),
  ("drop-rec1", rec1, lane2, hDrop ++ [removeB [363] 10]),
  -- 5. The writer who cannot see
  ("seen-1", b5, lane3, hSeen₁),
  ("seen-2", b5, lane3, hSeen₂),
  ("seen-1-row", b5, lane3, hSeen₁ ++ [blindRow]),
  ("seen-2-row", b5, lane3, hSeen₂ ++ [blindRow]),
  ("learn", b5, lane3, hLearn),
  onLane3 "agent-refused" [g1, g2, agentRefused],
  -- 6. Authority seams, in a lane
  onLane3 "survives-on-state" (hSurvives true),
  onLane3 "survives-no-state" (hSurvives false),
  onLane3 "voice-not-current" [voice 611 1 101 (cl []) (some 612)],
  onLane3 "erase-closed" (hErase true),
  onLane3 "erase-closed-own" ((hErase true).take 5 ++ [endOf 430 (me 4) (.part 5) [401]]),
  onLane3 "twice" hTwice,
  -- 7. The base and doors, in a lane
  ("signed-voice", bKey, lane3s, [signedVoice]),
  ("signed-voice-after-here", bKey, lane3s, [nowHere, signedVoice]),
  ("unsigned-voice-sig", bKey, lane3s, [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)]),
  ("unsigned-voice", bKey, lane3, [voice 710 2 102 (close 711 (me 1) (some 100)) (some 100)]),
  ("here-challenge-unsigned-sig", b0, lane3s, [here 712 1 101, challenge 713 1 101 2]),
  ("here-challenge-signed-sig", b0, lane3s,
    [here 712 1 101 {} 7 (some 11), challenge 713 1 101 2 {} (some 11)]),
  ("close-unsigned-sig", b0, lane3s,
    [voice 351 1 101 (cl []) (some 100) (some 11), voice 352 2 102 (cl []) (some 100) (some 12),
     cl [351, 352]]),
  ("close-signed-sig", b0, lane3s,
    [voice 351 1 101 (cl []) (some 100) (some 11), voice 352 2 102 (cl []) (some 100) (some 12),
     { cl [351, 352] with sender := me 1 7 (some 11) }]),
  onLane3 "here-challenge" [here 712 1 101, challenge 713 1 101 2],
  ("here-another-key-sig", b0, lane3s, [here 712 1 101 {} 7 (some 12)]),
  ("here-second-key-sig", [{ pol0 with keys := pol0.keys ++ [(1, 19)] }], lane3s,
    [here 712 1 101 {} 7 (some 19)]),
  onLane3t "capture-10" (hCapture 10),
  onLane3t "capture-9" (hCapture 9),
  onLane3t "capture-answered" [challenge 361 1 101 2, challenge 362 1 101 3, here 365 2 102,
    here 366 3 103, voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10],
  onLane3t "voice-answers" hVoiceAnswers,
  onLane3 "capture-timer-off" (hCapture 10),
  onLane3t "own-challenge" hOwnChallenge,
  ("revoked-rec0", rec0, lane3t, hRevoked ++ [removeBC [363] 10]),
  ("revoked-recW", recW, lane3t, hRevoked ++ [removeBC [363] 10]),
  -- 8. Stale
  onLane3 "stale-r3-501" [r1, r2, r3 501],
  onLane3 "stale-r3-502" [r1, r2, r3 502],
  onLane3 "stale-rule-never" [staleRule .never],
  onLane3 "stale-notreplaced-r4" (staleRule .notReplaced :: [r1, r3 501, r4]),
  onLane3 "stale-never-r4" (staleRule .never :: [r1, r3 501, r4]),
  onLane3 "stale-latest-other-cell" (staleRule .latest :: [r1, otherCell, r3 501]),
  onLane3 "stale-alllive-other-cell" (staleRule .allLive :: [r1, otherCell, r3 501]),
  onLane3 "stale-never-names-other-cell" (staleRule .never :: [r1, otherCell, r3 507]),
  onLane3 "stale-never-names-none" (staleRule .never :: [r1, r3 999]),
  onLane3 "stale-never-other-part" (staleRule .never :: [r1, row 504 (me 1) 6 101 3 (some 501)]),
  onLane3 "replaces-needs-see" (staleRule .never :: [dWrite, r1, row 505 (me 4) 5 372 3 (some 501)]),
  onLane3 "blind-write-no-replaces" (staleRule .never :: [dWrite, r1, row 505 (me 4) 5 372 3]),
  onLane3 "rows-r1-r2" [r1, r2],
  -- 9. After the mend of 15 December 2026
  ("key-window", bKey, lane3s, [nowHere, atUnusedPart signedVoice] ++ closeWithB),
  ("early-here", bKey, lane3s, [earlyHere, nowHere]),
  ("early-here-voice", bKey, lane3s, [earlyHere, nowHere, signedVoice]),
  onLane3t "remove-at-once-unused-part" (removeAtOnce atUnusedPart),
  onLane3t "remove-at-once" (removeAtOnce id),
  onLane3 "end-from-part-77" [g1, endOf 715 (me 4) (.part 77) [301]],
  onLane3 "end-from-part-5" [g1, endOf 715 (me 4) (.part 5) [301]],
  onLane3 "two-rows-one-cell" [twoRows 1],
  onLane3 "two-rows-two-cells" [twoRows 2],
  onLane3 "hZero" hZero,
  onLane3 "two-states-osA" (passTwo (twoStates osA)),
  ("in-each", b0, twoSlots, hInEach),
  onLane3 "no-key" hNoKey,
  onLane3 "fresh-slot" (passTwo freshSlot),
  onLane3t "timed-0-10" (timedRemoval 0 10),
  onLane3t "timed-0-1" (timedRemoval 0 1),
  onLane3t "timed-0-100" (timedRemoval 0 100),
  onLane3t "timed-100-100" (timedRemoval 100 100),
  onLane3t "timed-here-0-100" (here 800 1 101 { time := 100 } :: timedRemoval 0 100),
  onLane3t "timed-100-109" (timedRemoval 100 109),
  onLane3t "timed-100-110" (timedRemoval 100 110),
  onLane3t "timed-0-9" (timedRemoval 0 9),
  -- 10. What the third pass adds: act ids
  onLane3 "repeat" [aRow, aRow, dRow, dRow],
  onLane3 "repeat-another-door"
    [aRow, { aRow with stamp := { time := 9 }, sender := { aRow.sender with signedAt := 3 } }],
  onLane3 "used" [aRow, aRow'],
  onLane3 "refused-uses-its-id" [dRow, g1, { row 502 (me 4) 5 301 3 with id := own (me 4) 501 }],
  onLane3 "record-ids" [aRow, aRow', aRow, dRow, dRow],
  onLane3 "d-as-a" [dAsA, aRow],
  onLane3 "d-as-a-with-right" [g1, { row 502 (me 4) 5 301 3 with id := own (me 1) 500 }, aRow],
  onLane3 "taken-again" [aRow', aRow, aRow],
  onLane3 "here" [here 2 1 101],
  -- the cause
  onLane3 "fired" (hReact ++ [fired]),
  onLane3 "person-with-cause"
    [aRow, { row 502 (me 1) 5 101 3 with id := .caused (.person 1) aRow.id,
                                         cause := some ⟨aRow.id, some (.part 5), 1⟩ }],
  onLane3 "reaction-without-cause" (hReact ++ [{ fired with id := own (reaction 7) 9, cause := none }]),
  onLane3 "agent-with-cause"
    [g1, g2, aRow, { row 502 (agent 9) 5 302 3 with id := .caused (.agent 9) aRow.id,
                                                    cause := some ⟨aRow.id, some (.part 5), 1⟩ }],
  onLane3 "reaction-own-id" (hReact ++ [{ fired with id := own (reaction 7) 9 }]),
  onLane3 "fired-again" (hReact ++ [fired, fired, react 541 7 aRow 5 330]),
  onLane3 "two-reactions" (hReact ++ [install 331 8 5, fired, react 541 8 aRow 5 331]),
  onLane3 "chain-second" (hChain ++ [second]),
  onLane3 "chain-said-shorter" (hChain ++ [react 542 8 fired 5 331 1]),
  onLane3 "cause-other-place" (hReact ++ [{ fired with cause := some ⟨aRow.id, some (.part 6), 1⟩ }]),
  onLane3 "cause-refused" [install 330 7 5, dRow, react 540 7 dRow 5 330],
  onLane3 "cause-not-held" [install 330 7 5, fired],
  onLane3 "from-afar" [install 330 7 5, relA, fromAfar],
  onLane3 "from-afar-held" (hReact ++ [relA, fromAfar]),
  onLane3 "from-afar-depth-0" [install 330 7 5, relA, { fromAfar with cause := some ⟨aRow.id, none, 0⟩ }],
  onLane3 "from-afar-no-release" [install 330 7 5, { fromAfar with standsOn := [330] }],
  onLane3 "from-afar-unstarted-release" [install 330 7 5, fromAfar],
  onLane3 "from-afar-d-release" [install 330 7 5, g1, release 333 (me 4) 301 7 5, fromAfar],
  onLane3 "from-afar-d-release-ended" [install 330 7 5, g1, release 333 (me 4) 301 7 5, endG, fromAfar],
  onLane3 "two-parts" (hTwoParts ++ [react 543 7 aRow 6 331]),
  onLane3 "two-parts-release" (hTwoParts ++ [release 332 (me 1) 101 7 5, react 543 7 aRow 6 331 1 [332]]),
  onLane3 "two-parts-lend-not-release" (hTwoParts ++ [react 543 7 aRow 6 331 1 [330]]),
  onLane3 "two-parts-release-other-part" (hTwoParts ++
    [release 332 (me 1) 101 7 6, react 543 7 aRow 6 331 1 [332]]),
  onLane3 "two-parts-d-release" (hTwoParts ++ [g1, release 332 (me 4) 301 7 5, react 543 7 aRow 6 331 1 [332]]),
  onLane3 "two-parts-d-release-ended" (hTwoParts ++
    [g1, release 332 (me 4) 301 7 5, endG, react 543 7 aRow 6 331 1 [332]]),
  onLane3 "release-from-write" (hTwoParts ++ [dWrite, release 332 (me 4) 372 7 5]),
  onLane3 "release-by-agent" [g1, agentSees, release 332 (agent 9) 316 7 5],
  onLane3 "release-by-d" [g1, release 332 (me 4) 301 7 5],
  onLane3 "release-to-agent" [g1, releaseToAgent],
  onLane3 "release-blind" (hTwoParts ++ [blindRelease]),
  onLane3 "person-other-part" [aRow, row 506 (me 1) 6 101 3],
  onLane3 "reaction-counts-limit-2" (control 340 (me 1) 101 5 .limit (.num 2) :: hReact ++ [fired]),
  onLane3 "reaction-counts-limit-3" (control 340 (me 1) 101 5 .limit (.num 3) :: hReact ++ [fired]),
  -- a closed lane
  onLane3t "shut-still" (hShut ++ hStill),
  onLane3t "shut-here-stops" (hShut ++ [challenge 361 1 101 2, challenge 362 1 101 3, here 365 2 102,
    here 366 3 103, voice 363 1 101 (removeBC [] 0) (some 100), removeBC [363] 10]),
  onLane3t "voices-before-close" (hShut.take 4 ++ (hStill.drop 3).take 3 ++
    [cl [351, 352], removeBC [363] 10]),
  onLane3t "closed-remove-by-T" (hBefore removeCByT ++ [removeCByT [811, 812]]),
  onLane3t "closed-timer-off" (hBefore offTimer ++ [offTimer [811, 812]]),
  onLane3t "open-remove-by-T" (passTwo removeCByT),
  onLane3t "open-timer-off" (passTwo offTimer),
  onLane3t "closed-voice-not-silent" (hShut ++ [voice 811 1 101
    (ownerAct 373 (me 1) 100 { seats := [⟨101, 1, 1⟩, ⟨102, 2, 1⟩], T := 2, timer := none, signatures := false } [] [] [103]) (some 100)]),
  onLane3t "closed-voice-row-end" (hShut ++ [voice 811 1 101 (offTimer []) (some 100),
    row 380 (me 4) 5 301 1, endOf 382 (me 4) (.part 5) [301]]),
  -- making a lane
  onNothing "make-and-write" b0 [make 10 (me 4) 4, row 20 (me 4) 5 11 1],
  onNothing "make" b0 [make 10 (me 4) 4],
  onNothing "make-not-signed-in" b0 [make 10 (me 5) 5],
  onNothing "make-for-another" b0 [make 10 (me 4) 3],
  onNothing "make-two-owners" b0 [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts.take 1 ++
      [{ id := 11, kind := .ownership, holder := .person 4, payload := .body .none },
       { id := 13, kind := .ownership, holder := .person 3, payload := .body .none },
       { id := 12, kind := .ownerState, holder := .person 4,
         payload := .body (.owners { seats := [⟨11, 4, 1⟩, ⟨13, 3, 1⟩], T := 2, timer := none, signatures := false }),
         slot := some (0, 0) }] }],
  onNothing "make-twice" b0 [make 10 (me 4) 4, make 20 (me 3) 3],
  onNothing "remake" b0 [make 10 (me 4) 4, remake],
  onNothing "make-two-opens" b0 [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts ++
      [{ id := 14, kind := .lane, holder := .person 4, payload := .body .none }] }],
  onNothing "make-other-slot" b0 [{ make 10 (me 4) 4 with starts := (make 10 (me 4) 4).starts.take 2 ++
      [{ id := 12, kind := .ownerState, holder := .person 4,
         payload := .body (.owners { seats := [⟨11, 4, 1⟩], T := 1, timer := none, signatures := false }), slot := some (9, 9) }] }],
  onNothing "unmade-takes-nothing" b0 [here 2 4 11, row 20 (me 4) 5 11 1, idle],
  onNothing "narrow-d" bNarrow [make 10 (me 4) 4],
  onNothing "narrow-c" bNarrow [make 10 (me 3) 3],
  onNothing "agent-makes" bAgent [make 10 (agent 9) 4],
  onNothing "agent-makes-unlisted" b0 [make 10 (agent 9) 4],
  onNothing "agent-makes-for-another" bAgent [make 10 (agent 9) 3],
  onNothing "agent-makes-narrowed" [{ pol0 with lanesByRight := true, makers := [(0, .agent 9, 4)] }]
    [make 10 (agent 9) 4],
  onNothing "lane-id-is-hers" b0 [{ make 10 (me 3) 3 with id := own (me 4) 10 }, make 10 (me 4) 4],
  onNothing "make-signed-no-key" b0 [make 10 (me 4) 4 true],
  onNothing "make-signed" b0 [make 10 (me 1 7 (some 11)) 1 true],
  onNothing "make-signed-unsigned" b0 [make 10 (me 1) 1 true],
  onNothing "make-at-4-d" recN [{ make 10 (me 4) 4 with stamp := { base := 4 } }],
  onNothing "make-at-4-c" recN [{ make 10 (me 3) 3 with stamp := { base := 4 } }],
  onNothing "make-at-3-d" recN [{ make 10 (me 4) 4 with stamp := { base := 3 } }],
  onNothing "make-at-2-c" recN [{ make 10 (me 3) 3 with stamp := { base := 2 } }],
  -- the base's own kinds, in a lane or in a run of the base's state
  onNothing "key-in-unmade-lane" b0 [addKey 650 4 44],
  onLane3 "key-in-lane" [addKey 650 4 44],
  ("first-key-after-drop", rec0, aBase3, [dropKey, addKey 655 2 22]),
  -- voices
  onLane3 "take-back" ((hClosed.take 5).drop 3 ++ [takeBack, cl [351, 352]]),
  onLane3 "lent-voice" [lend 320 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩, lentVoice],
  onLane3 "close-no-voice" [cl []],
  -- rules and limits
  onLane3 "big-rule-blind" ([dWrite, bigRule] ++ dRows),
  onLane3 "big-rule-sees" [control 511 (me 1) 101 5 .rule (.rule (.bigRowsAtMost 5 1)), bigRow 520 1,
    bigRow 521 2],
  onLane3 "rows-rule-blind" ([dWrite, control 511 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))] ++ dRows),
  onLane3 "value-rule-blind" ([dWrite, control 511 (me 1) 101 5 .rule (.rule (.valueAtMost 5))] ++ dRows),
  ("global-value", bGlobal (.valueAtMost 5), lane3,
    [row 520 (me 1) 5 101 3, row 522 (me 1) 6 101 9, control 340 (me 1) 101 5 .limit (.num 9)]),
  ("global-rows", bGlobal (.rowsAtMost 9), lane3, [row 520 (me 1) 5 101 3]),
  ("cap-1", bCap, lane3, [bigLimit, g1, g4]),
  onLane3 "no-cap" [bigLimit, g1, g4]
] ++ staleRuns

/-- The histories with each one that repeats another left out. -/
def distinct : List H :=
  histories.foldl (fun acc x =>
    if acc.any (fun y => y.2 == x.2) then acc else acc ++ [x]) []

end Conform.PairsV3
