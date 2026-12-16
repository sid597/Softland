# G_PartsReading, run 5, stage 3, prove tier 2 (opus, on `Frozen: 28c5f962`). Only: aVerdictNeverReadsThroughLayers

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.G_PartsReading_Proofs2` -> `Build completed successfully (21 jobs)`.
`grep -nE "sorry|native_decide|^axiom"` on the file: only the header's sentence. File: `proofs/Machine/Proofs/Ed4/G_PartsReading_Proofs2.lean`
(namespace `Machine.Proofs.Ed4.G_PartsReading2`; imports `Ed4/C_StoredCode_Proofs2`). No scratch used.

## Proved: none of the statement. Proved false: none (so none only at an unreached state). Lines added to `next-edition.md`: none.

## Not closed
- `aVerdictNeverReadsThroughLayers`, first conjunct. Second conjunct stays proved by tier 1 (`aVerdictNeverReadsThroughLayers_2`). Contract: no.
  What the file now holds (25 theorems, all proved): C's one-item helpers carried to a list appended, which is the statement's
  `started ++ extra`: `find_appendL`, `chainLive_/ancestors_/rootHolder_appendL` (same fuel, an id none of `extra` has, `srcFreeAll` =
  the statement's "nothing started hangs on x"), their `_len` forms at the line's own fuel through C's `*_fuel` (needs `hangsOnEarlier`),
  `hangsUnder_appendL`, `chainLength_appendL`, `slotItems_appendL`, `isLatest_appendL`, `stands_appendL` (and `_rows`: an item that is not a
  row), and the judge's reads by kind or by the act's place: `ownerState`, `isBase`, `unmade`, `State.deployOpen`, `rulesOf`, `openOf`,
  `viewOf`'s limit and rows filters.
  Where it stuck, in order (what the stuck tier needs):
  1. `whatHangsHangsOnAnEarlierSource Table.v5` (`Reached.lean:250`), proved nowhere on edition 4: it feeds `hangsOnEarlier` to every `_len`
     lemma. Without it the walks' fuel differs by `extra.length` and a cycle would read differently, so it is needed, not a convenience.
  2. The congruence read by read, not begun: `liveWith`, `namesHers`, the voice check, `namesSee`, `judgingPoint` (`maySee`), `draftPairs`,
     `firstOwner` (`head?`: rows are not keys, so equal; not written), all of `Backed` (`placed`, `firstKey`, `mustSign`, `onKeys`, `caused`,
     `startBacked` with `stood`/`rightNow`/`draftNamed`/`makes`/`firstSeat`/`tBacked`, `endBacked`), `countFor` (`actRoot`, `stands` at
     `a.place`), `viewOf`'s `stood`/`rightNow` test, `levelAt` (`restsOnSilence`, `timedOut`, `timerOnShape`, `a.level`), then `refuser`.
  3. Reads that do see `extra` and need a case each (worked by hand, not checked in Lean): `maySee` folds every started item, rows of `extra`
     included (needs `rightNow` of a row to give no see); `firstSeat` reads `started.any (place == .fixed)`, which a row of `extra` at
     `.fixed` flips when `a.place ≠ .fixed` (believed harmless: such an act starts an ownership off the fixed path, so `placed` fails both
     ways); `timedOut` reads `started.length` when `sent` is empty and `dropWhile` on a seat id (only challenges are kept after, and
     `extra` holds rows, so believed equal).
  Nothing died by evaluation (change 6): no `decide`, no `#eval` was run.

## What shows each claim
The judge line and the grep above (command output). Points 1 and 2 are read off `Core.lean` (`judge` at 2490, `timedOut` near 1538,
`firstSeat` 1899, `maySee` 1056); point 3 is worked by hand, not checked in Lean. Budget: about 25 of 50 rounds; stopped short of the
congruence, which is larger than the rest of the budget.
