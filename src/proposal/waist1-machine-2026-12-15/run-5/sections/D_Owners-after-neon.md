# D_Owners after neon (run 5, stage 4)

Frozen core: `28c5f962`. Neon's report: `R5/check-neon-4.md`, breaks W12,
W13, W14, W15, W17 (three statements and the helper `votedAsSaid`), W18:
nine names, all checked in Lean (`proofs/.lake/scratch/neon-4/WeakTD.lean`).
None is on `R5/cause-map.md`, `R5/next-edition.md` or LawsCheck's list as a
settled cause (grep of the eight names, `lanesPace` and `maxLends` in the map
and `LawsCheck.lean`: only K339, K341 and K342, which are the statements as
the map says them, and the stuck routes of two of them). No break was "worked
by hand", so none was taken or left on that ground.

## After neon

- **W12, `aVoiceIsUsedUpByTheActItLetsThrough` (part 1): weak, mended.** The
  later act was read at the old base record `b`, so at the base no later act
  followed a taken act on the policy or a person's record (neon's
  `base_policy_step_vacuous`). Now the line and the record after `a :: h` are
  `Line.afterAt` (new, in `Laws/D_Owners.lean`): at the base, the base's own
  step (`baseStep`), which adds the point; at a lane, `Line.after b`, as before.
  Pair: `D5n` (way 7 on A's voice, then a door's act, then way 7 again on the
  same voice, read at the record with two more points: `.refused .live`).
- **W13, `onlyTheMakingOfALaneIsJudgedByThePolicy` (part 2): weak, mended in
  part.** `lanesPace` is now varied with cap, global rules and who may make
  lanes. Pair: `D5n` (`here1` taken under the base record and under one with a
  pace of 0). `maxLends` and `distances`: for the arbiter, below.
- **W14, `whatOnlyTakesAwayIsAtLevelZero` (part 2): weak, mended.** The level
  conjunct is kept; a second conjunct says the next act of that kind at a
  reached closed lane is not refused in the close's name. Pair: `D5n` (a voice
  for a row at closed lane 5: taken).
- **W15, `whatAClosedLaneTakes` (part 2): weak, mended.** Each thing it ends is
  of a kind whose ending only takes away (`Kind.endsFreely`), or an ownership
  in a removal by silence. Pair: `D5n` (ending a row at closed lane 5:
  `.refused .backed`; the row is not `endsFreely`).
- **W17, the deploy's lock window, one point (part 1:
  `herVoiceIsTakenBack`, `anOwnerActIsJudgedByTheStateItLeaves` through
  `votedAsSaid`; part 3: `anIAmHereIsTakenWhileSheOwns`): weak, mended.** Each
  asked `deploy = false` and a live way, so each was silent in the base before
  its first sign-in way, where law 23 has her acts carry the deploy's outcome.
  One helper now says the sign-in once, `comesThroughASignIn`: a live way; or,
  in the base, while no sign-in way was ever started, the deploy's outcome
  from the holder of the base's first item, a key. The three statements and
  `votedAsSaid` read it. Pair: `D5n` (base after `firstKey1, seated1,
  voiceFor7`: no way ever held, the first item person 1's key; her taking back
  of the voice, her "I am here", and her owner act on her voice, each with
  the deploy's outcome: taken; the "I am here" with the deploy's outcome from
  person 2: not taken).
- **W18, `aClosedLaneStaysReadable` (part 2): weak, mended.** The persons
  conjunct is kept; a second says every party (`Line.seenByParty`) reads the
  same rows after the close. Pair: `D5n` (agent 9 of person 4, holding a lend
  of see on part 5, reads the same row before the close and after it).

Through `votedAsSaid`, `aRemovalBySilenceIsTaken` (part 2, stuck) also
changed: it now takes the deploy's window too. Neon worked by hand that no
base with two owners is reached while the lock is open, so it says nothing
new there; the prover has that case to close. `anOwnerMayChallengeAnother`
keeps its own `deploy = false`: neon held it harmless (worked by hand), and
it was not one of the breaks.

## For the arbiter

- W13, `maxLends`: law 44, "A chain of lends has a maximum", sets the maximum
  for every lend, wherever the lend sits; `Backed`'s `underMax` reads
  `si.maxLends` for any lend an act starts (`Core.lean` 1931-1935). So the
  verdict on a lend on the fixed path may read it, and the statement leaves it
  fixed. Not checked whether any act on the fixed path starts a lend.
- W13, `distances`: law 21, her time runs out only when "the set time, plus
  the two distances" has passed, and law 58, "The distances are data". The
  silence clock on the fixed path is to read them (K017, `next-edition.md`),
  so the statement leaves them fixed.

## Not checked

- That the frozen core refuses the ending of a limit or of a rule at a closed
  lane (W15's mend asks it). A scratch try,
  `proofs/.lake/scratch/D_Owners-after-neon/EndsInClosed.lean`, set no limit
  (the limit act was refused `.backed`), so it shows nothing. Neon's row case
  is checked (the pair).
- None of the mended statements is proved here. The Ed4 proofs of those
  that were proved in stage 3 (`herVoiceIsTakenBack`,
  `whatOnlyTakesAwayIsAtLevelZero`, `whatAClosedLaneTakes`,
  `aClosedLaneStaysReadable`, `onlyTheMakingOfALaneIsJudgedByThePolicy`,
  `aVoiceIsUsedUpByTheActItLetsThrough`) no longer match their statements and
  will be red until the prover after neon brings them back. `lake build
  Machine` and LawsCheck were not run.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Laws.D_Owners
Machine.LawsPairs.D_Owners` gave "Build completed successfully (19 jobs)",
with no errors and no warnings from the two files; every new `#guard` of
`D5n` passes.

## Recorded (rule 7)

Neon's checked breaks in D: 9 names, 6 points (W17 is one point across three
statements and `votedAsSaid`). Settled 0; core wrong 0; weak 9 (all mended,
W13 in part); neon wrong 0 whole breaks. Two of W13's three fields are for
the arbiter.

## To prove false

None.
