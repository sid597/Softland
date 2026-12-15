# D_Owners: stage 3, mend again

Judge: `timeout 900 lake build Machine.Laws.D_Owners Machine.LawsPairs.D_Owners` from `proofs/`: "Build completed successfully (19 jobs)". The first run failed only on one guard of the new pairs (a stamp literal with no type), fixed, and the second run was clean. Nothing for the arbiter. No line was added to `next-edition.md`.

| Break | What I did | What shows it |
|---|---|---|
| aVoiceIsUsedUpByTheActItLetsThrough (weak, L) | **mended.** "Taken" is now the line's answer, not the judge's verdict alone (laws 2 and 54: the record is read first). The hypothesis is `l.answer Table.v5 b a = .judged .taken`, and the conclusion is that the later line's answer for `c` is not `.judged .taken`. | Pairs, D4 remend: in the breaker's `hO ++ [row 4 34]`, the "I am here" under id 34 is judged taken but answered `.used`, so the hypothesis fails. A fresh "I am here" is `.judged .taken`, and the same act after it is answered `.again .taken`. |
| whatOnlyTakesAwayIsAtLevelZero (weak, L) | **mended** to follow mend B12b (law 20). An end must find a thing that is there (`∃ it, find … = some it ∧ endsFreely`), and a voice's content must end something (`c.ends ≠ []`). | Pairs: the breaker's voice for empty content and its end of an id that is not there are both at level 1, and both fall outside the hypothesis. A voice for taking back a voice that is there is at level 0. |
| aSecondChallengeChangesNothing (weak, L) | **mended.** "Already challenged" is now read by her clock: `∃ now, timedOut Table.v5 started sent (some 0) now p = true`, in place of `openChallenges ≠ []`. | Pairs: in the breaker's history (her voice, 1's challenge, her taking the voice back), her clock is stopped and the hypothesis fails at 4 points. After 1's challenge alone it holds, and the existing `sCC` guard gives the conclusion. |

## For the arbiter

None.

## Assumed, not checked

- Break 3's pair shows the hypothesis false only at 4 points (`stamps` and time 10^9), not for every point. My reading: `stoppedBySent` does not read the point, and `timedOut` with timer 0 only grows with the point's time. I read this from the code; it is not proved.
- Break 1's answer `.again .taken` for the same act repeated is the line's answer for a repeat (law 54). I take it to be no new taking.
