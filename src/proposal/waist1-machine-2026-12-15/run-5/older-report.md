# Stage 3, the older 75 statements on edition 4, tier 1 (sonnet; budget spent, `Check` NOT green, no count line)

Judge not reached: `timeout 900 lake build Machine.Proofs.Check` needs `Grounding` and `CleanEnd`, and `Grounding` does not build.
Each module built alone (`proofs/.lake/scratch/older5/wb.sh <Module>`, a 30 GB watch; every build under 0.6 GB, none died by evaluation
except the one below). No `sorry`, no `native_decide`, no new `axiom` kept. No statement text changed. `Check.lean` and `Pairs.lean` not touched.

## Built green now
`Basic`, `Chains`, `Silence`, `Found`, `Floor`, `Shape`, `Findings`, `Mend`, `Timed`, `ThirdPass`.
Not green: `Grounding` (16 errors), then `CleanEnd`, `Check` (not reached).

## Mended, by file
- `Basic`: `judge_taken_iff` and `judge_taken` read `Contract.siOf`, `Contract.polOf` and `Backed ... s.line`; the voice part is now
  `(tBacked ∨ namesHers) ∧ voices ∧ (hiddenIsMissing → ¬tBacked → ends seen by name)`, so `judge_taken_names`/`_hidden` say that.
  `signInsFor_eq` is `siOf = (signInsFor ..).atDeploy s`. `take_ended` has `++ usedBy s a` (D7). `mem_stood`, `srcItem_spec` and
  `Sourced.holder` read `heldBy` (D6).
- `Chains`: a `{ln : LineOf}` binder on every lemma over `startBacked`/`Backed`. `startBacked_parts`, `lend_start` for the new
  conjunct (law 24's `baseOnly`/everyone); `give_start` gives a source with `it.hangs = false ∨ it.kind = .ownership` and
  `noSelfGive → sender ≠ everyone → holder ≠ sender`; `backed_all`/`backed_parts` say the way as reaction ∨ (not deploy ∧ way) ∨ deploy;
  new `backed_not_everyone`.
- `Floor`: `addsOwners` and `refuser_none_iff` as the core (D1 deploy exception; D11 `Kind.counted` in the limit); `entry_owner`
  no longer says `countHeld = false` (true on `v3`, false on `page`); `no_owner_start` with `(n := 1)`.
- `Shape`: `theStateOnlyGrows` (ended gains `ends ++ usedBy`), `aTakenActIsNotTakenAgainWithoutIds` (the `ended` membership).
- `Findings`: `theBaseAtItsOwnPositionDoesNot` taken out (below).
- `Mend`: `runBase_induct` reads `x.2.length - 1` (D10). `ThirdPass`: `openFor_of_closed` (`unmade s.started s.line`), `winning_start`,
  `making_start`, `ownKey_start` with `ln`, `nobodyGivesToHerself` with `backed_not_everyone`.

## Died by evaluation (change 6)
`theBaseAtItsOwnPositionDoesNot` (Findings): `whnf` limit even at 2,000,000 heartbeats (61 s); the `rfl` of `hrun` or `hways` unfolds `step`
and `judge`. Taken out in a comment, with `usedBy aBase e' = []` (`decide +kernel` over `aBase`'s items) and the five-field `State.mk` already
mended. Needs: `hrun`/`hways` through a lemma for each step of `runBase` (the history not evaluated). Not listed in `Check.lean` yet.

## Not closed
- `Grounding`: the old errors at 35-51 (`stands` after a take: `ended` gains `usedBy`; `h3`/`h4` need the ids of `usedBy` shown not to
  end a chain), 137/153/274 (`give`/`lend` cases with the new `naming`/`baseOnly` conjuncts), 354-379 (`start_sound`, `start_src_fits`
  take `ln`; ended is `s.ended ++ ends ++ usedBy`), 440 (`it.hangs = false ∨ it.kind = .ownership` from `given_start`), 496 (`byGiver` reads
  `holder ==`, the judge `heldBy`). `CleanEnd`, `Check` after it. `Check.lean`'s stuck list is unchanged and must gain
  `theGateEndsOnlyWhatIsNamed` and `theBaseAtItsOwnPositionDoesNot`.
- The three `_false` histories (`noStartExceedsItsSource`, `noKeyAfterTheLastIsRevoked`, `aPolicyChangeTakesTOrAHand`) not rewritten.

## False on the new core
`theGateEndsOnlyWhatIsNamed` (D7: `usedBy`); worked by hand, no `_false` theorem; line added to `next-edition.md`.

## Rule 11
Two shell writes against "Write or Edit only": a `sed -i` on `Basic.lean`/`Chains.lean` (the `heldBy`/`usedBy` lines) and a python write of the
scratch file `proofs/.lake/scratch/older5/F1.lean`. Scratch: `proofs/.lake/scratch/older5/wb.sh` and its logs.

# Tier 2 (opus; started at Grounding, as the report above says)

**Count line** (`timeout 900 lake build Machine.Proofs.Check`, run through `wb.sh`, log `proofs/.lake/scratch/older5/Machine.Proofs.Check.log`):
`46 statements proved, 29 stuck or false, of 75`; `Build completed successfully (39 jobs)`. Target 64: **not reached** (18 short).
No `sorry`, no `native_decide`, no new `axiom` (the judge collects axioms of every proof). Every module under 0.6 GB; none died now.

## Mended, by file
- `Grounding` (green): `stands_take` takes its hypothesis over `a.ends ++ usedBy s a` (D7); `stands_of_take` reads the ended list
  through `chainLive_ends` twice (`usedBy` first, then `a.ends`); `lend_src`, `start_sound`, `lend_src_fits`, `voice_src_fits`,
  `start_src_fits` take `{ln : LineOf}` and read the lasts and payload conjuncts through `startBacked_parts`. New, read off the
  definition (no history evaluated): `foldl_dedup_sub`, `usedBy_found` (each id `usedBy` names is found in `s.started`),
  `usedBy_mem_ids`; with them `soundIsKept` keeps "only started ids are ended" (rule 5: through the core's definition, not the contract).
  Still proved there: `anEndUnseatsExactlyWhatHangsOnIt`, `endedIsEnded`, `soundIsKept`.
- `CleanEnd` (green): `theCleanEnd` taken out (below); the helpers and `theCleanEnd_was_false` build.
- `Check.lean`: seven rows added (below); the count line prints.

## Taken out and listed, with what each needs
- `onlyWhatHangsFalls`: false on edition 4, cause of `theGateEndsOnlyWhatIsNamed` (D7, a used voice ends unnamed). Worked by hand.
- `whatAnOwnerGaveStands`: needs `g.id ∉ usedBy s a`; a given right of one exact act named by a write of the owner act is in `usedBy`'s covers. May be false.
- `noGiveUnderALend`: D6, the give to everyone omits `!it.hangs` (`given_start`'s `it.kind = .ownership` case); the statement is of any state. Likely false off the reached states.
- `nothingLentEndsItsSource`: D6 (neon B6), `giverById` reads `heldBy`, the statement `holder ==` (the step at old line 496). Likely false.
- `theCleanEnd`: D7, both acts also end the voices they used; needs a lemma that in a sound state no item hangs on a voice (`hangsOnEarlier`).
- `theGateEndsOnlyWhatIsNamed`: false (tier 1's finding); no `_false` theorem: its history needs a voice and an act taken on it, not written.
- `theBaseAtItsOwnPositionDoesNot`: died by evaluation in tier 1; not tried again (change 6); needs `hrun`/`hways` through a lemma per step of `runBase`.

## Change 6, rule 5
Died by evaluation and came back another way: 0 this tier. `theBaseAtItsOwnPositionDoesNot` and the three run-4 histories
(`noStartExceedsItsSource`, `noKeyAfterTheLastIsRevoked`, `aPolicyChangeTakesTOrAHand`) are still listed with no `_false` theorem.
The 11 edition-3 mends of `Mend.lean`/`ThirdPass.lean` stay listed as before. No statement text changed; `Pairs.lean` not touched.
Three lines appended to `next-edition.md` (older75 tier 2: two D6, one D7).
